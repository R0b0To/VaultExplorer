#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Debug',

    [string]$Msys2Root = $env:MSYS2_ROOT,

    # Force `flutter pub get`, even when .dart_tool/package_config.json exists.
    [switch]$PubGet,

    # Launch the freshly built app after copying the engine DLL.
    [switch]$Run
)

$ErrorActionPreference = 'Stop'

function Assert-NativeSuccess {
    param([string]$Step)
    if ($LASTEXITCODE -ne 0) {
        throw "$Step failed with exit code $LASTEXITCODE."
    }
}

function Assert-FileAvailableForReplace {
    param(
        [string]$Path,
        [string]$Label
    )
    if (-not (Test-Path -LiteralPath $Path)) {
        return
    }

    $stream = $null
    try {
        $stream = [System.IO.File]::Open(
            $Path,
            [System.IO.FileMode]::Open,
            [System.IO.FileAccess]::ReadWrite,
            [System.IO.FileShare]::None
        )
    } catch {
        throw "$Label is locked or not writable: $Path. Close VaultExplorer and any process using this file, then rerun. Details: $($_.Exception.Message)"
    } finally {
        if ($null -ne $stream) {
            $stream.Dispose()
        }
    }
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$cppSource = Join-Path $repoRoot 'android\app\src\main\cpp'
$engineBuild = Join-Path $repoRoot 'build\desktop-engine-win'
$appOutput = Join-Path $repoRoot "build\windows\x64\runner\$Configuration"
$engineDll = Join-Path $engineBuild 'vaultexplorer_engine.dll'
$appExe = Join-Path $appOutput 'vaultexplorer.exe'

$msysRoots = @()
if (-not [string]::IsNullOrWhiteSpace($Msys2Root)) {
    $msysRoots += $Msys2Root
}
$msysRoots += @('C:\Tools\msys64', 'C:\msys64', 'C:\msys2')

$ucrtBin = $null
$msysRoot = $null
foreach ($root in $msysRoots) {
    $candidateUcrtBin = Join-Path $root 'ucrt64\bin'
    if ((Test-Path (Join-Path $candidateUcrtBin 'cmake.exe')) -and
        (Test-Path (Join-Path $candidateUcrtBin 'ninja.exe')) -and
        (Test-Path (Join-Path $candidateUcrtBin 'gcc.exe')) -and
        (Test-Path (Join-Path $candidateUcrtBin 'g++.exe'))) {
        $ucrtBin = $candidateUcrtBin
        $msysRoot = $root
        break
    }
}

if (-not $ucrtBin) {
    throw @"
MSYS2 UCRT64 tools were not found. Install MSYS2 UCRT64 with:
  pacman -S --needed mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-nasm git make diffutils
Then rerun this script, or pass -Msys2Root with your MSYS2 install folder.
"@
}

# NASM assembles BoringSSL's x86-64 Windows kernels (AES-NI / PCLMUL / SHA); without it the crypto is several times slower and
# CMake refuses to configure the engine.
if (-not (Test-Path (Join-Path $ucrtBin 'nasm.exe'))) {
    throw @"
NASM was not found in $ucrtBin. BoringSSL needs it for its x86-64 assembly (AES-GCM is ~100x slower without). Install it with:
  & '$msysRoot\usr\bin\bash.exe' -lc 'pacman -S --needed mingw-w64-ucrt-x86_64-nasm'
Then rerun this script.
"@
}

$msysUsrBin = Join-Path $msysRoot 'usr\bin'
$ffmpegBash = Join-Path $msysUsrBin 'bash.exe'
$ffmpegMake = Join-Path $msysUsrBin 'make.exe'
$missingFfmpegTools = @('bash.exe', 'make.exe', 'diff.exe') |
    Where-Object { -not (Test-Path -LiteralPath (Join-Path $msysUsrBin $_)) }
if ($missingFfmpegTools.Count -gt 0) {
    $missingList = $missingFfmpegTools -join ', '
    throw @"
FFmpeg's configure/build tools are missing from ${msysUsrBin}: $missingList.
Install them with:
  & '$msysUsrBin\bash.exe' -lc 'pacman -S --needed bash make diffutils'
Then rerun this script.
"@
}

$flutter = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutter) {
    throw 'Flutter was not found on PATH. Add Flutter bin to PATH, reopen PowerShell, then retry.'
}
$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) {
    throw 'Git was not found on PATH. Install Git for Windows or add it to PATH, then retry.'
}

$runningApp = @(Get-Process -Name 'vaultexplorer' -ErrorAction SilentlyContinue)
if ($runningApp.Count -gt 0) {
    $ids = ($runningApp | ForEach-Object { $_.Id }) -join ', '
    throw "VaultExplorer is running (PID $ids). Close it before rebuilding so the executable and DLL can be replaced."
}

