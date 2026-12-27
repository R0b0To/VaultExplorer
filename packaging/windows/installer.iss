; Inno Setup 6 script for the VaultExplorer Windows installer.
;
; Built by CI (see .github/workflows/build-release.yml); to build it by hand:
;   ISCC.exe /DAppVersion=1.66.0 /DBuildDir=<abs path to build\windows\x64\runner\Release> ^
;            /DOutputDir=<folder> /DOutputName=VaultExplorer-v1.66.0-windows-x64-setup packaging\windows\installer.iss
;
; BuildDir must already hold the finished app folder: vaultexplorer.exe, flutter_windows.dll,
; vaultexplorer_engine.dll, the plugin DLLs, data\ ... (the same folder the portable zip is made from).

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef BuildDir
  #error Pass /DBuildDir=<path to the Flutter Release folder>
#endif
#ifndef OutputDir
  #define OutputDir "."
#endif
#ifndef OutputName
  #define OutputName "VaultExplorer-setup"
#endif

#define AppName "VaultExplorer"
#define AppExeName "vaultexplorer.exe"
#define AppUrl "https://github.com/R0b0To/VaultExplorer"

[Setup]
; Never change AppId: it is how Windows (and this installer) recognises an existing install to upgrade.
AppId={{258BC7EB-32CD-4C88-9DE1-0C9E3B1F624C}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=R0b0To
AppPublisherURL={#AppUrl}
AppSupportURL={#AppUrl}/issues
AppUpdatesURL={#AppUrl}/releases
VersionInfoVersion={#AppVersion}.0
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
UninstallDisplayName={#AppName}
UninstallDisplayIcon={app}\{#AppExeName}
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
OutputDir={#OutputDir}
OutputBaseFilename={#OutputName}
; 64-bit only: the engine DLL and Flutter's Windows embedder are x64 builds.
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Installs for the current user without admin rights by default; the wizard offers "all users" as an option.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; Close a running VaultExplorer during an upgrade instead of failing on locked files.
CloseApplications=yes
RestartApplications=no
; Broadcast WM_SETTINGCHANGE so shells pick up optional PATH changes.
ChangesEnvironment=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "addcli"; Description: "Add vaultexplorer-cli to PATH"; Flags: unchecked

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

; Uninstalling removes the program files. Settings and saved credentials live in the user's profile; they are kept
; unless the person answers Yes below. A silent uninstall always keeps them.

[Code]
function InitializeUninstall(): Boolean;
begin
  Result := True;
  // The running app would hold files open, or write them back. The mutex is created in windows/runner/main.cpp.
  while CheckForMutexes('VaultExplorerRunning') do
    if SuppressibleMsgBox('VaultExplorer is still running. Quit it (also from the notification area), then click OK.',
      mbError, MB_OKCANCEL, IDCANCEL) = IDCANCEL then
    begin
      Result := False;
      Exit;
    end;
end;

function RemoveTree(const Path: String): Boolean;
begin
  Result := not DirExists(Path) or DelTree(Path, True, True, True);
end;

// Same places as eraseDesktopData in lib/data/services/desktop_data_reset.dart.
procedure DeleteUserData();
var
  Docs: String;
  Ok: Boolean;
begin
  // The vault list goes first: its key is in the roaming folder, and a list without its key cannot be opened or
  // replaced. The mnt folder, where vaults are mounted, is never touched.
  Ok := RemoveTree(ExpandConstant('{localappdata}\VaultExplorer\data'));
  if Ok then
  begin
    Ok := RemoveTree(ExpandConstant('{userappdata}\com.aeidolon\vaultexplorer'));
    Ok := RemoveTree(ExpandConstant('{localappdata}\VaultExplorer\staging')) and Ok;
    Docs := ExpandConstant('{userdocs}\');
    DeleteFile(Docs + 'app_settings.json');
    DeleteFile(Docs + 'file_manager_toolbar.json');
    DeleteFile(Docs + 'text_editor_appearance.json');
    DeleteFile(Docs + 'containers_v2.json');
    DeleteFile(Docs + 'external_storages.json');
    // Only succeed when nothing is left inside.
    RemoveDir(ExpandConstant('{userappdata}\com.aeidolon'));
    RemoveDir(ExpandConstant('{localappdata}\VaultExplorer'));
  end;
  if not Ok then
    MsgBox('Some data could not be deleted. You can remove it by hand from %APPDATA%\com.aeidolon and ' +
      '%LOCALAPPDATA%\VaultExplorer\data.', mbError, MB_OK);
end;

procedure GetEnvPathKey(var RootKey: Integer; var SubKey: String);
begin
  if IsAdminInstallMode() then
  begin
    RootKey := HKEY_LOCAL_MACHINE;
    SubKey := 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment';
  end
  else
  begin
    RootKey := HKEY_CURRENT_USER;
    SubKey := 'Environment';
  end;
end;

function NormalizePathDir(const Dir: String): String;
begin
  Result := RemoveBackslashUnlessRoot(Trim(Dir));
end;

function PathContainsDir(const PathValue, Dir: String): Boolean;
var
  Remaining, Segment, Target: String;
  Semi: Integer;
begin
  Result := False;
  Target := NormalizePathDir(Dir);
  Remaining := PathValue;
  while Remaining <> '' do
  begin
    Semi := Pos(';', Remaining);
    if Semi > 0 then
    begin
      Segment := Copy(Remaining, 1, Semi - 1);
      Remaining := Copy(Remaining, Semi + 1, Length(Remaining));
    end
    else
    begin
      Segment := Remaining;
      Remaining := '';
    end;
    if (Segment <> '') and (CompareText(NormalizePathDir(Segment), Target) = 0) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure AddAppToPath();
var
  RootKey: Integer;
  SubKey, AppDir, OrigPath, NewPath: String;
begin
  GetEnvPathKey(RootKey, SubKey);
  AppDir := NormalizePathDir(ExpandConstant('{app}'));
  if not RegQueryStringValue(RootKey, SubKey, 'Path', OrigPath) then
    OrigPath := '';
  if PathContainsDir(OrigPath, AppDir) then
    Exit;
  if OrigPath = '' then
    NewPath := AppDir
  else if OrigPath[Length(OrigPath)] = ';' then
    NewPath := OrigPath + AppDir
  else
    NewPath := OrigPath + ';' + AppDir;
  if not RegWriteExpandStringValue(RootKey, SubKey, 'Path', NewPath) then
    Log('Could not update PATH to include ' + AppDir);
end;

procedure RemoveAppFromPath();
var
  RootKey, Semi: Integer;
  SubKey, AppDir, OrigPath, Remaining, Segment, NewPath: String;
  Changed: Boolean;
begin
  GetEnvPathKey(RootKey, SubKey);
  if not RegQueryStringValue(RootKey, SubKey, 'Path', OrigPath) then
    Exit;
  AppDir := NormalizePathDir(ExpandConstant('{app}'));
  Remaining := OrigPath;
  NewPath := '';
  Changed := False;
  while Remaining <> '' do
  begin
    Semi := Pos(';', Remaining);
    if Semi > 0 then
    begin
      Segment := Copy(Remaining, 1, Semi - 1);
      Remaining := Copy(Remaining, Semi + 1, Length(Remaining));
    end
    else
    begin
      Segment := Remaining;
      Remaining := '';
    end;
    if (Segment <> '') and (CompareText(NormalizePathDir(Segment), AppDir) = 0) then
      Changed := True
    else if Segment <> '' then
    begin
      if NewPath <> '' then
        NewPath := NewPath + ';';
      NewPath := NewPath + Segment;
    end;
  end;
  if not Changed then
    Exit;
  if (NewPath = '') and (RootKey = HKEY_CURRENT_USER) then
    RegDeleteValue(RootKey, SubKey, 'Path')
  else
    RegWriteExpandStringValue(RootKey, SubKey, 'Path', NewPath);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('addcli') then
    AddAppToPath();
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep <> usPostUninstall then
    Exit;
  RemoveAppFromPath();
  if UninstallSilent then
    Exit;
  if MsgBox('Also delete your settings, saved passwords and vault list for this Windows account?' + #13#10#13#10 +
    'Vault files are not deleted. This cannot be undone.', mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
    DeleteUserData();
end;
