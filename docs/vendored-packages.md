# Vendored and hand-pinned dependencies

Dependabot (`.github/dependabot.yml`) tracks pub, Gradle and GitHub Actions. Everything below is invisible to
it, so it is reviewed by hand. Several of these parse untrusted files (media, images, archives, filesystems)
inside an app that holds decrypted vault content, so an upstream security fix should not wait for someone to
remember.

Pins checked against the CMake files as of v1.73.0+77 (2026-12-08).
Last full review: never (this file was added on 2026-12-05).
First-pass comparison with upstream: 2026-12-08, versions plus changelog/commit triage only. See
"First-pass comparison" below; reachability in this app and the local patches are not yet assessed.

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
| `CMakeLists.txt` | mbedTLS v3.6.7, BoringSSL (zip of commit `ef0c072`), libgav1 (commit `c05bf9b`), libavif (commit `c5240fc`), zxing-cpp v3.1.1, zlib v1.3.1, FatFs 4.0.4, ntfs-3g (commit `d327833`), e2fsprogs v1.47.4, cJSON v1.7.18, VeraCrypt 1.26.29 (primitives only), utf8proc v2.10.0 (desktop engine only, `URL_HASH`-verified) |
| `archive_deps.cmake` | bzip2 1.0.8, xz v5.8.3, zstd v1.5.7, libarchive v3.8.9 |
| `bitlocker_deps.cmake` | dislocker (commit `38dab03`); adapted sources also live in `cpp/dislocker/` |
| `ffmpeg_deps.cmake` | FFmpeg n9.1 |
| `imaging_deps.cmake` | libjpeg-turbo 3.1.4, libpng v1.6.59, libwebp v1.6.0 |

Patched on top of upstream: libarchive (`archive/patches/libarchive-7zip-encryption.patch` plus the RAR5
includes next to it) and ntfs-3g (`filesystems/patches/ntfs-3g-lookup-by-mbsname.patch`). A new upstream
release has to be checked against these patches before the pin moves.

Every pin now carries a version label (`scripts/check_native_pins.py` enforces it in CI). Two are
explicitly unversioned: BoringSSL has no releases (pinned commit of 2026-08-12), and the libgav1 release
is not identified yet (its host, chromium.googlesource.com, was unreachable when the labels were added;
look it up by hand). dislocker is `v0.7.3` plus 69 commits.

Three pins use a mutable tag instead of a commit SHA: zxing-cpp `v3.1.1`, zlib `v1.3.1` and bzip2
`bzip2-1.0.8`. A moved tag would silently change what gets built. They are listed in
`MUTABLE_TAG_ALLOWLIST` in `scripts/check_native_pins.py`; resolve each to a SHA the next time it is
bumped and delete the entry. BoringSSL is fetched as a commit zip without `URL_HASH`.

The Flutter SDK is the `.flutter` git submodule, pinned to a commit.

## Quarterly review

0. Run `python3 scripts/check_native_pins.py --upstream` (or read the weekly "Native pins report" workflow
   summary) for the list of newer tags. It needs only `git` and network access.
1. For each item above, read the upstream release notes since the pinned version. Look for security fixes first:
   libmpv and FFmpeg, libwebp, libpng, libjpeg-turbo, zlib, libarchive, xz, zstd, mbedTLS, BoringSSL, ntfs-3g,
   e2fsprogs and dislocker all read untrusted input.
2. `re_editor`: check whether upstream now contains any of the patches in `PATCHES.md`. Send them upstream or
   drop them as they land.
3. `media_kit_libs_windows_video`: check `media-kit/libmpv-win32-video-build` for a newer build and update the
   SHA-256 together with the URL.
4. `androidx.pdf`: check for a beta or stable release.
5. Update "Last reviewed" above.

## First-pass comparison (2026-12-08)

Method: `git ls-remote` tags for every pin, then the upstream changelog or the commit history between the pinned
tag and the newest tag. A newer release is **not** the same as a vulnerable app: nothing below has been checked
for reachability from this app's code paths, and none of the local patches has been re-applied to a newer
version. Treat this as the order in which to do the full review.