Assert-FileAvailableForReplace $engineDll 'The engine DLL'
Assert-FileAvailableForReplace $appExe 'The Windows runner executable'
Assert-FileAvailableForReplace (Join-Path $appOutput 'vaultexplorer_engine.dll') 'The bundled engine DLL'

$cmake = Join-Path $ucrtBin 'cmake.exe'
$originalPath = $env:PATH
$previousLocation = Get-Location
try {
    # CMake and Ninja run as Windows programs; adding UCRT64 first lets CMake find the MinGW compilers.
    # Use Git for Windows explicitly for FetchContent (MSYS2 git can fail outside an MSYS2 shell).
    $env:PATH = "$ucrtBin;$msysUsrBin;$originalPath"
    Set-Location $repoRoot

    $packageConfig = Join-Path $repoRoot '.dart_tool\package_config.json'
    if ($PubGet -or -not (Test-Path $packageConfig)) {
        Write-Host 'Preparing Flutter packages...'
        & $flutter.Source pub get
        Assert-NativeSuccess 'flutter pub get'
    }

    Write-Host 'Configuring the Windows engine DLL...'
    & $cmake -S $cppSource -B $engineBuild -G Ninja `
        '-DVAULTEXPLORER_DESKTOP=ON' '-DCMAKE_BUILD_TYPE=Release' `
        "-DGIT_EXECUTABLE:FILEPATH=$($git.Source)" `
        "-DVE_BASH_PROGRAM:FILEPATH=$ffmpegBash" "-DVE_MAKE_PROGRAM:FILEPATH=$ffmpegMake"
    Assert-NativeSuccess 'CMake configure for vaultexplorer_engine.dll'

    Write-Host 'Building vaultexplorer_engine.dll...'
    & $cmake --build $engineBuild --target vaultexplorer
    Assert-NativeSuccess 'CMake build for vaultexplorer_engine.dll'
    if (-not (Test-Path $engineDll)) {
        throw "The engine build succeeded but the DLL was not found at $engineDll."
    }

    Write-Host "Building the Flutter Windows app ($Configuration)..."
    if ($Configuration -eq 'Debug') {
        & $flutter.Source build windows --debug --no-pub
    } else {
        & $flutter.Source build windows --release --no-pub
    }
    Assert-NativeSuccess 'Flutter Windows build'

    if (-not (Test-Path $appOutput)) {
        throw "Flutter build succeeded but the output folder was not found: $appOutput"
    }

    $bundledDll = Join-Path $appOutput 'vaultexplorer_engine.dll'
    try {
        Copy-Item -LiteralPath $engineDll -Destination $bundledDll -Force
    } catch {
        throw "Could not copy the new engine DLL to $bundledDll. Close any app using that DLL, then rerun. Details: $($_.Exception.Message)"
    }

    # The PDF viewer's renderer process and PDFium sit beside the app, like the engine DLL.
    foreach ($name in 've_pdf_renderer.exe', 'pdfium.dll', 'pdfium-licenses.txt') {
        Copy-Item -LiteralPath (Join-Path $engineBuild $name) -Destination (Join-Path $appOutput $name) -Force
    }

    # The command-line tool (docs/cli.md) goes next to the app and uses the same engine DLL.
    Write-Host 'Building vaultexplorer-cli.exe...'
    $dart = Join-Path (Split-Path $flutter.Source) 'dart.bat'
    Set-Location (Join-Path $repoRoot 'packages\ve_cli')
    & $dart pub get
    Assert-NativeSuccess 'dart pub get for ve_cli'
    & $dart compile exe 'bin\vaultexplorer_cli.dart' -o (Join-Path $appOutput 'vaultexplorer-cli.exe')
    Assert-NativeSuccess 'vaultexplorer-cli build'
    Set-Location $repoRoot

    Write-Host "Engine DLL: $bundledDll"
    Write-Host "Windows app: $appExe"

    if ($Run) {
        if (-not (Test-Path $appExe)) {
            throw "The app executable was not found at $appExe."
        }
        $previousEngineLibrary = [Environment]::GetEnvironmentVariable('VE_ENGINE_LIBRARY', 'Process')
        try {
            $env:VE_ENGINE_LIBRARY = $engineDll
            $process = Start-Process -FilePath $appExe -WorkingDirectory $appOutput -PassThru
            Write-Host "Started VaultExplorer (PID $($process.Id))."
        } finally {
            if ($null -eq $previousEngineLibrary) {
                Remove-Item Env:VE_ENGINE_LIBRARY -ErrorAction SilentlyContinue
            } else {
                $env:VE_ENGINE_LIBRARY = $previousEngineLibrary
            }
        }
    }
} finally {
    Set-Location $previousLocation
    $env:PATH = $originalPath
}
