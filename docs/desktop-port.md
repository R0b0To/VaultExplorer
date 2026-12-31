# Desktop port (Linux first, Windows next)

Status: **beta** on Linux and Windows; `build-release.yml` builds and publishes the packages with every release.
The notes below are the porting log, so some older "not yet" remarks are out of date.

**Honest file-call answers (ABI 17).** The file-level `ve_*` calls answer the same way for a disk container and a folder vault. `ve_list_directory` returns `VE_ERR_FAILED` when the filesystem backend reports a failed listing (it used to turn that into OK with an empty list for a disk container; a folder that does not exist still lists as empty on FAT, and NTFS / ext never report a failure, see `fs_ops.h`), `ve_read_file_chunk` returns OK with no bytes at the end of a file (it used to return `VE_ERR_FAILED` for a disk container), and `ve_get_space_info` returns `VE_ERR_FAILED` when the filesystem cannot report its space (it used to answer OK with 0 / 0, which the import guard in `desktop_transfers.dart` read as "volume full"). On the channel, `listDirectory` now gives `null` for a failed listing and `readFileChunk` gives `null` at the end of a file, as on Android. `ve_smoke_test` checks the end-of-file and missing-file answers on FAT, exFAT, ext4 and NTFS. Operations after unlock report `VE_ERR_FAILED` rather than `VE_ERR_MOUNT_FAILED`; the Dart host only maps `veErrMountFailed` for the unlock calls, so nothing there changed.

**Raw drives (ABI 14).** The desktop app can mount an encrypted disk or partition (BitLocker, VeraCrypt, LUKS) picked from the list of drives of the computer (see "Raw drives" below). `VE_ABI_VERSION` is 14: `ve_list_block_devices` and `ve_unlock_device` are new, on top of the composite-container calls of ABI 13.

**Update for v1.66.0 (ABI 13).** The numbers and file lists below that mention v1.50 / ABI 8 are history; the engine
library is at `VE_ABI_VERSION` 14 (`ffi/ve_engine.h`; ABI 10 added the `ve_archive_*` calls, ABI 11 the repair, header-backup and folder-vault check calls, ABI 12 the container tools: expand, grow the file system, hidden volume in an existing volume, ABI 13 composite containers, ABI 14 raw drives). Method coverage is now measured, not counted by hand:
`test/core/engine/desktop/desktop_method_coverage_test.dart` diffs `ChannelMethods` against the host, the crypto
handler, the Android-only defaults and the two explicit lists in `lib/core/engine/desktop/desktop_method_support.dart`
(see "Engine-channel coverage" under "Not yet"). CI (`ci.yml`, job `desktop_engine_linux`) now builds the Linux engine,
runs `ve_smoke_test` and `ve_mount_test`, and builds the Linux app.

**Expand, grow and hidden volume in an existing volume (Phase 1c).** `ffi/ve_tools.cpp` exposes eight calls over the same
`containers/container_create.cpp` / `container_expand_bitlocker.cpp` code Android's `container_lifecycle_bridge.cpp` calls:
`ve_expand_veracrypt`, `ve_expand_luks`, `ve_expand_bitlocker`, `ve_grow_veracrypt_fs`, `ve_grow_luks_fs`,
`ve_grow_bitlocker_fs`, `ve_hidden_analyze` and `ve_hidden_create_in_existing` (a params struct, like `ve_create`). The fd-taking
calls close every descriptor they are given on every path, invalid-argument paths included (checked in the smoke test with
`fcntl`); the worker isolate opens the container and the keyfiles itself, keyfiles first. Passwords cross as raw UTF-8 bytes and
are wiped on every side. `DesktopVolumeTools` (`desktop_volume_tools.dart`) is what `VeraCryptToolsHandlers.kt` does around the
native calls: argument validation and the success map. Both answer with the engine's own numbers (`outcome`, `fsStatus`,
`fsKind`); what an outcome means (`PASSWORD_INCORRECT`, `NOT_EXPANDABLE`, `NOT_LARGER`, `KEYFILE_ERROR`, `NOT_LUKS`,
`INVALID_HEADER`, `CONTAINER_IN_USE`, `NOT_BITLOCKER`, `DISK_UNSUPPORTED`, `PARTITION_UNSUPPORTED`, `UNSUPPORTED_FS`,
`NO_SPACE`, `INVALID_VOLUME`, `IO_ERROR`, and their messages) is decided once, for both platforms, in
`lib/core/api/veracrypt_tool_outcomes.dart` and applied by `VeraCryptToolsApi` (tested in
`test/core/api/veracrypt_tool_outcomes_test.dart`). Before this the table was written out in Kotlin and again in Dart. An unlocked container file is refused (`CONTAINER_IN_USE`) by file identity, not by path
(`platform/file_identity.h`). Nothing here depends on mounting.
Windows note: the CRT reports `st_ino` as 0, so the old `(st_dev, st_ino)` comparison would have called every file on one drive
"the same file" and refused every expansion while any vault on that drive was unlocked; the Windows branch now asks the OS
(`GetFileInformationByHandle`, `ve_win_same_file` in `ve_win_platform.cpp`) and fails closed. Tested by the "tools" section of
`ve_smoke_test` (`./ve_smoke_test tools`: VeraCrypt expand + grow on ext4, NTFS and FAT, keyfile-only credential, LUKS1 and LUKS2,
a hidden volume added to an existing volume and unlocked afterwards, refusal while unlocked, wrong password, not-larger,
invalid arguments with descriptor-closing checks, BitLocker refusals) and `desktop_volume_tools_test.dart` (fake engine).
Not exercised: the BitLocker *success* paths (no BitLocker fixture), containers over 2 GiB on Windows, the Windows file-identity
call itself, and the Dart side (no Dart SDK where this was written; run `flutter test` and `flutter analyze`).

**Composite containers (Phase 1d).** One standard VeraCrypt volume spread over several ordinary files ("carriers": images, videos,
anything that is not an archive) that each keep their own content and carry their share of the volume after it. `ffi/ve_composite.cpp`
exposes `ve_composite_profile` (read-only: sizes the carriers in the canonical order, the record layout is in `ve_engine.h`),
`ve_composite_create` and `ve_composite_unlock` (params structs) over the same `containers/carrier_profiler.cpp`,
`composite_map.cpp` and `container_create_composite.cpp` that Android's `jni/composite_bridge.cpp` calls, in the same sequence
(canonical order, profile, derive the extents, then create or unlock; unlock mounts the file system the way `ve_unlock` does). Carriers
cross as host paths and the engine's carrier cache opens them itself (`io/host_file.h`, Windows-safe); only the keyfiles are
descriptors, and the ownership rule is the one the other calls follow (the call closes them on every path). `DesktopComposite`
(`desktop_composite.dart`) is what `CompositeContainerHandlers.kt` does around the native calls: argument checks (`INVALID_ARGS`,
`MAX_CONTAINERS`), the profile map `VaultCompositeApi` decodes (`PROFILE_FAILED` when it cannot be produced), create answering true or
false, and unlock failing with `AUTH_FAIL` whose message and details are the engine's reason (`INCORRECT_PASSWORD_OR_INVALID_CONTAINER`,
`COMPOSITE_CARRIERS_INCOMPLETE`, `NO_EXTENTS_DETECTED`, `KEYFILE_FAILED`, `FILESYSTEM_MOUNT_FAILED`), or `CANCELLED`. A composite
session is registered as `composite:<first carrier exactly as the app gave it>`, the key the app saves, so lock, status, auto-lock and
the optional OS exposure treat it like any other session. Differences from Android that the app cannot see: `payloadOffsets` is not
needed (the engine reads each carrier's own header-keyed trailer), `extentLengths` only says how much capacity was asked for (its
sum), the unlock result lists the root (Android's is empty), and create takes no operation id (the shared code ignores it too, so there
is no progress or cancel on either platform). Two things changed in code shared with Android, both fixes: `createCompositeContainer` /
`prepareCompositeSession` leaked the keyfile descriptors on their early returns (a scope guard now closes them until
`applyKeyfilesToPassword` takes them over), and desktop `ve_composite_create` refuses a volume that is too small (under 300 KiB), a
password over 128 bytes, or no credential at all BEFORE touching any carrier, because the shared create grows every carrier file first
and only then checks size and password length. Smoke-tested by `./ve_smoke_test composite`: profile (formats, tiers, alignment, files
untouched, invalid arguments), create refusals that leave every carrier byte-identical, create over three carriers of three formats,
unlock in three different carrier orders with files written in one session read back in the next, wrong password, missing carrier, a
plain file (no key derivation), read-only unlock (write refused, carriers untouched), keyfile-only create and unlock, and descriptor
closing on every failure path; `desktop_composite_test.dart` covers the Dart half with a fake engine. A session slot is held for the
duration of a composite call, so two composite calls never pick the same free slot (a normal unlock started at the same moment is not
coordinated with them, as on Android). **Split containers are not done**: `unlockSplitContainer` stays in
`desktopPendingMethods`. Android's `unlockSplitContainer` is a plain delegate to `unlockContainer` and the app does not call it; real
split support there is in the unlock path (a FUSE-backed joined source), and a composite is not equivalent (it is VeraCrypt-standard
only and every part would have to carry a trailer). On desktop it needs an engine-level joined source that feeds the normal unlock
for any format; that is the remaining half of Phase 1d. The "Container splitter" tool (split and join to files) works.
Not exercised: the Dart side (no Dart SDK where this was written; run `flutter test` and `flutter analyze`), Windows, and the Android build
of the shared-code change.