| Priority | Pin | Newest tag | What the upstream history shows (not exhaustive) | Check |
|---|---|---|---|---|
| 1 | ntfs-3g `2026.7.7` | `2026.11.30` (4 newer) | 260 commits incl. fixes for a heap buffer overflow when inheriting an ACL, a use-after-free after a failed index lookup, out-of-bounds reads in symlink and extended-attribute handling, and a run-length overflow in mapping pairs | NTFS metadata from a container is untrusted input. Re-apply `filesystems/patches/ntfs-3g-lookup-by-mbsname.patch`; rerun `native_ntfs_backend_tests` |
| 2 | libarchive `v3.8.9` | `v3.8.11` (2 newer) | 271 commits; PR titles mention a RAR5 integer overflow, an out-of-bounds write in compress, an ISO9660 boot-image size overflow, an iconv overflow and several use-after-frees (some may be in command-line tools this build does not include) | Re-apply `archive/patches/libarchive-7zip-encryption.patch` and the RAR5 includes next to it; rerun the `native_host_tests` CI job (`archive_engine_test`). The patch step fails configure if it no longer applies |
| 3 | xz `v5.8.3` | `v5.8.5` (2 newer) | 5.8.4 (2026-09-09): invalid memory access when a decoder is reinitialized after an allocation failure (GHSA-5qpq-xqfv-j9pg, "all versions since 5.0.0"). 5.8.5 (2026-12-03, "includes security fixes"): LZMA2 encoder data corruption that can read before an array when the dictionary is under 64 KiB (GHSA-vhhh-g38j-pr8q), an x86 BCJ filter bug on buffers over 4 GiB (GHSA-6237-3fq8-r2hg), and a buffer overflow when the multithreaded encoder is reinitialized with a different block size | The app creates archives (`archive_create_options_test.cpp`), so the encoder fixes may apply, not only the decoder ones |
| 4 | zlib `v1.3.1` | `v1.4` (via 1.3.2) | 1.4 (2026-11-04) lists about ten memory-safety fixes: a `gzwrite()` overflow (CVE-2026-85091), a write past the buffer in `inflateGetDictionary()`, a window write overrun after `inflateSync()`, `inflatePrime()`/`deflatePrime()` read and write errors, and minizip vulnerabilities. Pinned by mutable tag | 1.4 changes the CMake build; test the Android and desktop builds |
| 5 | mbedTLS `v3.6.7` | `v3.6.8` (same LTS line, 2026-11-16) | Spectre v1 side-channel fixes in AES/GCM and in non-authenticated ciphers; MD5/SHA-1/SHA-224/SHA-256/RIPEMD-160 give wrong digests when 4 GiB or more is passed in one call; many TLS/X.509 fixes | No TLS or X.509 calls found in the app's own sources, so the TLS items are probably unreachable. Still to check: whether the app's AES paths use mbedTLS or BoringSSL, and the input sizes at the one-shot hash call sites (`luks_cipher.cpp`, `fv_crypto.cpp`, `bl_expand.h`) |
| 6 | libjpeg-turbo `3.1.4` | `3.2.1` | Fixes are mostly in the TurboJPEG API; this build sets `WITH_TURBOJPEG=OFF` | Low priority. `3.1.90` is a 3.2 beta tag |
| 7 | cJSON `v1.7.18`, VeraCrypt `1.26.29`, zstd `v1.5.7`, zxing-cpp `v3.1.1`, utf8proc `v2.10.0` | `v1.7.19`, `1.26.31`, `v1.6.0`, `v3.2.1`, `v2.12.0` | Release notes not read | VeraCrypt is used for primitives only; utf8proc is desktop only |

Current as of this comparison: libavif `v1.4.2`, FatFs `4.0.4`, e2fsprogs `v1.47.4`, FFmpeg `n9.1`, libpng
`v1.6.59`, libwebp `v1.6.0`, bzip2 `1.0.8`.

Not comparable by tag: BoringSSL (commit of 2026-08-12, 371 commits behind master), dislocker (28 commits
behind master; its adapted sources in `cpp/dislocker/` have to be merged by hand) and libgav1 (unidentified).

## Tooling

- `scripts/check_native_pins.py` (CI, offline): every pin has a version label; no new mutable-tag pins.
- `scripts/check_native_pins.py --upstream`: the comparison above, on demand. The "Native pins report"
  workflow runs it weekly and writes the result to the run summary. It never fails the build.
