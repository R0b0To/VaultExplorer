# Vendored and hand-pinned dependencies

Dependabot (`.github/dependabot.yml`) tracks pub, Gradle and GitHub Actions. Everything below is invisible to
it, so it is reviewed by hand. Several of these parse untrusted files (media, images, archives, filesystems)
inside an app that holds decrypted vault content, so an upstream security fix should not wait for someone to
remember.

Pins are as of v1.72.0+76. Last reviewed: never (this file was added on 2026-12-05).

## Vendored Dart packages (`packages/`)

| Package | Base | What differs from upstream | Where it is written down |
|---|---|---|---|
| `re_editor` | 0.10.0 | Large-file performance patches (skipped chunk analysis, bounded paragraph cache, binary-search line lookup, cheaper backward scrolling) and an opt-in pinned line number in the gutter | `packages/re_editor/PATCHES.md` |
| `media_kit_libs_windows_video` | 1.0.11 (media-kit commit `b7a75198`) | libmpv download pinned to the media-kit build of 2026-11-23 (mpv 0.42.0, FFmpeg n9.1), SHA-256 checked | `packages/media_kit_libs_windows_video/README.md` |

`re_highlight ^0.0.3` is a normal dependency but pre-1.0; check it for activity when reviewing `re_editor`.

## Android libraries Dependabot can see but cannot judge

- `androidx.pdf:pdf-viewer-fragment` and `pdf-core`, `1.0.0-alpha19`. Alpha APIs can change or disappear between
  releases. This is the sandboxed PDF viewer for API 31+ devices (see `docs/architecture.md`, "In-vault viewers").
- `io.github.anilbeesetti:nextlib-media3ext`, `1.11.1-0.16.0`. A third-party FFmpeg extension that must match the
  `androidx.media3` version (1.11.1).

## Native sources pinned in CMake (`android/app/src/main/cpp/`)

| File | Pins |
|---|---|
| `CMakeLists.txt` | mbedTLS v3.6.7, BoringSSL (zip of commit `ef0c072`), libgav1 (commit `c05bf9b`), libavif (commit `c5240fc`), zxing-cpp v3.1.1, zlib v1.3.1, FatFs 4.0.4, ntfs-3g (commit `d327833`), e2fsprogs v1.47.4, cJSON v1.7.18, VeraCrypt 1.26.29 (primitives only) |
| `archive_deps.cmake` | bzip2 1.0.8, xz v5.8.3, zstd v1.5.7, libarchive v3.8.9 |
| `bitlocker_deps.cmake` | dislocker (commit `38dab03`); adapted sources also live in `cpp/dislocker/` |
| `ffmpeg_deps.cmake` | FFmpeg n9.1 |
| `imaging_deps.cmake` | libjpeg-turbo 3.1.4, libpng v1.6.59, libwebp v1.6.0 |

Patched on top of upstream: libarchive (`archive/patches/libarchive-7zip-encryption.patch` plus the RAR5
includes next to it) and ntfs-3g (`filesystems/patches/ntfs-3g-lookup-by-mbsname.patch`). A new upstream
release has to be checked against these patches before the pin moves.

Five pins carry no version in the CMake file (BoringSSL, libgav1, libavif, ntfs-3g, dislocker). Add a
`# vX.Y.Z` comment the next time one is touched, as the others have.

The Flutter SDK is the `.flutter` git submodule, pinned to a commit.

## Quarterly review

1. For each item above, read the upstream release notes since the pinned version. Look for security fixes first:
   libmpv and FFmpeg, libwebp, libpng, libjpeg-turbo, zlib, libarchive, xz, zstd, mbedTLS, BoringSSL, ntfs-3g,
   e2fsprogs and dislocker all read untrusted input.
2. `re_editor`: check whether upstream now contains any of the patches in `PATCHES.md`. Send them upstream or
   drop them as they land.
3. `media_kit_libs_windows_video`: check `media-kit/libmpv-win32-video-build` for a newer build and update the
   SHA-256 together with the URL.
4. `androidx.pdf`: check for a beta or stable release.
5. Update "Last reviewed" above.