**Check & Repair and header backup (Phase 1b).** `ffi/ve_repair.cpp` wraps `containers/container_repair.cpp` (diagnose and
restore an unmounted container file, diagnose and check a mounted volume's file system, export and restore the header
region) and `ffi/ve_foldervault.cpp` gains `ve_fv_check` / `ve_fv_repair` over `foldervault/fv_check.cpp` plus
`ve_fv_config_file_name` / `ve_fv_validate_config`. The fd-taking calls close the descriptor they are given, exactly like
the JNI layer (a call refused for bad arguments, or by an unreadable keyfile, closes the container descriptor too; the
smoke test checks it); the worker isolate opens the files (so no descriptor crosses an isolate or leaks) and keyfile descriptors are
opened before the target's. `DesktopRepair` (`desktop_repair.dart`) is what `RepairHandlers.kt`,
`HeaderBackupHandlers.kt` and `FolderVaultChecker.kt` do around the native calls: argument mapping, the outcome-to-error-code
mapping (`PASSWORD_INCORRECT`, `PASSWORD_REQUIRED`, `INVALID_VAULT`, `BACKUP_INVALID`, `SIZE_MISMATCH`,
`UNRECOGNIZED_FILE`, `HEADER_UNREADABLE`, ...), the report maps, and the config-file restore (validated, then written beside
the vault's copy and renamed over it). The live repair log is `VE_EVENT_REPAIR_LOG`, forwarded to Dart as `onRepairLog`.
A mounted folder vault is used as the credential by slot (`session_vol`), so its keys never leave the process. The folder
vault is addressed by path and CryFS gets the same `localStateDir` / `tempDir` as unlock. Tested by
`desktop_repair_test.dart` (fake engine) and the folder-vault section of `ve_smoke_test` (check structure-only / wrong password
/ deep / slot credential, refused repair without credentials, config name and validation, for all three formats). Not yet
exercised here: the container-file calls against real VeraCrypt/LUKS files (the engine's own tests cover container_repair),
and Windows (`container_repair.cpp` uses `pread` on a CRT descriptor; Phase 3 verifies that path).

**Archives (Phase 1a).** `ffi/ve_archive.cpp` exposes the archive engine that was already compiled
into the desktop library: `ve_archive_scan`, `ve_archive_extract_entry` (to memory, a host file or a vault file) and
`ve_archive_extract_all` (to a host folder or a vault folder, with progress and cancel). A source is a vault file or a host
file; split sets (`.7z.001`, `.z01` + `.zip`) are found next to the opened file with `std::filesystem` or `ve_list_directory`.
Everything goes through the public `ve_*` stream/write calls, so folder vaults work and **no plaintext is staged on disk
for an in-vault archive** (Android's JNI path is block-volume only and stages folder-vault archives to cache files).
`desktop_archive.dart` maps the eight `VaultArchiveApi` methods plus `pickArchiveFile` and `pickExtractFolder` (the generic
folder picker the extract/export/tool screens share) onto those calls. Browse staging (`archiveStageBrowseEntry`) is the one
place a plaintext file exists: a directory from the app's staging area (`DesktopStagingManager`, the one drag-and-drop and
the clipboard use: `%LOCALAPPDATA%\VaultExplorer\staging` on Windows, owner-only DACL and not content-indexed, `$XDG_RUNTIME_DIR` or the
system temp folder on Linux, a lock file per batch so a second running instance never touches it). The file is named
`archive_browse_<n>` plus the entry's extension only -- the entry's own name never reaches the disk. Only `archive_browse_*`
files directly inside the directory can be discarded; they are removed when the vault locks and at shutdown, and a crashed
run's directory is purged at the next start (`DesktopTransferService.purgeStaleAtStartup`). Tested by `ve_archive_test` (CMake host test, real libarchive, fake vault: short stream reads, split sets,
folder-vault finish semantics, cancel and failure cleanup; also clean under ASan/UBSan) and
`desktop_archive_test.dart`.

`ve_archive_create` writes archives from vault or host sources into a host file or a vault file, or as split parts
(zip `name.z01 ... name.zip`, 7z `name.7z.001 ...`; a part never replaces an existing file, and a failed or cancelled
run removes what it wrote). Sources are opened only while the archive is working on them. The 7z and ISO writers assemble
their output in a temporary file found through `$TMPDIR` (`TMP`/`TEMP` on Windows), so the call takes a `temp_dir`:
`DesktopArchive.createArchive` takes a directory from the same staging area for the duration of the call and
removes it afterwards (Android points the same variable at its app cache). Progress is in source bytes, as on Android.
Known gaps: per-filesystem name sanitising when extracting to Windows (reserved names, `?*"<>|`) -- the engine rejects
`..` and `:`, but a name the host file system cannot hold fails that extraction; and, observed with libarchive 3.7.2 under
LeakSanitizer, a cancelled ZIP creation leaks about 280 KB inside the engine's cancel path (`archive_write_fail` followed
by `archive_write_free` in `archiveCreate`; the vendored libarchive was not checked, and the engine is shared with
Android, so it is not changed here).

**Rebased onto the latest v1.50.0 main** (the second 1.50.0 snapshot, which adds in-place ext/NTFS grow, Cryptomator
symlinks, the Cryptomator key-file backup option and the format probe). The port was first written against v1.39.0;
it now sits on top of main:
main's versions of every shared file are kept (they carry fixes the old snapshot lacks, e.g. the
container-creation header randomisation and the `-1 = missing` file-size contract) and only the port's
own edits are re-applied. Re-verified since the rebase: the Linux engine (FAT / exFAT / NTFS / ext4, hidden
volumes, password change, crypto, digests, single-file tool, folder vaults, native ext4/NTFS symlinks). **Not** re-verified: the
Windows build/Wine run (it predates the rebase), and all Dart (no Flutter SDK was available: run
`flutter pub get` -- `pubspec.lock` was not regenerated -- then `flutter analyze` first).

## How it fits together

```
Dart UI + VaultXxxApi classes        (unchanged)
        |  MethodChannel (engine channel)
        v
desktop_engine_binding.dart          custom WidgetsFlutterBinding: answers ONLY the engine channel
        |                            in-process; every other channel goes to Flutter as usual
        v
desktop_engine_host.dart             same method names / argument + result shapes as the Kotlin handlers
        |  EngineWorkerPool (4 isolates, least-loaded dispatch)
        v
ve_native.dart                       dart:ffi bindings (blocking, isolate-only), in packages/ve_engine so that
                                     the command-line tool (packages/ve_cli, docs/cli.md) shares them
        |
        v
libvaultexplorer_engine              C ABI: android/app/src/main/cpp/ffi/ve_engine.h
        |
        v
the same C++ engine Android uses     (session/, io/, containers/, filesystems/, crypto/)
```

Android is untouched: the JNI bridges and Kotlin are not involved on desktop, and
`VAULTEXPLORER_DESKTOP` defaults to OFF.

## Build and test the engine (Linux)

    scripts/build_desktop_engine.sh
    build/desktop-engine/ve_smoke_test fat exfat ntfs ext4     # expect: "N checks, 0 failed"

Install `nasm` and `make` too (`sudo apt install nasm make`; MSYS2: `nasm`, `make`, `diffutils`): libjpeg-turbo (image
thumbnails, see "Image thumbnails") and FFmpeg (video thumbnails, see "Video thumbnails") build their SIMD / assembly
code with NASM, and FFmpeg has its own `./configure` + `make`. Without NASM the build still works, with a CMake
warning, and decoding is slower; without `make` the CMake configure **fails** (a silent fallback would only look like a
slow engine); `-DVE_WITH_FFMPEG=OFF` builds without native video thumbnails on purpose, and every video thumbnail then goes
through libmpv. The native thumbnailers have host tests:

    cmake --build build/desktop-engine --target thumb_test video_thumb_test
    build/desktop-engine/thumb_test                                                              # images
    build/desktop-engine/video_thumb_test android/app/src/main/cpp/imaging/test/fixtures         # videos

All the C++ host tests (volume manager, folder vaults, archive, containers, imaging; 40 `ctest` entries, `avif_test` among them when the engine has AVIF, `heic_test` and `media_edit_test` when it has FFmpeg, `qr_test` when it has ZXing and `tree_scan_test` always) build and run in
the desktop configuration too:

    cmake --build build/desktop-engine --target host_tests
    (cd build/desktop-engine && ctest --output-on-failure)       # expect: 100% tests passed

They always build with `assert` enabled, also in a Release build (`-UNDEBUG` in `CMakeLists.txt`): many of them check with
plain `assert()`, and with `NDEBUG` such a test passes without checking anything. The folder-vault and volume-manager tests
link `crypto/user_entropy.cpp` in this configuration, because the desktop `foldervault_core` mixes user entropy into key generation.

## Run the app on Linux

0. Linux packages for the secret store (saved vaults and credentials live in the OS keyring):

       sudo apt install libsecret-1-dev libjsoncpp-dev      # build time
       # runtime: a keyring service must be running (gnome-keyring, or KWallet on KDE)

1. The runner already exists (`linux/`) and `linux/CMakeLists.txt` bundles
   `build/desktop-engine/libvaultexplorer_engine.so` next to the app, so build the engine first
   (`scripts/build_desktop_engine.sh`). Point `VE_ENGINE_LIBRARY` at the .so instead while developing.

2. `flutter pub get && flutter run -d linux`  (regenerates `linux/flutter/generated_plugin*` for the
   plugins this version of the app uses)

**Dev loop.** The engine is a separate build. After changing anything under
`android/app/src/main/cpp/`, re-run `scripts/build_desktop_engine.sh`, then either rebuild the app
(the bundle only gets the new `.so` when the Linux build runs) or skip the bundling step while
developing:

    VE_ENGINE_LIBRARY=$PWD/build/desktop-engine/libvaultexplorer_engine.so flutter run -d linux

If the app reports the engine is "out of date" (ABI mismatch) or `undefined symbol: ve_...`, the `.so`
in the bundle is older than the Dart code: rebuild the engine and the app.

On first run expect some rough edges: methods the desktop host does not implement yet reply `null`
and are logged once in debug builds as `[desktop-engine] not implemented yet: <method>`. Paste
those lines back and they become the to-do list.

## Linux packages

`build-release.yml` publishes four Linux packages. They are all made from the same bundle (`flutter build linux --release`)
by scripts in `packaging/linux/`, which take `<bundle-dir> <version> <out-dir> [build-number]` and can be run locally:

| Package | Script | Built in job | Notes |
|---|---|---|---|
| `.tar.gz`, `.deb` | `build_packages.sh` | `linux` (Ubuntu 24.04) | The `.deb`'s dependencies come from `dpkg-shlibdeps`. |
| `.AppImage` | `build_appimage.sh` | `linux` (Ubuntu 24.04) | One file, nothing installed. |
| `.rpm` | `build_rpm.sh`, `vaultexplorer.spec` | `linux_rpm` (`fedora:44` container) | Named `...-linux-x64.fc44.rpm`; installs on Fedora 44 and newer. |

- **Why the RPM has its own job.** `rpmbuild` computes the package's library requirements from the bundle's ELF files, so they
  name the sonames of the release the bundle was built on (`libjsoncpp.so.26` on Fedora, `.so.25` on Ubuntu). The job repeats
  the engine and app build of the `linux` job: keep the two in step. The container image is pinned to the oldest supported Fedora,
  because the build machine's glibc is the package's floor: a first build on Fedora 45 required glibc 2.44 and would not install
  on Fedora 44. Move it up only when the older release goes end of life; the release notes read the release from the file name.
- **AppImage contents.** Like the `.tar.gz` it uses the system's GTK 3, GLib, libsecret and libmpv. It carries only the
  libraries the bundle needs that a distribution does not install by default (those matching `VE_APPIMAGE_EXTRA_LIBS`, default
  jsoncpp), in `usr/lib/vaultexplorer/appimage-libs`, which `AppRun` puts on `LD_LIBRARY_PATH`. The glibc and libstdc++ of the build
  machine are the floor; the script prints the versions the bundle needs (for 1.75.0: glibc 2.38, libstdc++ from GCC 13). `appimagetool` is downloaded once, pinned by version and
  SHA-256. No update information is embedded unless `APPIMAGE_UPDATE_INFO` is set.
- **OS mounts and raw drives.** Neither format is sandboxed, so they are not blocked the way they are in a Flatpak (not yet
  tested with the AppImage on a real desktop).
- **Not shipped.** A Flatpak would drop OS mounts and raw drives (see `docs/os-mounts.md`) and needs every engine dependency
  declared for an offline build.

Local build, for example in a Fedora toolbox with the build dependencies installed:

    scripts/build_desktop_engine.sh && flutter build linux --release
    bash packaging/linux/build_rpm.sh build/linux/x64/release/bundle 1.66.0 dist 67
    bash packaging/linux/build_appimage.sh build/linux/x64/release/bundle 1.66.0 dist

## Windows

Status: the engine builds as a self-contained `vaultexplorer_engine.dll` and **passes the full engine smoke
test (300 checks: FAT / exFAT / NTFS / ext4, creation, hidden volumes, password change, crypto, digests,
single-file tool) when run under Wine.** That is a strong signal, not a substitute for running it on real
Windows: please run the test there once (below). The Flutter runner has now launched on Windows with
`VE_ENGINE_LIBRARY`; DLL bundling, file dialogs and the secret store still need a fuller check.

