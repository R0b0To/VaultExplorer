# VaultExplorer

[![Android](https://img.shields.io/badge/Android-8.0%2B%20%28API%2026%2B%29-3DDC84?style=flat&logo=android)](https://developer.android.com)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Donate](https://img.shields.io/badge/Ko--Fi-Support%20Project-FF5E5B?style=flat&logo=ko-fi)](https://ko-fi.com/K3K2ND3Y8)

Mount, browse, and manage encrypted containers on Android without a PC. Decryption runs locally in a native C++ engine, and the app has no internet permission.

A beta desktop version for Linux and Windows is also available ([see Install](#install)).

## Screenshots

<p align="center">
  <img width="250" alt="All your vaults in one app" src="fastlane/metadata/android/en-US/images/phoneScreenshots/1.png" />
  <img width="250" alt="Browse files" src="fastlane/metadata/android/en-US/images/phoneScreenshots/2.png" />
  <img width="250" alt="Create vaults" src="fastlane/metadata/android/en-US/images/phoneScreenshots/3.png" />
  <img width="250" alt="Media viewer" src="fastlane/metadata/android/en-US/images/phoneScreenshots/4.png" />
  <img width="250" alt="Built-in power tools" src="fastlane/metadata/android/en-US/images/phoneScreenshots/5.png" />
</p>

## Supported formats

| Format | Notes |
|---|---|
| **VeraCrypt** | Standard and hidden volumes, PIM, keyfiles, all ciphers/cascades, `.vchdr` backup & restore, in-place expansion |
| **LUKS1 / LUKS2** | XTS and CBC modes, PBKDF2 / Argon2id/i, passphrases or keyfiles, multiple keyslots, in-place expansion |
| **BitLocker** | Password or 48-digit recovery key (including BitLocker To Go), volume expansion |
| **VHD / VHDX** | Fixed and dynamic images (VeraCrypt, LUKS, BitLocker, or unencrypted), in-place expansion |
| **Cryptomator** | Formats 7 and 8, 7→8 migration, symbolic links |
| **gocryptfs** | Format v2 (0.7 to current): AES-256-GCM, XChaCha20-Poly1305, AES-SIV |
| **CryFS** | Format 0.10 (0.10.x–2.x), all 21 ciphers |

**Filesystems:** FAT12/16/32, exFAT, NTFS, and ext2/3/4 (symlinks supported on Cryptomator, ext2/3/4, and NTFS).

<details>
<summary>Format limitations & compatibility notes</summary>

- **LUKS:** No dm-integrity/AEAD volumes, in-progress reencryption, `ecb`/`lrw`/`benbi`/`tcw` modes, AES-192, or Argon2 memory above 1 GiB. See the [cryptsetup compatibility suite](android/app/src/main/cpp/crypto/test/luks_compat/README.md).
- **gocryptfs:** No FIDO2 or `-reverse` vaults; symlinks are hidden. See [conformance details](android/app/src/main/cpp/foldervault/README.md#gocryptfs-conformance-with-the-official-implementation).
- **CryFS:** Older-format vaults or vaults locked to another device aren't modified without your consent. Scrypt works up to 1 GiB on bounded RAM.

</details>

## Features

### Browse & play
- **File manager** — list, grid, and masonry views, tabs, dual-pane mode (landscape/desktop), batch rename, search, and resumable transfers across vaults (up to 8 volumes mounted at once).
- **Gallery & music** — photo/video gallery with offline location lookup and filters ([guide](docs/gallery-filter.md)), plus a unified music library across unlocked vaults ([guide](docs/music-library.md)).
- **Built-in viewers** — images (incl. HEIC, Motion Photos, 360° panoramas), video/audio (with 360° video on Android, subtitles, EQ), PDF, EPUB, comics, Markdown, RTF, HTML, and text—streamed straight from the vault.
- **Archives** — browse, extract, and create ZIP, 7-Zip (AES-256), TAR, ISO, CPIO, and open RAR4/RAR5 (including nested and password-protected archives).

### Create & edit
- **Vault camera & scanner** — capture photos, video, panoramas, and multi-page PDF scans straight into a container (with an optional voice recorder too).
- **Built-in editors** — annotate/redact images, edit Exif/XMP/IPTC metadata, and losslessly trim or merge video and audio.
- **Manage vaults** — create, expand, repair, back up headers, add hidden VeraCrypt volumes, or spread a volume across media files (composite containers).

### Passwords & power tools
- **Item vault & Authenticator** — store passwords, cards, notes, IDs, and live TOTP/HOTP codes; import/export KeePass, Bitwarden, Proton, CSV, Aegis, 2FAS, andOTP, and Google or LastPass Authenticator, and import Ente Auth and Raivo ([guide](docs/password-interchange.md)).
- **Tools tab** — passphrase/keyfile generator, single-file encryption (including passphrase `age` files and PaperAge-style QR backups), hash verifier, folder sync & diff, storage analyzer, duplicate finder, and split/join.

### Storage & integration
- **External & app storage** — works with SD cards, USB OTG (no root), private app-storage vaults, and cloud storage via Android document providers or bridge apps like [RSAF](https://github.com/chenxiaolong/RSAF) and [Round-Sync](https://github.com/newhinton/Round-Sync).
- **Sync, sharing & automation** — scheduled or on-unlock folder auto-sync, share-to-vault, expose unlocked vaults to other apps, a beta Tasker/MacroDroid API ([setup guide](docs/vaultexplorer-automation-setup.md)), and a command-line tool for Linux, Windows and the Android terminal ([guide](docs/cli.md)).
- **Customization** — 12 languages, OLED and custom themes, Material You, settings export/import (never includes passwords or vault lists).

## Security & privacy

- **Fully offline** — no `INTERNET` permission. Decryption runs in memory where possible; temporary scratch files stay in private cache and are zero-wiped afterwards.
- **App & vault locks** — master password/PIN/pattern/biometrics with escalating lockout, optional Android Keystore caching, and Android backup disabled.
- **Shoulder-surfing protection** — screenshot blocking (`FLAG_SECURE`) and an instant privacy curtain when switching apps.
- **Mask Mode** — disguises the app as a plain local file manager; hold the title for 2 seconds to reveal your vaults.
- **Panic & duress** — trigger configurable wipe/lock tiers via Quick Settings, PanicKit apps (e.g. Ripple, Wasted), automation, reboot, or a duress code.
- **Safe clipboard** — sensitive copies auto-clear after 30 seconds on Android 13+.

See [PRIVACY_POLICY.md](PRIVACY_POLICY.md) for full details.

## Install

### Android
Download the APK for your architecture (`arm64`, `armeabi`, or `x64`) from [Releases](https://github.com/R0b0To/VaultExplorer/releases). Requires Android 8.0+.

Signing certificate SHA-256 fingerprint:
```
0bde9d3b0ee3f56617d02632c843b1629bf0b2faa4560dff5d26f651dc325f19
```

### Desktop (Linux & Windows — beta)
Most features are ported, though some rough edges remain. Packages are available in [Releases](https://github.com/R0b0To/VaultExplorer/releases):

| Platform | Portable | Installer |
|---|---|---|
| **Linux x64** | `.tar.gz` (run `./vaultexplorer`) or `.AppImage` (`chmod +x` it, then run it) | `.deb` (`sudo apt install ./VaultExplorer-*.deb`) or, for Fedora, `.rpm` (`sudo dnf install ./VaultExplorer-*.rpm`) |
| **Windows x64** | `-portable.zip` (run `vaultexplorer.exe`) | `-setup.exe` |

*Notes:* The Linux `.deb`, `.tar.gz` and `.AppImage` are built on Ubuntu 24.04, so they need Ubuntu 24.04 or newer, or a distribution with a comparable glibc; the `.rpm` is built on the Fedora release named in its file name (`.fc44.rpm`) and installs on that release or newer. The AppImage and the `.tar.gz` use the system's GTK 3, libsecret and libmpv. If the AppImage does not start because FUSE is missing, run it with `--appimage-extract-and-run`. Video playback requires `libmpv`; mounting vaults in your system file manager requires `fuse3` (Linux) or [WinFsp](https://winfsp.dev) (Windows). Windows builds aren't code-signed, so SmartScreen may warn on first run.

### Build from source
Requires Android SDK 26+, Java 21, and CMake 3.18+ (Gradle installs NDK r28c automatically).

```bash
git clone --recurse-submodules https://github.com/R0b0To/VaultExplorer.git
cd VaultExplorer
.flutter/bin/flutter pub get
.flutter/bin/flutter build apk --release
```

Third-party versions and licenses are listed in [NOTICE.md](NOTICE.md).

## Donate

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/K3K2ND3Y8)

- **Bitcoin (BTC):** `bc1qszzfa2sm7hzyvd7wktgtfzgpmyv7e7um0wrtl2`
- **Lightning:** `aeidolon@cake.cash`
- **Monero (XMR):** `88qPr4aY9B62c1LXoiX9YV58gKB2jFYRx9YijBgPK3h32HnF93aytJCPKu58fbpa8XNKbJWpFGnnGM81rBCdpUje1WvfHaY`

## License

GPLv3 — see [LICENSE](LICENSE).