Build the engine (either way produces the same DLL):

    scripts/build_desktop_engine_windows.sh                # from Linux, cross-compiling with MinGW-w64
    # or, natively in an MSYS2 UCRT64 shell (install these tools once):
    pacman -S --needed mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-nasm make diffutils git
    cmake -S android/app/src/main/cpp -B build/desktop-engine-win -G Ninja -DVAULTEXPLORER_DESKTOP=ON -DCMAKE_BUILD_TYPE=Release
    cmake --build build/desktop-engine-win --target vaultexplorer ve_smoke_test

Check it on a Windows machine: copy `vaultexplorer_engine.dll` and `ve_smoke_test.exe` somewhere and run
`ve_smoke_test.exe fat exfat ntfs ext4` (takes a few minutes; expect `N checks, 0 failed`).

Run the app on Windows:

1. `flutter create --platforms=windows .`
2. Bundle the DLL: in `windows/CMakeLists.txt`, next to the other `install()` calls:

       set(VE_ENGINE_DLL "${CMAKE_CURRENT_SOURCE_DIR}/../build/desktop-engine-win/vaultexplorer_engine.dll")
       install(FILES "${VE_ENGINE_DLL}" DESTINATION "${CMAKE_INSTALL_PREFIX}" COMPONENT Runtime)

   (or set `VE_ENGINE_LIBRARY` to the DLL's full path while developing).
3. `flutter pub get && flutter run -d windows`

For repeat builds from PowerShell, run `scripts/build_windows.ps1 -Run`. It prepares Flutter packages when
`.dart_tool/package_config.json` is missing, rebuilds `vaultexplorer_engine.dll` with the MSYS2 UCRT64 toolchain,
builds the Flutter Windows app, copies the DLL next to the runner, and optionally starts it. Add `-PubGet` to
force a package refresh, `-Configuration Release` for a release build, or `-Msys2Root <path>` when MSYS2 is not
installed under `C:\Tools\msys64`, `C:\msys64` or `C:\msys2`. The script checks whether the runner or DLL is locked and stops with a message; close the app before rebuilding. It checks for the
MSYS2 UCRT64 CMake, Ninja, GCC and G++ tools but does not install them; see the package command above.

What the Windows port changed, and why (all behind the desktop/Windows switches, so Android is unchanged):

- POSIX stand-ins: `pread` / `pwrite` over CRT descriptors, `getline`, `random()` (backed by the OS CSPRNG),
  stub `ioctl` / `fcntl` / `getuid` ..., and header stand-ins (`ffi/compat_win/`: termios, pwd, grp,
  sys/ioctl, sys/select, arpa/inet). They only exist so the vendored C code (ntfs-3g, e2fsprogs,
  dislocker) compiles and links; the engine does not use those paths on Windows. `ffi/compat_win` is added
  to the include path on Windows only: on Linux it would shadow real system headers.
- Host files are opened through `hostOpen()` (`io/host_file.h`): plain `open()` on Android / Linux, but on
  Windows a UTF-8 path in binary mode. The C runtime's default text mode corrupts any binary file (it
  translates CR/LF and treats byte 0x1A as end-of-file) and cannot open non-ASCII paths. Caught by the
  import/export round-trip in the smoke test.
- `Common/Endian.h` allows little-endian Windows explicitly (it deliberately refuses unknown platforms).
- zlib is vendored (MinGW has none); libarchive is built without a regex library (MinGW has none).
- Not applicable on desktop: Android's USB host mode (a drive is opened as a disk by the OS instead, see "Raw drives"), the Android file-descriptor tricks.
- Newer MinGW compilers (GCC 14+) make several legacy-C constructs hard errors (implicit function
  declarations, int/pointer conversions). The vendored C libraries still contain a few, so the desktop build
  declares the POSIX functions they use (`ffi/compat/ve_win_types.h`, force-included into every vendored C
  target) and keeps `-Wno-error=` for the remaining legacy patterns on those targets only. A strict-mode
  pass over all 568 vendored C files (compile commands re-run with the implicit-declaration / int-conversion /
  pointer-type diagnostics forced to errors) is clean apart from what those flags cover.

## What works (design scope of this cut)

Add a vault (multi-select file picker), probe, unlock (VeraCrypt / LUKS / BitLocker / plain block
images, keyfiles, hidden-volume protection, cached derived keys passed through), unlock progress
events, cancel, **create** (VeraCrypt, LUKS1/2, optional embedded hidden volume; built under a
temporary name next to the destination and renamed into place only when complete), browse, read,
write, create directory, rename, delete, set mtime, copy between volumes, space info, vault information
screen, lock. **Import** (pick files or a folder, conflict resolution skip / overwrite / keep both,
free-space guard, progress, cancel, delete-sources-after-import) and **export** (to a folder, "save as",
extract-to-path), with the same progress and per-item events the Android handlers push. **Image
thumbnails and previews** (Flutter codecs, PNG output, IMAGE_TOO_LARGE guard), **full-resolution images in the
viewer** (`getMediaFileSize` / `readMediaFileChunk`, which the viewers use in place of `getFileSize` /
`readFileChunk`), **video thumbnails** (see "Video thumbnails" below), **open with / open link /
open local file** via the desktop's default handler.

**Crypto primitives** (`hashPassword`, `hashPasswordSha256`, `pbkdf2`, `hmac`, `scrypt`, `argon2id`,
`aesGcmEncrypt/Decrypt`, `aesCbcDecrypt`, `xchacha20Poly1305Open`) run in the native engine, the same
implementations Android uses (`ffi/ve_crypto.cpp`), so app-lock hashes, the encrypted thumbnail cache and
authenticator-backup imports behave identically. The engine smoke test checks them against reference
vectors generated by independent libraries (hashlib, argon2-cffi, cryptography, PyNaCl). The cached
derived-key and biometric-key calls are Android Keystore features and answer "none / unsupported".

**Change password** (VeraCrypt and LUKS1/2; PIM, keyfiles) and the **checksum tool** (MD5 / SHA-1 /
SHA-256 / SHA-512 in one pass over a vault file or a host file; also what the thumbnail cache uses to
derive its keys). LUKS reports a wrong old password as `AUTH_FAIL`; a failed change leaves the old
password working (covered by the engine smoke test).

**Single-file encryption tool** (`encryptSingleFile` / `decryptSingleFile`: .vxenc / .aes / .age, passwords and
keyfiles (not for age), progress, cancel): the output is built under a temporary name beside the destination and
renamed into place only when complete, so a wrong password or a cancel never leaves a partial file. The
tool never replaces an existing file (its own source included): a taken name is saved as "name (1)".
Typed text (`encryptSingleFileFromMemory`, `ve_single_file_encrypt_buffer`, ABI 27) reaches the engine in memory and is
saved the same way.

**Container splitter** (`splitContainer` / `joinContainer`): `ve_xfer_split` / `ve_xfer_join` (ABI 20) over the portable `cpp/xfer`
code, the same code Android runs through `jni/xfer_bridge.cpp` -- part naming (`<name>.001`, `<name>.part1`), sequence resolution,
`manifest.json`, the copy loops and the clean-up after a failure or cancel exist once, so a split made on one platform joins on the
other. `DesktopSplitJoin` is only the channel contract: progress is the engine's `veEventSplitJoinProgress` (forwarded as
`onSplitJoinProgress`), cancel is `cancelSplitJoin` -> `ve_op_cancel`, a cancel answers `CANCELLED` and any other failure `IO_ERROR`.
A cancelled split keeps the finished parts and drops the one in flight; a join is built under a temporary name and renamed
into place when complete, and opens one part at a time. Tested by `xfer_test` and `ve_xfer_test` (CMake host tests).
(Mounting a split container directly without joining it is a separate feature
and is not ported yet.)

**Privacy note on "open with":** Android streams the file to the other app through a pipe, so no plaintext
reaches storage. A desktop app can only be given a file, so one decrypted copy is written to a
contained, owner-only directory (under `$XDG_RUNTIME_DIR` when available), deleted when the vault is
locked or the engine shuts down, and purged on the next start after a crash. Links are limited to
http / https / mailto. The app's secret store (`readSecure` / `writeSecure` / ... / `containsKeySecure`) is backed by
the OS keyring, so saved vaults and credentials persist; without a keyring service the writes fail soft
(`false`) and a one-time hint is printed.

Ending the app runs a clean-up first (`AppLifecycleListener.onExitRequested`): every unlocked vault is
locked (its key material wiped in the engine) and any decrypted "open with" copies are deleted, rather than
relying on the next start's purge. A crash or kill -9 still falls back to that purge. The app asks to exit
when its last window closes with `ServicesBinding.exitApplication(AppExitType.cancelable)`, never
`required`: a required exit skips the question and so skips this clean-up.

### Windows of the app (Linux and Windows)

Every window is a peer, as in a desktop file manager: closing the first one does not close the others, and the
app ends when the last one is gone.

- `main()` starts the app with `runWidget`, not `runApp`, when `DesktopWindowing.ensureReady()` succeeds. Nothing is
  drawn in the runner's own window (it is never shown: the runners only show it after its first frame). The root
  is `DesktopAppHost`, a `ViewCollection` of the main window (`VaultExplorerApp`) and the secondary windows
  (`SecondaryWindows`: file manager windows, vault settings).
- `DesktopWindowPolicy` holds the rules (pure Dart, tested without Flutter): the main window closing closes the
  windows that only serve it (vault settings) and leaves the independent ones (file manager windows); the app ends
  when no main window and no independent window is left; a lock brings the main window back (it draws the lock
  gate) *before* closing the others, or the app would exit instead of locking.
- `MainShell` is more than a page: while it is on screen it answers the file manager windows
  (`FileManagerEnvironment`), forwards lifecycle changes to the auto-lock, and carries out the app lock. If the main
  window is closed while file manager windows stay open, `DesktopSessionKeeper` takes those three jobs over from the
  app's providers, so the remaining windows keep working and stay auto-locked. It lets go when a lock reopens the
  main window.
- Without native windows (Android, `VE_MULTI_WINDOW=0`, or an embedder that refuses them) the app runs in the
  runner's single window exactly as before. If only the main window cannot be created, it is drawn in the runner's
  window instead, and closing it ends the app.
- Screenshots and screen recordings (`setSecureScreen`, the "secure screen" setting and Decoy Mode): on Windows the runner
  calls `SetWindowDisplayAffinity` on every window of the app (`WDA_EXCLUDEFROMCAPTURE`, or `WDA_MONITOR`, a black
  rectangle, before Windows 10 version 2004), and on a window opened later when that window first talks to the runner
  (its caption or placement call); `desktop_window_security.dart` sends the call. Linux: X11 and Wayland give an application no way to keep its own window out of a capture, so
  nothing is attempted and the call answers `false`. `setRecentsSnapshotBlocked` stays a no-op on desktop (there is no
  recents snapshot); whether the taskbar thumbnail or Alt+Tab preview of a protected window shows its content has not been checked.

### Locking when the session locks (Linux and Windows)

Android locks the app and the vaults when the screen turns off. Desktop has no such event, so the
`ve_desktop_transfer` plugin watches the operating system's equivalent and tells Dart once per lock
(`vaultexplorer/session_lock`, method `sessionLocked`; `DesktopSessionLockSource` forwards it to
`VaultEngineEvents.notifyScreenOff`, the same path as Android's screen-off, so `SessionLockController.handleScreenOff`
and every screen-off setting apply unchanged, including "Screen Lock Only").

- **Windows** (`ve_session_lock_win.*`): a hidden window receives `WM_WTSSESSION_CHANGE` for this session (lock, and
  console / remote disconnect) and the suspend power notification. Unlock, reconnect and resume are ignored.
- **Linux** (`ve_session_lock_linux.*`, GIO only): the screen-saver `ActiveChanged(true)` signal of GNOME, KDE and
  other freedesktop desktops, Cinnamon, MATE and Xfce on the session bus; and on the system bus systemd-logind's
  `Lock` and a `LockedHint` turning true **for this session only**, plus `PrepareForSleep(true)`. Without logind the
  session-bus part still works.
- Events that arrive together (GNOME sends several for one lock) are folded into one within two seconds.
- Not done: macOS, and the display turning off without a lock (idle blanking) on either platform.

Tests: `packages/ve_desktop_transfer/linux/test/run_session_lock_test.sh` runs the Linux watcher against a private
D-Bus daemon with a fake logind and desktop (needs `libglib2.0-dev` and `dbus`);
`packages/ve_desktop_transfer/windows/test/ve_session_lock_win_test.cpp` drives the Windows watcher's window with the
real messages (build it with MinGW and run it on Windows or under Wine, command in its header);
`test/core/services/desktop_session_lock_test.dart` covers the Dart side. The settings wording on desktop ("Lock App
When the Computer Locks") comes from three strings staged in `scripts/update_l10n_keys.dart`.

### Scheduled sync (desktop)

Android runs a rule's daily scheduled sync natively: an exact alarm starts a headless Flutter engine that unlocks the
vault with the stored automation password. Desktop stores no vault password, so it does the one thing it can without
one: while the app is open **and the vault is unlocked**, `SyncCoordinatorService` (with `runScheduledInApp`, on for
desktop in `syncCoordinatorServiceProvider`) checks every 30 seconds whether a rule's daily time has come and queues the
rule through the same per-vault `SyncRunScheduler` as every other trigger, so it can never overlap another run.

- The schedule is the rule's `SyncTargetBinding` (`scheduledRun`, `scheduledTimeMinutes`), the same record Android
  reads. The rule editor writes it and calls `reloadConfig`, which re-reads the schedules of the vault.
- `ScheduledRunTracker` decides when a run is due: from the time until 15 minutes after it, once per day. A computer
  that wakes shortly after the time still runs it; a run that came due while the vault was locked or the app closed is
  skipped, not replayed later. The tracker is pure and tested in `test/features/sync/scheduled_run_tracker_test.dart`.
- The editor shows the switch on desktop with its own wording and none of Android's prerequisites (automation access,
  notification permission, exact alarms); `scheduleVaultSync` is only called on Android.
- Not done: running while the vault is locked (it would need the vault password stored on the machine, which was
  decided against), and autostart to keep the app running overnight. With **Close to tray** (below) the app can stay
  running in the tray, so the scheduled sync keeps its 30-second check while the window is hidden.

## Close to tray

Settings > Security > **Close to tray** (desktop only, off by default). With it on, closing the main window hides it in
the system tray instead of ending the app. The tray menu has **Show VaultExplorer** and **Quit**, and a left click on
the icon shows the window.

- **Hidden, not closed.** The main window is hidden natively and keeps its Flutter view, so `MainShell`, auto-lock, the
  lifecycle hand-over to `SessionLockController` and any playback carry on unchanged. `DesktopWindowPolicy` still counts
  the window as open, so the app lives until **Quit** (or the tray setting is turned off, which shows the window again).
  The windows that only serve the main window (a vault's settings) close with it, as when it is closed for real;
  independent file manager windows stay open.
- **Quit** goes through `AppWindows.quitApp` -> `DesktopWindowPolicy.exitRequested` -> the same cancelable exit as any
  other, so the desktop clean-up runs (every vault locks, decrypted "open with" copies are deleted).
- **Only when the tray is really there.** `DesktopTray.isActive` is true only after the platform put the icon in the
  tray. Without one, closing the window ends the app as before: the window must never be hidden behind an icon nobody
  can see. If hiding fails at close time the window is closed for real.
- **Windows.** The runner owns a `Shell_NotifyIcon` icon (on its never-shown window, `flutter_window.cpp`) with a native
  pop-up menu; Dart sends the words (`trayCreate` / `trayUpdate` / `trayDestroy` on the `vaultexplorer/window` channel)
  and gets `trayAction` back. The icon is added again when Explorer restarts (`TaskbarCreated`). `setWindowVisible`
  hides and shows a window by view id.
- **Linux.** A StatusNotifierItem with a `com.canonical.dbusmenu` menu, served from Dart with the `dbus` package
  (`lib/core/windowing/tray/linux_tray.dart`), like MPRIS. It starts only when a `StatusNotifierWatcher` with a host is
  on the session (KDE Plasma, XFCE, Cinnamon, GNOME with the AppIndicator extension; plain GNOME has none, so closing
  exits there). Hiding and showing a window goes through the desktop plugin's `setWindowVisible`, which finds the GTK
  window of a view with `fl_view_get_id`.
- Flutter's window API (`WindowController`) can minimize a window but has no hide, hence the native calls.
- Not done: a tray icon state for "locked", extra menu entries (lock all vaults), and starting hidden in the tray.

## Where the desktop app keeps its data

- **Vault list and storage locations.** `containers_v2.json` and `external_storages.json` are no longer written to the
  Documents folder (which OneDrive Known Folder Move and similar clients copy to the cloud). Each is one record in
  `PrivateRecordFile`: `%LOCALAPPDATA%\VaultExplorer\data` (never the roaming profile) on Windows,
  `$XDG_DATA_HOME/vaultexplorer/data` on Linux, sealed with AES-256-GCM under a random per-record key held in the OS key
  store (DPAPI / libsecret). The key store answers `null` both for "missing" and for "unreadable", so a key is only created
  when no sealed file exists, and a sealed file that cannot be opened is never overwritten (`PrivateRecordUnavailable`;
  the in-memory list stays empty, saving is refused, and the next load retries). A record that does not open with the key
  is moved aside as `<name>.json.unreadable`. With no usable key store (a Linux session without a keyring) a new record is
  kept as plain JSON in the same private folder instead of being lost, and is sealed on the next save once a key can be
  stored. There is no migration: an older version's `containers_v2.json` in Documents is not read and not deleted --
  if that folder is synced, delete the file there.
- **Remembering.** On desktop the create flow starts with "remember this container" off.
- **Session only.** Settings > Security > "Don't save vault list" (desktop) turns on `SessionOnlyMode`: while it is on,
  the vault list and storage locations stay in memory and nothing that identifies a vault is written. Saved records that
  already exist are still read. It does not cover the per-vault open options and CryFS integrity state kept under the
  application support folder.
- **What the app does not control.** Exported, opened-externally, mounted or copied data is in the hands of the
  receiving app and the operating system (recent-file lists, crash and memory dumps, installation traces). The About
  screen says so; the previous wording was shared with Android and claimed more than the desktop apps can promise.
- **FFmpeg versions.** Two separate copies exist on desktop. (1) The engine's own minimal static FFmpeg for native video
  thumbnails (`ffmpeg_deps.cmake`) is pinned to the `n9.1` tag (commit `74e4393595cf`). (2) The player's libmpv carries its
  own FFmpeg: on Windows it is the prebuilt libmpv that `packages/media_kit_libs_windows_video` downloads while building
  (a vendored copy of media_kit_libs_windows_video 1.0.11 whose only change is the pin: upstream 1.0.11 fetches the
  2023-09-24 build, mpv 0.36 with FFmpeg `n6.0`; the pin is now the media-kit build of 2026-11-23, mpv v0.42.0 with FFmpeg
  `n9.1`, checked against its SHA-256). On Linux the player uses the distribution's libmpv, so its FFmpeg is whatever the
  distribution ships; nothing in this repository can update that. In mpv 0.42 `--hwdec=auto-safe` is an alias of `auto`
  (the permissive mode is `auto-unsafe`), so the app's "hardware" decoder mode, which sends `auto`, behaves like "auto"
  there.

## Folder vaults (gocryptfs / Cryptomator / CryFS) -- Linux and Windows

The bulk AEAD (AES-GCM, XChaCha20-Poly1305) runs through BoringSSL's EVP, as on Android (it used to run on mbedTLS; the figures are from that comparison):
measured on an Intel Xeon with AES-NI / PCLMUL / AVX2, one thread, 4 and 32 KiB chunks, AES-256-GCM went from ~0.3 GB/s to
7-13 GB/s and XChaCha20-Poly1305 from ~0.4 GB/s to 1.5-2.1 GB/s. Both backends produce byte-identical ciphertext and
tags (checked for AES-128/256-GCM with 12- and 16-byte nonces and XChaCha20-Poly1305, sizes 0 to 32 KiB, including
rejection of a flipped bit and of a wrong AAD), so a vault opens with either.

Main (v1.50) moved the three formats into a platform-neutral C++ core (`foldervault/`, linked as
`foldervault_core`); the desktop engine reaches it through `ffi/ve_foldervault.cpp`, the desktop twin of
`jni/foldervault_bridge.cpp` (same open/create semantics; `fv::PosixStorage` over an ordinary directory).

An unlocked vault is parked in a **volume slot** (the same slot ids containers use; Dart allocates them).
The slot table is the engine's one `vm::VolumeManager` (`ffi/ve_volumes.h`); a vault is a `vm::FolderVaultVolume` in
it and a container a `vm::BlockVolume`, so the file-level calls in `ve_engine.cpp` need no per-family branch: list / read /
write / rename / delete / mkdir / set-mtime / streams / space info / lock work on either. Whole-file import / export
reach the vault through `vefv::importFile` / `exportFile` (host paths, with progress), and `ve_write_file_at` /
`ve_truncate` answer `VE_ERR_UNSUPPORTED` for a vault (its writer is sequential). `ve_copy_file` between any mix of container and vault slots streams through memory in 2 MiB
steps (and finishes the destination vault file). Format-specific calls: `ve_fv_probe / unlock / create /
change_password / migrate_cryptomator / info / list_symlinks / read_symlink / hidden_entry_count /
finish_write / batch` (`ve_engine.h`). `ve_fv_unlock` takes `backup_key_files` (Cryptomator `.bkup` copies of
the key files on read-write unlocks; the per-vault choice lives in `<app support>/vault_open_prefs.json`, default on) and
`ve_fv_probe_cryptomator` is the password-free format check behind the "upgrade this vault" tile.

**Symbolic links** (`ve_list_symlinks / ve_read_symlink / ve_create_symlink`) are generic: they work on any unlocked slot,
so Cryptomator vaults and native ext/NTFS containers answer through the same calls. Links stay out of `ve_list_directory`;
a link to a folder is listed as `LD|0|mtime|name`.

- **A chunk-written file only becomes valid after `finishWrite`**, and chunks must arrive in order from offset 0
  (the core's contract; the Dart layer already calls `finishWrite` on Android). Skipping it left the engine
  smoke test hanging until timeout. Cause (read from `foldervault/fv_engine.cpp`, not yet reproduced under a debugger):
  `ChunkedFileEngine::writeFileChunk` marks the path as "writing" and keeps the encrypted file open in `openWrites_`;
  only `finishWrite`, a failed chunk, `writeFrom` replacing a stale handle, or `close()` clears the mark.
  `readFileChunk` starts with `waitNotWriting(path)`, an untimed condition-variable wait, so the first read of a path
  whose write was never finished blocks forever. That is deliberate (a reader must never see a half-written file),
  but it means a Dart-side failure or cancel between chunks wedges every reader of that path, and with a fixed
  worker pool a few such reads would stall the whole engine. The FUSE layer is safe because it finishes the write
  on release. A fix belongs with Phase 2: give the slot owner an idle timeout that aborts abandoned writes, or an
  explicit abort entry point for cancelled copies.
- Dart: `pick*Vault` uses `file_selector.getDirectoryPath`; CryFS keeps its per-vault integrity state in
  `<app support>/cryfs-state` (it must survive restarts). A wrong password surfaces as `AUTH_FAIL` /
  `INCORRECT_PASSWORD`, anything else as `INVALID_VAULT`.
- The CryFS derived key (Android's "remember" fast path) is not surfaced: there is no keystore on desktop.
- CryFS incremental writes (`writeFileChunk` ... `finishWrite`) are assembled in a `Scratch` (`fv_scratch.h`): memory up to
  8 MiB, then a host file that only holds AES-256-GCM records under a random in-memory key (so no plaintext ever lands on
  the disk, and a stale file is unreadable). On Windows that file is created with an owner-only DACL, share mode 0 and
  `NOT_CONTENT_INDEXED`, and is deleted on close; on POSIX it is `mkstemp` + `unlink`.
- The NFC filename normaliser hook (`fv::setNfcNormalizer`) is installed by `ffi/ve_nfc.cpp` (utf8proc, fetched in
  `CMakeLists.txt`, desktop only), so Cryptomator names written in decomposed form open by their composed form as
  on Android; `ve_smoke_test fv` checks it. A name that is not valid UTF-8 is left as it is (see `foldervault/README.md`).
- **Windows:** `foldervault/fv_storage_win.cpp` is the Win32 twin of the POSIX-only `fv_storage.cpp` (same
  `fv::PosixStorage` interface; UTF-16 paths in the `\\?\` form, so no MAX_PATH limit and no DOS device names;
  path segments with `\`, `:` or wildcards are refused; only real symlinks / junctions count as links, not OneDrive
  placeholders). The few raw host-file calls in the CryFS code and in import/export go through `foldervault/fv_os.h`
  (UTF-8 -> UTF-16, binary mode; plain POSIX calls elsewhere). CMake builds the core on Windows (the `VE_NO_FOLDERVAULT` stubs are gone: the engine cannot be built
  without it). Before this, every `ve_fv_*` call was a stub (`ve_fv_supported()==0`, probe "not a vault"),
  which showed up as "no config file found" / "folder not empty". `foldervault_storage_test` (CMake target; also
  runs on Linux) covers the empty-folder -> create -> detect -> unlock -> work -> unlock-again cycle for all three
  formats plus Unicode and over-long paths: 310 checks on Linux, 321 on Windows **under Wine** (not real Windows --
  no NTFS sharing rules, antivirus or OneDrive -- and not through the Flutter UI).
- Tested: `ve_smoke_test fv` (also part of the default run) creates, unlocks, writes, lists, renames, copies
  (inside the vault and to/from a real VeraCrypt container), streams, exports/imports, mounts read-only, locks
  and re-unlocks, and changes the password, for all three formats.

## Video playback (Linux and Windows)

Status: written against the media_kit / libmpv sources and the engine's read path, the loopback server is
tested (`test/core/engine/desktop/desktop_media_server_test.dart`), but the Flutter side has **not been compiled
or run** (no Flutter SDK or desktop where it was written): run `flutter pub get && flutter analyze`, then play a
few files.

```
media viewer -> NativeVideoController -> VideoPlaybackBackend
                                           |- NativeMedia3Controller   (Android, unchanged)
                                           '- DesktopVideoBackend      (Linux / Windows: libmpv via media_kit)
                                                  |  http://127.0.0.1:<port>/<token>/video.<ext>
                                                  v
                                            DesktopMediaServer  --pool 'read'--> engine (decrypts)
```

- **Nothing decrypted touches storage.** The player reads a loopback HTTP URL, served by `DesktopMediaServer`
  (`desktop_media_server.dart`) straight from the unlocked vault with `Range` support. The socket exists only
  while a video is open, is bound to 127.0.0.1, and each session has its own random 128-bit token in the path;
  `Host` must be 127.0.0.1/localhost with the right port. A session ends when the player closes it, when its
  vault is locked (the host calls `closeVolume` before `ve_lock`) and at exit.
- **mpv hardening** (`DesktopVideoBackend._lockDownPlayer`): media_kit turns on mpv's `cache-on-disk`, which
  would spool the decrypted stream into a temp file -- it is switched off and playback is refused if mpv does not
  confirm that. Only the `http` / `tcp` protocols are allowed (`file` for plain local-storage items), so a
  container referencing other files or URLs cannot make mpv read them; sidecar subtitle / audio auto-loading is off.
- **What maps over:** play / pause / seek / speed / loop / volume, A-B loop (mpv `ab-loop-a/b`), audio and
  subtitle track selection (embedded text subtitles reach the viewer's own caption layer through
  `captionText`), volume boost and the 10-band equalizer (an mpv `lavfi` filter chain, `audioFilterChain`),
  decoder mode (`hwdec`: auto -> `auto-safe`, hardware -> `auto`, software / ffmpeg -> `no`), resume position
  (`Media.start`), diagnostics (hwdec, codecs, dropped frames).
- **Scrub preview** (the mini box or fullscreen frame the seekbar shows while the thumb is dragged, chosen in Media
  player controls > Playback & display): made by the engine, not by libmpv, see "Scrub preview" below.
- **Not on desktop:** picture-in-picture, background playback / media notification, graphical (PGS / VobSub)
  subtitles in the viewer's caption layer.
- **Dependencies** (see NOTICE.md): `media_kit`, `media_kit_video`, `media_kit_libs_linux`,
  `media_kit_libs_windows_video`. Linux: `sudo apt install libmpv-dev` to build, `libmpv2` at run time. Windows:
  the libs package downloads libmpv while building (needs Developer Mode for symlinks, and 7-Zip/tar available).
  Without libmpv the app still runs; opening a video shows an "install libmpv" error. `pubspec.lock` was not
  regenerated.

### Image thumbnails

`getImageThumbnail` / `getImageThumbnailWithSize` (and the large-image preview, which asks for 2048 px) are made by
the engine itself, in C++, the way Android's BitmapFactory path does it (ABI 15: `ve_image_thumbnail`,
`ve_image_thumbnail_file`, `ve_image_thumbnail_mem`; the decoding is `imaging/thumb.cpp`, platform-neutral, with a
host test):

```
host -> DesktopImages (desktop_images.dart)
          |- DesktopNativeThumbnails (desktop_native_thumbnails.dart): a pool of its own, min(cores-1, 8) workers
          |     '- one blocking native call: read through a 256 KiB read-ahead, decode, shrink, encode
          '- Flutter's codecs, only for what the engine does not handle (GIF, BMP, ICO, animated WebP, CMYK JPEG)
             or when the native pool cannot run: whole file read into Dart, dart:ui, PNG out
```

- **JPEG** is decoded at 1/2, 1/4 or 1/8 size straight from the DCT (libjpeg-turbo's scaled IDCT), as much as keeps
  the result at least the thumbnail's size, then box-filtered to the exact size. The entropy decode still reads
  every byte of the file, so a photo costs a few tens of milliseconds at 24 MP, not a few. **PNG** is decoded row by
  row into a streaming box filter (memory is proportional to the thumbnail; only an interlaced PNG needs the whole
  picture). **WebP** is scaled inside libwebp while decoding. EXIF orientation is applied and the reported source
  size is the upright one, as on Android.
- The answer is a JPEG of the requested quality, or a PNG when some pixel is really not opaque (the Flutter route
  always answered PNG; a transparent picture still shows its transparency).
- Thumbnails run in their own worker pool, so a screen full of tiles never queues a directory listing or an unlock
  behind it, and no file is copied across an isolate boundary: only the few-KB result is.
- Size guards mirror Android's contract: a source above 256 MiB, or one whose decode would need more than 1 GiB
  (a progressive JPEG or interlaced PNG; a baseline JPEG and a plain PNG stream and have no such limit) answers
  `IMAGE_TOO_LARGE`; running out of memory answers `OUT_OF_MEMORY`. All decoders in flight share a 1.5 GiB budget,
  so several big ones take turns instead of exhausting the machine.
- Local-storage items and the temp files of archive previews (`isLocalStorage`) are read from the host path. The
  Flutter route ignored that flag and failed on them.
- The desktop capability tier (which sizes the Dart-side thumbnail concurrency and caches) is now "LOW" only up to 2
  logical processors, "HIGH" from 6 (it was 4 and 8): a computer is not a phone.
- Codecs (desktop engine only, pinned, in `imaging_deps.cmake`): libjpeg-turbo (built through ExternalProject,
  because its CMakeLists refuses `add_subdirectory`), libpng (compiled from source against the engine's zlib),
  libwebp (decoder linked into the engine; the encoder only into the host test). They are listed in NOTICE.md.
  Android builds none of this.
- Not done natively: GIF / BMP / ICO / TIFF (Flutter fallback), animated WebP (Flutter shows the first frame), ICC
  colour profiles, JPEG XL (neither route can decode it). AVIF and HEIC have their own routes, below.
- `probeImageDimensions` (the gallery and masonry layouts ask for the upright size of a folder's pictures before any
  thumbnail exists) reads the first 32 KiB of each file and parses the header in Dart (`image_header_probe.dart`, pure
  Dart; `desktop_image_probe.dart` does the reading): JPEG with its EXIF orientation, PNG, GIF, BMP, WebP and
  HEIC / HEIF / AVIF (`ispe` of the primary item, with its `irot` rotation). A JPEG whose header lies further in (a big
  colour profile) is read in growing steps up to 1 MiB, the limit Android's probe uses. Anything else, an unreadable
  file or a damaged one answers 0, 0. The EXIF orientation of a WebP or HEIC is not read (only the HEIC rotation
  property is), and nothing is decoded, so this works for the formats thumbnails cannot show.
- AVIF pictures (`getAvifInfo`, `decodeAvifFrame`, `decodeAvif`) are decoded by the engine itself (ABI 18: `ve_avif_open` /
  `ve_avif_frame` / `ve_avif_close`; `imaging/avif_decode.cpp` over libavif), in the media pool, with the return shapes
  Android's bridge gives (`width`, `height`, `totalDurationMs`, `frames[{rgbaBytes, durationMs}]`). An opaque handle keeps
  the parsed file and the decoder position, so an animation is walked once instead of being re-decoded from its start
  for every frame. Limits Android's `avif_bridge.cpp` does not have: a frame is at most 1 GiB (2^28 pixels), a file at most
  3600 frames, all the frames of an animation together at most 1 GiB, and at most 16 handles are open at once; a file
  over a limit is refused from its container before a pixel is decoded. Rotation, mirror and crop properties are not
  applied (as on Android), and a still picture has libavif's nominal duration of 1000 ms (also as on Android).
  The desktop engine now builds libgav1 + libavif like Android does (the same pins; `NOTICE.md` already covers them).
  `-DVE_WITH_AVIF=OFF` builds without AVIF (every `ve_avif_*` call answers unsupported, the channel answers null), and
  `-DVE_AVIF_USE_SYSTEM=ON` uses the machine's libavif (Debian / Ubuntu: `libavif-dev`) instead, for a build machine that
  cannot reach `chromium.googlesource.com`, where libgav1 comes from: pass either through `VE_CMAKE_ARGS` to
  `scripts/build_desktop_engine.sh`. `imaging/test/avif_test.cpp` and the `avif` section of `ve_smoke_test` compare
  lossless files (made by `make_avif_fixtures.sh`) pixel for pixel. Not done: AVIF thumbnails in the file manager (the
  thumbnailer does not know the format).
- HEIC / HEIF pictures (every iPhone photo, most Android "HEIC" photos) go through the same calls (ABI 19: `ve_avif_open`
  looks at the `ftyp` brands and opens a HEIC with `imaging/heic_decode.cpp` instead of libavif; `ve_heic_available` says
  whether the engine can). There is no new library: the engine already builds FFmpeg for video thumbnails, and a HEIC is
  HEVC pictures in an ISO base media file, so the engine reads the container itself (the `meta` box: items, locations,
  properties, references) and gives each picture to FFmpeg's HEVC decoder, then colour-converts with libswscale. It reads
  a plain `hvc1` picture or a `grid` of tiles (an iPhone photo is a grid of 512 x 512 tiles, cropped to the picture size
  by the grid), `colr` (the colour matrix and range), `irot`, `imir` and `clap` (**applied**: a portrait iPhone photo is
  stored landscape with `irot`, so the size the engine answers is the one the picture is shown at), an alpha plane
  (straight or premultiplied), 8 to 12 bits and 4:0:0 to 4:4:4. Not done: image overlays (`iovl`), HEIF image sequences,
  depth / gain-map auxiliary images, ICC colour management, HDR tone mapping (a picture using them answers failed, like any
  file that cannot be decoded). Chroma is upsampled the way libheif does it (each chroma sample repeated over its 2 x 2
  pixels), so the picture is the one other readers show: `imaging/test/heic_test.cpp` compares 25 fixtures made by libheif's
  encoder with what libheif's decoder makes of them (`make_heic_fixtures.py`; the HEIF muxer in `heif_mux.py` only
  rearranges libheif's own bitstreams, and every file it builds is checked against libheif first) and they agree to within
  1 level (3 at 10 / 12 bits, 5 for premultiplied alpha). The same test refuses a container that claims a huge picture
  before decoding a pixel, and runs 2000 damaged files under ASan / UBSan. On the Dart side a HEIC takes the AVIF route:
  thumbnails (`DesktopImages`), the viewer (`NativeAvifWidget`) and the image editor, on the desktop only, because
  Android's platform decoders already read HEIC. A HEIC over 8 MiB gets the viewer's downscaled preview like any large
  picture. `-DVE_WITH_FFMPEG=OFF` builds without it (`ve_avif_open` answers unsupported for a HEIC).

### QR codes in pictures

Android adds a 2FA code (or a Google Authenticator transfer code, or a password export) by scanning it live with the
camera. The desktop has no camera path, so the same three places take a **picture** of the code instead: a file, or a
screenshot on the clipboard (Ctrl+V in the dialog). `scanQrCode` (`features/camera/qr/qr_code_source.dart`)
is the one entry point; Android still pushes `QrScannerScreen`, the desktop shows `QrImageImportDialog`.
`PlatformFeatures.qrScan` replaces the three `!isDesktop` hides, and the Google Authenticator multi-code loop works
unchanged (the person picks the next picture each time).

- ABI 21: `ve_qr_available` / `ve_qr_decode_file` / `ve_qr_decode_mem` (`ffi/ve_image.cpp`), channel methods
  `decodeQrImage` / `isQrImageImportAvailable` (`DesktopQr`, `VaultQrApi`), worker ops `qrAvailable` (quick) and
  `qrDecodeFile` / `qrDecodeMem` (the long group: a 4K screenshot can take 100 ms). `VE_ERR_NO_CODE` (17) is "a picture, but
  no QR code in it".
- No decoding on the UI isolate, no re-encode, nothing written to disk. `imaging/qr_image.cpp` runs the thumbnailer's own
  decoders (`veimg::decodeRaw`: a JPEG is shrunk inside its DCT, a PNG box-filtered row by row, a WebP scaled in libwebp),
  flattens to luminance (a transparent pixel is laid over white, so a black-on-transparent code is not a black picture) and
  hands it to ZXing. **Two looks at most**: the picture shrunk to 2048 px on its longest side, and only when that finds
  nothing and the picture is bigger, a second look at up to 4096 px (a small code inside a big screenshot). Typical
  pictures read in 1-2 ms, a 4K PNG screenshot in about 65 ms (nearly all of it the PNG decode) and a 4K screenshot whose
  code needs the second look in about 125 ms (measured on the host with `qr_test`).
- One set of ZXing options for both front-ends: `imaging/qr_decode.cpp` (`veqr::decodeGray`, `Effort::kLive` for camera
  frames, exactly the options Android always used; `Effort::kStill` for a picture adds the finer search, inverted codes
  (dark-mode pages) and downscaled retries). Android's `jni/qr_bridge.cpp` now only moves the Y plane across JNI.
- `-DVE_WITH_QR=OFF` builds the desktop engine without ZXing (`ve_qr_available` answers 0, every decode answers
  unsupported). The Android build always has it.
- Tests: `imaging/test/qr_test.cpp` (16 fixtures from `make_qr_fixtures.py`: PNG / JPEG / WebP, a long export-style
  payload, inverted, turned, transparent, a blurred and noisy photo of a screen, 4K screenshots with a big and a tiny code, no
  code, GIF, truncated, not an image; the live effort and bad arguments; the size guard; an empty source; 8 threads at
  once; run under ASan / UBSan / TSan), `test/core/api/vault_qr_api_test.dart`, `test/core/engine/desktop/desktop_qr_test.dart`.
- Not done: scanning a region of the screen, a webcam, dropping a picture onto the dialog, AVIF / HEIC / BMP / GIF
  pictures (answer "that kind of picture can't be read"; a BMP on the clipboard is already turned into a PNG by the
  clipboard plugin).

### Category and gallery scans of Local Storage (the native tree scan)

On Android a category view (Images, Videos, Audio, Documents, Gallery) of phone storage asks MediaStore for every match
in one query (`queryCategoryIndex`, `CategoryMediaIndexApi`, `DeviceCategoryIndex.lookup`). The desktop has no OS index,
so it used to fall back to a Dart walk: `Directory.list` per folder on the UI isolate, an awaited `stat` per matching
file, a `F|size|mtime|name` string built and parsed per entry. The same call is now answered by the engine:

- ABI 22: `ve_tree_scan` (`ffi/ve_treescan.cpp`) over `treescan/tree_scan.cpp`, channel method `queryCategoryIndex`
  (`DesktopCategoryIndex`), worker op `treeScan`. The provider gives the desktop a `CategoryMediaIndexApi` marked
  `authoritative`, so the rest of the category view (seed from the last result, fresh answer, remember) is unchanged.
- **Where the time goes**: a few threads (default `min(cores, 6)`, the same bound as `categoryScanMaxConcurrency`) list
  folders at once from a depth-first stack, so memory is the open path, not the tree. The directory read carries what is
  needed: Windows (`FindFirstFileExW`, `FIND_FIRST_EX_LARGE_FETCH`) returns size and last-write time with every entry, so a
  match costs nothing extra; POSIX (`readdir`) uses `d_type` and spends one `fstatat` on a *match* only, never on a file
  the extension list rejects. Nothing runs on the UI isolate and no string is built or parsed per entry beyond the answer
  (the wire lines are cut in the worker isolate). Measured on the host (`VE_TREESCAN_BENCH=1`, one core, warm cache): 128 000
  matching files among 160 000 in 4 051 folders in about 160 ms; the Dart walk it replaces could not be measured here.
- **Same rules as the walk**, passed from the one Dart source of truth (`category_walk_policy.dart`): pruned folder names
  (`kCategoryPrunedFolderNames`), skipped paths (`kCategorySkippedFolderPaths`), the hidden-name rule
  (`isHiddenSingleName`, including the system folders and `found.NNN`), `.nomedia` (not for Documents, never for the root),
  symlinks neither followed nor listed (Windows: only real links; OneDrive placeholders are files), names that are not valid
  UTF-8 or hold a control character skipped. Dart still filters the rows afterwards (`filterCategoryIndexRows`), so a
  difference could only ever leave a file *out*, never show a wrong one.
- **Authoritative**: MediaStore answering "nothing" usually means "I do not know those files", so `lookup` answers null and
  a walk runs; the scan reads the folders itself, so an empty answer is final (an empty hit, no second walk), and a
  pull-to-refresh asks it again instead of walking (it cannot be stale). A root that cannot be listed answers null: the walk
  takes over and reports it as it always did. "Show hidden files" and "show `.nomedia` folders" still use the walk
  (`lookup` bails on them, as before); the engine already takes `skipHidden` / `respectNoMedia` as flags, so serving those
  natively is a Dart-only follow-up.
- **Cancellation**: the host registers an op id (`ve_op_register`) per scan and cancels it with `ve_op_cancel`; a newer
  question for the same root supersedes the one still running. Leaving the view does not cancel yet (the lookup closure has
  no token), so an abandoned scan runs to its end.
- Limits: 50 001 results (the caller's `maxResults + 1`), 500 000 folders, depth 64; a scan that stops at one says so
  (`truncated`).
- Tests: `treescan/test/tree_scan_test.cpp` (the rules one by one, the limits, cancel, links, odd names, bad roots, 25
  random trees compared with a plain `std::filesystem` walk, repeated scans on one thread; clean under ASan / UBSan / TSan),
  `test/core/engine/desktop/desktop_category_index_test.dart`, and the authoritative cases in
  `test/features/browser/device_category_index_test.dart` / `category_media_index_test.dart`. The Windows reader is
  compiles and links with MinGW but has not been executed (no Windows machine or working Wine was available).

### Audio and video editing (trim, cut, join, waveform, compress)

The desktop answers the editors' channel methods (`videoEditProbe` / `videoEditExport`, `audioEditProbe` /
`audioEditWaveform` / `audioEditExport`, the two cancels) from the engine, so the Flutter editors are the same code on both
platforms and `PlatformFeatures.mediaTrimming` is true on desktop.

- ABI 23: `ve_media_probe_video` / `_audio`, `ve_media_waveform`, `ve_media_cut` (`ffi/ve_mediaedit.cpp`) over
  `mediaedit/` (platform-neutral C++ over FFmpeg), `DesktopMediaEdit` in the host, worker ops `media*`. Progress is a new
  event (`VE_EVENT_MEDIA_PROGRESS`, with a phase: cutting / decoding, or saving into the vault); cancel is the engine op
  registry.
- **Stream copy, like Android**: nothing is decoded for a cut. A video segment starts on the keyframe at or before the
  requested start and ends on the first keyframe at or after the end; containers without a keyframe index (MPEG-TS) are
  scanned from before the request. Every audio track is kept. Output is WebM when every track allows it, else MP4, else
  Matroska (Android stops at MP4). Audio is copied into its own file kind (MP3, M4A, FLAC, WAV, AIFF, Ogg, AC-3, E-AC-3,
  WMA, AMR); PCM is cut to the sample, everything else to the nearest frame. A copied FLAC cut has its frames renumbered and
  STREAMINFO patched, so it starts at zero and seeks correctly. Decode times missing from Matroska (only presentation
  times) are back-filled.
- **No plaintext on disk for a vault source**: the source is read in place and decrypted on demand. A Local Storage output
  is written directly; a vault output is muxed into memory and written into the vault in order (folder vaults take chunks
  from offset 0 only, while MP4 / WAV need to seek back). Only an output over 64 MiB spills, into the hardened staging
  area, as an anonymous file that is zero-filled before it is closed. An export is all or nothing: a failure or cancel
  removes what was written.
- **Speed** (host, one core): probing a 1 h MP4 (1800 keyframes, from its index) about 0.3 s; cutting 30 minutes out of it
  0.2 s; the waveform of 1 h of MP3 / AAC 2.5 / 3.3 s. No parallel decode was needed.
- **Size**: the FFmpeg build gained audio demuxers and decoders, 13 muxers, the AAC encoder, three bitstream filters and
  libswresample: about 1.5 MB of code per platform (a stripped whole-archive link on Linux x86-64: 8.5 MB before, 10.1 MB after).
- Differences from Android: the desktop keeps a source's own audio container (Vorbis stays Ogg, not WebM audio; AIFF stays
  AIFF), and can resample for AAC, so a high-rate source is compressible. Subtitle tracks are not carried into a video cut
  (the editor warns, as on Android). There is no free-space check before an export; a full disk fails it and nothing is
  left behind. FLAC cuts land on its large blocks (about 0.1 s at 44.1 kHz).
- Tests: `mediaedit/test/media_edit_test.cpp` (every output opened again and decoded: frame counts, keyframe starts,
  A/V alignment, decode times only forward, waveform shape, the spool against a plain file; fixtures made by
  `make_media_fixtures.sh`; clean under ASan / UBSan and TSan), `test/core/engine/desktop/desktop_media_edit_test.dart`.
  Not yet run: the Windows build (the sink has a Windows branch), and the editors' UI on a real desktop.

### Video thumbnails

`getVideoThumbnail` / `getVideoThumbnailWithSize` are made by the engine itself where it can (ABI 16:
`ve_video_thumbnail`, `ve_video_thumbnail_file`; `imaging/video_thumb.cpp` on a minimal static FFmpeg, built by
`ffmpeg_deps.cmake`), and by libmpv only for what the engine cannot open. Android uses MediaMetadataRetriever, which
is also a native decode with no player.

```
host -> DesktopVideoThumbnails (desktop_video_thumbnails.dart: which frame(s), slots, cancel on lock)
          |- native: DesktopNativeThumbnails.videoVaultFile / videoHostFile   (the thumbnail pool; one blocking call)
          |     '- ve_video_thumbnail: open the container through the vault stream, decode ONE keyframe, scale, rotate,
          |        blank check, JPEG out -- the whole frame-selection strategy runs in that one call
          |- grabFrameWithMpv   (mpv_frame_grabber.dart: fresh paused Player + VideoController, first picture,
          |                      Player.screenshot as JPEG, player disposed)      <- only when native says "unsupported"
          '- nativeFrameDecoder (video_frame_decoder.dart: that mpv frame goes to the thumbnail pool for scaling,
                                  the 8x8 blank check and a small JPEG; Flutter's decodeVideoFrame is its fallback)
```

- **Why**: the libmpv route started a whole player (software renderer, texture, a media-server session, 20 s timeout)
  for every frame it wanted -- the start of the video, and again for every blank-frame retry -- driven from the UI
  isolate, two at a time. The native route costs the container header plus one keyframe, with no UI-isolate work and
  no media server, and several run at once on worker threads. Measured on one slow core of a cloud Xeon (not
  representative of a desktop): about 20-35 ms per thumbnail for 1080p H.264 and about 110-160 ms for 4K HEVC; the
  libmpv route was not measured.
- **What the engine decodes** (`ffmpeg_deps.cmake`, software only): MP4/MOV, Matroska/WebM, AVI, MPEG-PS/TS, FLV,
  ASF, Ogg, IVF with H.264, HEVC, VP8, VP9, MPEG-4 part 2, MPEG-1/2, H.263, WMV/VC-1, MJPEG, Theora, ProRes. **AV1 is
  not in the list** (FFmpeg's own AV1 decoder is hardware-only; software needs dav1d): the engine answers
  "unsupported" and the libmpv route makes that thumbnail, as it does for any other container or codec outside the
  list. An engine configured with `-DVE_WITH_FFMPEG=OFF` has no FFmpeg and answers "unsupported" for every video.
- Rotation recorded in the container (phones), the pixel aspect ratio and the colour matrix / range (BT.601, BT.709,
  BT.2020) are applied, so a portrait phone video is upright and HD video has the right colours; the reported source
  size is the picture as shown. HDR is not tone-mapped (it looks flatter than in a player). It decodes the nearest
  keyframe at or before the chosen point (never a delta frame), skips the loop filter and decodes on one thread.
- Frame choice follows Android: `firstFrame` = the start; `frameAtPercentage` = `framePosition` of the duration
  (clamped to 5%..90%); `hybrid` (default) = the start, and if that frame is blank (`isLikelyBlank`, a port of the
  Kotlin heuristic) the first non-blank frame at `framePosition`, 25% or 45%. An explicit `timeUs` (the video editor)
  is used as is and never retried; one past the end gives the last keyframe.
- At most 2 native video thumbnails at a time (so a burst, such as the editor's film strip, cannot fill the thumbnail
  pool and hold image tiles back), and 2 libmpv players for the fallback. A locked vault drops its queued requests
  and the result of a running one. A source that cannot be read, or a video with no decodable picture, answers
  `null` (placeholder icon), as for an Android `FRAME_FAILED`; the whole call has a 20 s deadline.
- The libmpv route: the loopback media server session of the file (so nothing decrypted touches storage), or a
  `file:` URL for local-storage items and the temp copies archive previews use; the player gets the same lock-down as
  playback (`cache-on-disk` off and verified, sidecar loading off, protocol whitelist) plus software decode and
  rendering, no audio output and a 16 MiB read-ahead cap.
- Tests: `imaging/test/video_thumb_test.cpp` on the tiny videos of `imaging/test/fixtures` (regenerated by
  `make_fixtures.sh`): every container and codec, the three rotations, pixel aspect, colours, frame selection with a
  black start, AV1 / audio-only / garbage / truncated / unreadable sources, many threads. The Dart side:
  `desktop_native_thumbnails_test.dart` (native first, libmpv only on "unsupported", the concurrency cap, cancel on
  lock), `video_thumbnail_logic_test.dart` and `desktop_video_thumbnails_test.dart`. The mpv and `dart:ui` adapters
  have **not been run inside Flutter**: they follow `desktop_video_backend.dart` and `desktop_images.dart` closely, but
  `Player.screenshot` and the first-frame signal of an off-screen `VideoController` are the first things to check on
  a real Linux / Windows build -- and they matter much less now that they are only the fallback.

### Scrub preview

While the seekbar thumb is dragged the viewer shows the frame under it, either as a small box above the thumb or as a
frame filling the video area (`ScrubPreviewStyle`, Media player controls > Playback & display). The widgets, the
debounce and the frame cache (`VideoScrubPreviewController`) are shared with Android; what differs is where a frame
comes from. Android decodes it with a MediaCodec session of its own, opened per drag. Desktop asks the engine's
thumbnailer for it:

```
seekbar -> VideoScrubPreviewController (one request in flight, cache) -> DesktopVideoBackend.getScrubPreviewFrame
        -> DesktopScrubPreview (desktop_scrub_preview.dart: session rules, drops stale pictures)
        -> DesktopEngineHost.scrubPreviewFrame -> DesktopNativeThumbnails.videoVaultFile / videoHostFile
        -> ve_video_thumbnail with an explicit time (the thumbnail pool; one blocking call)
```

- **Why not libmpv**: `Player.screenshot` encodes its JPEG in pure Dart, one pixel at a time -- fine for the single frame
  of a thumbnail, far too slow to run on every tick of a drag. The engine route is the container header plus one
  keyframe (the figures under "Video thumbnails"), on a worker isolate, with rotation, pixel aspect and colours already
  right. It never touches the player that is playing the video, so a drag cannot disturb playback, and nothing
  decrypted touches storage.
- **Session**: `startScrubPreview` makes one tiny picture at the start of the video, only to learn whether the video can
  be previewed at all; its answer is Android's `available`. `getScrubPreviewFrame` makes the picture at a position, at the
  size and quality the viewer asks for (200 px / 55 for the mini box, 1280 px / 70 for fullscreen). `endScrubPreview` (or
  disposing the backend) closes it, and a picture still being made for a closed session, or overtaken by a newer
  request, is dropped.
- **Accuracy**: a frame is the nearest keyframe **at or before** the position, so a video with sparse keyframes
  previews in steps. Android's scrub decoder decodes forward from the keyframe and is finer. After the drag the player
  seeks to the exact position as before.
- **No preview for**: what the engine cannot decode (AV1, containers and codecs outside the list under "Video
  thumbnails", an engine built with `-DVE_WITH_FFMPEG=OFF`) and audio-only files. `startScrubPreview` answers false, and
  the viewer shows nothing for that drag -- as Android does for a codec it has no decoder for. There is **no libmpv
  fallback**, on purpose: a player per tick of a drag would be too slow to be of use.
- Tests: `desktop_scrub_preview_test.dart` (session rules and the races of a drag: ended or restarted while a picture
  is being made, overtaken by a newer request) and `desktop_video_backend_scrub_test.dart` (the backend's wiring). The
  engine call itself is the thumbnailer's, covered by `video_thumb_test.cpp`; the whole path has **not been run inside
  Flutter** on a real Linux / Windows build.

### Diagnosing thumbnails

Set `VE_THUMB_TRACE` before starting the app and every thumbnail says how it was made: `VE_THUMB_TRACE=1` prints the
lines (Dart's to stdout, the engine's to stderr), and any other value is a file the lines are appended to (Windows:
`set VE_THUMB_TRACE=C:\temp\thumbs.log`, then start the app from that same prompt). No file name or path is ever
written. Examples:

```
[ve-thumb] video ok 34ms 1920x1080->180x101 2328B | mov,mp4,m4a,3gp,3g2,mj2/h264 1920x1080 open=0ms probe=10ms blank_retries=0 | 34ms
[ve-thumb] video rc=9 0ms | mov,mp4,m4a,3gp,3g2,mj2: no decoder built in for video codec av1 | 0ms
[ve-thumb] video rc=9 | this engine was built without FFmpeg
[dart-thumb] video native: NativeImageUnsupported 3ms
[dart-thumb] video libmpv: ok 6120ms
[ve-thumb] image ok 41ms 6000x4000->180x120 jpeg 5812B
```

`ve-thumb` lines are the engine (rc 0 = ok, 9 = unsupported, 1 = failed, 15 = too large, 16 = out of memory);
`dart-thumb` lines are the Dart side: whether the native route answered or the request went on to libmpv, and how long
each took. If the native route cannot run at all (the pool or the library), a one-time message is printed to stderr
whatever `VE_THUMB_TRACE` says. A video that takes seconds and has a `libmpv` line was NOT made by the engine: the
`video native:` line before it says why (unsupported codec or container, an engine built without FFmpeg, or a decode
failure).

### PDF viewer (Linux and Windows)

Android renders PDFs with the platform's PDFium. Desktop brings its own, in a process of its own, and none of it is
built into or shipped with the Android app.

| File | Role |
|---|---|
| `android/app/src/main/cpp/pdf/ve_pdf_renderer.cpp` | the renderer process: PDFium (loaded from its own folder), the sandbox, the pipe protocol |
| `android/app/src/main/cpp/pdf/pdf_renderer.cmake` | builds it with the engine; fetches the pinned prebuilt PDFium (no V8, no XFA) |
| `lib/core/engine/desktop/desktop_pdf.dart` | one renderer per open document; answers `openPdf` / `getPdfPageSize` / `renderPdfPage` / `closePdf` |
| `lib/core/widgets/pdf_desktop_viewer.dart` | the viewer: scrolling, zoom, go to page, keyboard |

- **The app never parses a PDF.** It holds vault keys, so parsing happens in `ve_pdf_renderer`, which opens no document
  file: it asks the app for byte ranges, so a PDF in a vault is decrypted only in the parts PDFium reads and nothing is
  staged on disk. A crash or a hang (20 s silent, 90 s for one request) ends that document only. Locking a vault kills
  its renderers before the keys go.
- **Sandbox, Linux.** Landlock (kernel 5.13+) leaves only the system font folders readable; seccomp refuses the
  network, new programs, writing or changing files and looking into other processes. Without Landlock, files stay
  readable to a compromised renderer.
- **Sandbox, Windows.** Low integrity (no writing to the user's files, no reading the app's memory), a one-process job
  without clipboard access, no child processes and no dynamic code. The network is **not** blocked.
- **Keys.** Page Up / Page Down / Space, arrows, Home / End, Ctrl + wheel or Ctrl + `+` / `-` to zoom, Ctrl + `0` for
  100%, Esc to leave.
- **Build.** The `vaultexplorer` target depends on `ve_pdf_renderer`, so every engine build has it. `-DVE_PDFIUM_DIR=<dir>`
  uses a PDFium of your own (for an offline build); `-DVE_WITH_PDF=OFF` leaves it out.
- **Not there yet:** printing, text search and selection, password-protected documents.

## Not yet

- Engine-channel coverage: `ChannelMethods` has 310 methods. The desktop host answers 187 of them (including the
  crypto primitives), gives 40 more an Android-only default (`_androidOnlyDefaults`), lists 82 as Android-only
  (`desktopAndroidOnlyMethods`: automation, panic, quick capture, incoming share sheet, formatting a USB drive, SAF, APK install, Jetpack PDF, ...)
  and 1 as pending (`desktopPendingMethods`: split containers). The coverage test fails when a method is in none of these places or is in two of them, so the split above
  stays true; run it to see the current numbers. These counts cover the one engine channel only. Camera, Media3,
  picture-in-picture, brightness, panorama, disguise mode and the platform views use their own channels, which the
  desktop binding passes to Flutter (they throw `MissingPluginException` on desktop unless the Dart caller is guarded).
- Comic reader (`.cbz`): `bookOpen`, `bookReadEntry`, `bookClose` and `bookCover` are answered by `desktop_books.dart` over a
  Dart port of Android's ZIP reader (`book_zip.dart`, from `reader/BookZip.kt`): the central directory (Zip64 too) is
  parsed once, and every page is then read with a few ranged reads straight from the decrypted file and inflated in
  memory (stored and deflate only; at most 48 MiB per entry, 64 MiB of directory), so nothing is staged on disk, also
  for folder vaults. Up to six books are open at a time (the eldest is closed). The cover is the first page in the
  reader's own order (`comicPageNames`, so no third copy of the sort), tried up to three times, and made by the
  native thumbnailer from memory (`DesktopImages.thumbnailFromBytes`). An encrypted or non-ZIP archive answers the
  status the app already knows (`encrypted`, `notZip`), which sends it to the archive browser. E-books (`kind: epub`)
  are not supported yet: they need an XML reader and a surface to render the HTML on, so `bookOpen` answers
  `unsupported` for them and `bookCover` has no cover (the dispatcher already sends an EPUB to "open with" on
  desktop).
  Answered since the earlier counts: `getAppVersion` (the version name from `desktop_host_info.dart`; a test keeps it
  equal to `pubspec.yaml`), `getContainerSizeInfo` (file size, plus free space from `df -Pk` on Linux or PowerShell
  on Windows, `null` when unknown), `resolveRawStoragePath`, `exportAppSettingsFile` / `importAppSettingsFile`
  (`file_selector` dialogs), `writeBackFile` (the same `ve_import_file` call the import path uses), and explicit
  "unsupported" answers for the sensitive-clipboard pair (the Dart caller falls back to Flutter's clipboard) and
  `setKeepScreenOn`.
- Windows: folder vaults on a real Windows machine (above), the new ext resize sources (`e2fsprogs/resize`, `filesystems/ext_resize_glue.c`) under
  MinGW, and re-running the engine smoke test after the rebase.
- Camera and video/audio editing -- need their
  desktop backends (they are platform code on Android). Video **playback**, **thumbnails** and the seekbar's
  **scrub preview** are done (below); picture-in-picture and background playback / media session are not.
- Import (`desktop_transfers.dart`, rules in `desktop_import_policy.dart`): names are checked with Android's two
  rule sets (encrypted vault for a folder vault, the conservative union for a disk-image container); a name that
  cannot be held is skipped and reported (`onImportItemSkipped`); siblings that differ only by case on a
  case-insensitive destination get unique names; every file is hashed before it is written and read back out of the
  vault afterwards, and "delete after import" is only offered after a complete run whose read-back matched. The
  rules are checked against the same known-answer table as Android (`test/fixtures/import_policy_golden.tsv`). Not
  yet: progress events while the read-back runs.
- Export to a folder (`desktop_transfers.dart`, names planned in `desktop_import_policy.dart`): the children of
  each exported vault folder are written under names planned for the whole folder: siblings that differ only by case
  get unique names (`Notes` / `notes` -> `notes (1)`, Android: `resolveCaseCollisions`, same golden table), and
  on Windows a name the host cannot create is repaired first (`hostSafeExportName`: characters `<>:"/\|?*` and
  control characters become `_`, a reserved device name such as `CON` gets a leading `_`, trailing spaces and dots
  become `_`), using the shared `FilesystemRules` of the name validator, not a copy. A destination folder is always
  treated as case-insensitive (it can be a USB stick on Linux), so on Linux a case-only collision is renamed too.
  Names over the host limit are not shortened. The single-file "save as" export is unchanged (the dialog owns the name).
  The same repair is applied by the Windows shell code (drag-out, clipboard paste) through the C++ twin `packages/ve_desktop_transfer/windows/ve_host_safe_name.h`; both are checked against `test/fixtures/host_safe_name_golden.tsv` (Dart: `desktop_import_policy_test.dart`; C++: `windows/test/ve_host_safe_name_test.cpp`, buildable with plain `g++`, see its header). Before this the C++ code had its own, different copy (it stripped trailing dots instead of replacing them, answered `item` for an empty name, let DEL through and did not know `COM0` / `LPT0`), so a name could come out differently when dragged out than when exported.
- Incoming share sheet target (receiving files shared from other apps); JPEG/WebP encoding for the image editor (PNG only for now). Outgoing share (`shareFile` / `shareLocalFile`) is implemented natively via `ve_desktop_transfer` (Windows `IDataTransferManagerInterop` Share Sheet; Linux native GTK3 share chooser for Email portal / `xdg-email`, Bluetooth, KDE Connect, `nautilus-sendto`, and App Chooser). On both Windows and Linux, shared folders are zipped automatically as `<name>.zip` (matching Android, with `skipExtensions` omitted for vault folders).
- Pre-flight free-space check on create (Android reports `INSUFFICIENT_SPACE`; desktop just fails).
- Windows: the engine was validated under Wine on v1.39 (see "Windows" above; re-run it after the rebase); the
  Flutter app on Windows is untested.
- macOS / iOS: not started.
- Android-only viewers and channels on desktop (`PlatformFeatures`, `lib/core/utils/platform_features.dart`): the HTML viewer and
  the EPUB reader are Android WebView platform views, which do not exist on desktop, so `PlatformFeatures.htmlViewer` /
  `.epubReader` are false there and `decideFileOpenAction` (`file_open_dispatch.dart`) routes around them: HTML opens in
  the text editor, an EPUB asks "open with", and a saved preference for the missing viewer is ignored. The text editor's
  non-UTF-8 charsets (UTF-16 files are detected from their byte-order mark) go through an Android-only channel; on desktop
  `editor_text_codecs.dart` converts UTF-16LE/BE, ISO-8859-1 and US-ASCII in Dart and the encoding picker offers those.
  Still open: the comic reader and the real desktop HTML / EPUB viewers (Phase 6). The PDF viewer is done (below).

## Raw drives (BitLocker, VeraCrypt, LUKS disks and partitions)

"Mount existing container" opens a file picker, so a disk or partition cannot be chosen there. "Mount drive" (desktop's
counterpart of Android's "Mount USB drive", same sheet) lists the disks the OS knows and unlocks the one you pick.

How it works. The engine already unlocks a raw device (`session/session_prepare.cpp`, `prepareUsbSession`): it scans the
MBR/GPT partitions for LUKS and BitLocker, then tries VeraCrypt at the start of the device and of every partition (with the
hidden-volume header). It reads and writes in 512-byte sectors through the `usbReadSectors` / `usbWriteSectors` /
`usbSyncDevice` hooks, keyed by volume slot. On Android those call into Kotlin; on desktop `ffi/ve_callbacks.cpp` forwards
them to `ffi/ve_raw_device.cpp`, which keeps one open device per slot.

| File | Role |
|---|---|
| `ffi/ve_raw_device.{h,cpp}` | slot registry, the 512-byte view of a device whose real sector is larger (4Kn: read-modify-write), BitLocker/LUKS probing for the list, JSON |
| `ffi/ve_rawdev_posix.cpp` | Linux: `open` (`O_EXCL` for a writable block device), `BLKGETSIZE64`/`BLKSSZGET`, `pread`/`pwrite`/`fsync`, `/sys/block` listing with stable `/dev/disk/by-id` paths |
| `ffi/ve_rawdev_win.cpp` | Windows: `\\.\PhysicalDriveN`, sector-aligned I/O, `FlushFileBuffers`; includes `<windows.h>` and no engine header |
| `ve_list_block_devices`, `ve_unlock_device` | the C ABI (ABI 14). `ve_lock` also closes the device |

On the Dart side the three USB channel methods are answered by `DesktopEngineHost`: `listUsbDevices` (the disk list),
`requestUsbPermission` (a re-check: desktop has no permission dialog) and `unlockUsbContainer`. A drive is addressed as
`usb:<device path>`, like an Android USB source, so cards, re-unlock and lock need no special case. Formatting a drive
(`createUsbContainer`, `getUsbDeviceCapacity`) stays Android-only.

What to know:

- **Permission.** Linux needs root, membership of the `disk` group, or a udev rule; Windows needs an elevated process. The
  list shows disks it cannot open, and the unlock says why. (Unprivileged access through udisks2 `OpenDevice` is not done.)
- **Safety.** A writable open of a Linux block device is exclusive (`O_EXCL`): the kernel refuses it while the disk or one of
  its partitions is mounted, and the unlock reports that; mount read-only to look anyway. The list tags disks that are
  mounted and the disk that carries the running OS. On Windows the OS blocks writes to the sectors of a mounted volume.
- **Disk images.** A regular file is accepted as a "disk" by `ve_unlock_device`; the native smoke test uses that to run
  without root (`ve_smoke_test device`: whole-device VeraCrypt, raw LUKS2, an MBR image with a VeraCrypt partition).
  `ve_raw_device_test` covers the sector adapter, bounds, the same-device guard and the probing against a fake disk.
- **Limits.** VeraCrypt *system* encryption (header at sector 62 of the boot drive) is not handled by the engine. On 4Kn disks
  whole-device volumes work, but the engine's partition scan assumes 512-byte sectors, so volumes inside partitions are not
  found. A raw LUKS/BitLocker volume with no partition table (for example `/dev/sdb1` on its own) is tried on desktop only
  (`VE_DESKTOP_RAW_DEVICES` in `session_prepare.cpp`). The Windows `PhysicalDriveN` number can change between boots, so a saved
  Windows drive may need to be picked again (Linux keeps a stable by-id path).
