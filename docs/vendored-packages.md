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
| `CMakeLists.txt` | mbedTLS v3.6.7, BoringSSL (zip of commit `ef0c072`), libgav1 v0.20.0 (commit `c05bf9b`), libavif (commit `c5240fc`), zxing-cpp v3.1.1, zlib v1.4, FatFs 4.0.4, ntfs-3g 2026.11.30 (commit `76c5f3d`), e2fsprogs v1.47.4, cJSON v1.7.18, VeraCrypt 1.26.29 (primitives only), utf8proc v2.10.0 (desktop engine only, `URL_HASH`-verified) |
| `archive_deps.cmake` | bzip2 1.0.8, xz v5.8.5, zstd v1.6.0, libarchive v3.8.11 |
| `bitlocker_deps.cmake` | dislocker v0.7.4 (commit `21ef6e5`); adapted sources also live in `cpp/dislocker/` |
| `ffmpeg_deps.cmake` | FFmpeg n9.1 |
| `imaging_deps.cmake` | libjpeg-turbo 3.1.4, libpng v1.6.59, libwebp v1.6.0 |

Patched on top of upstream: libarchive (`archive/patches/libarchive-7zip-encryption.patch` plus the RAR5
includes next to it) and ntfs-3g (`filesystems/patches/ntfs-3g-lookup-by-mbsname.patch`). A new upstream
release has to be checked against these patches before the pin moves.

The libarchive RAR5 part is not a patch file: `archive/patches/apply_patch_once.cmake` splices decryption into
the RAR5 reader through exact text anchors (each must match once). An anchor that still matches can still be
wrong, because upstream may add a new code path around it. `archive_rar5_encrypted_test` is the only check that
the result decrypts, so run it (the `native_host_tests` job does) after every libarchive bump.

Every pin carries a version label (`scripts/check_native_pins.py` enforces it in CI). One is explicitly
unversioned: BoringSSL has no releases (pinned commit of 2026-08-12).

Three pins use a mutable tag instead of a commit SHA: zxing-cpp `v3.1.1`, zlib `v1.4` and bzip2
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
version. Treat this as the order in which to do the full review. Rows 1 to 4 have since been bumped; see "Bumps applied".

| Priority | Pin | Newest tag | What the upstream history shows (not exhaustive) | Check |
|---|---|---|---|---|
| 1 | ntfs-3g `2026.7.7` | `2026.11.30` (4 newer) | 260 commits incl. fixes for a heap buffer overflow when inheriting an ACL, a use-after-free after a failed index lookup, out-of-bounds reads in symlink and extended-attribute handling, and a run-length overflow in mapping pairs | NTFS metadata from a container is untrusted input. Re-apply `filesystems/patches/ntfs-3g-lookup-by-mbsname.patch`; rerun `native_ntfs_backend_tests` |
| 2 | libarchive `v3.8.9` | `v3.8.11` (2 newer) | 271 commits; PR titles mention a RAR5 integer overflow, an out-of-bounds write in compress, an ISO9660 boot-image size overflow, an iconv overflow and several use-after-frees (some may be in command-line tools this build does not include) | Re-apply `archive/patches/libarchive-7zip-encryption.patch` and the RAR5 includes next to it; rerun the `native_host_tests` CI job (`archive_engine_test`). The patch step fails configure if it no longer applies |
| 3 | xz `v5.8.3` | `v5.8.5` (2 newer) | 5.8.4 (2026-09-09): invalid memory access when a decoder is reinitialized after an allocation failure (GHSA-5qpq-xqfv-j9pg, "all versions since 5.0.0"). 5.8.5 (2026-12-03, "includes security fixes"): LZMA2 encoder data corruption that can read before an array when the dictionary is under 64 KiB (GHSA-vhhh-g38j-pr8q), an x86 BCJ filter bug on buffers over 4 GiB (GHSA-6237-3fq8-r2hg), and a buffer overflow when the multithreaded encoder is reinitialized with a different block size | libarchive's xz writer runs single-threaded here (the app sets no `threads` option, although `archive_deps.cmake` enables `HAVE_LZMA_STREAM_ENCODER_MT`), so the multithreaded-encoder fix is probably not reachable. The LZMA2-encoder and BCJ-filter fixes may be, through 7z and tar.xz creation |
| 4 | zlib `v1.3.1` | `v1.4` (via 1.3.2) | 1.4 (2026-11-04) lists about ten memory-safety fixes: a `gzwrite()` overflow (CVE-2026-85091), a write past the buffer in `inflateGetDictionary()`, a window write overrun after `inflateSync()`, `inflatePrime()`/`deflatePrime()` read and write errors, and minizip vulnerabilities. Pinned by mutable tag | Built only for the Windows desktop engine (`VAULTEXPLORER_DESKTOP AND WIN32`); every other build links the platform's libz, so this pin does not decide Android or Linux. 1.4 changes the CMake build; test the Windows build |
| 5 | mbedTLS `v3.6.7` | `v3.6.8` (same LTS line, 2026-11-16) | Spectre v1 side-channel fixes in AES/GCM and in non-authenticated ciphers; MD5/SHA-1/SHA-224/SHA-256/RIPEMD-160 give wrong digests when 4 GiB or more is passed in one call; many TLS/X.509 fixes | No TLS or X.509 calls found in the app's own sources, so the TLS items are probably unreachable. Still to check: whether the app's AES paths use mbedTLS or BoringSSL, and the input sizes at the one-shot hash call sites (`luks_cipher.cpp`, `fv_crypto.cpp`, `bl_expand.h`) |
| 6 | libjpeg-turbo `3.1.4` | `3.2.1` | Fixes are mostly in the TurboJPEG API; this build sets `WITH_TURBOJPEG=OFF` | Low priority. `3.1.90` is a 3.2 beta tag |
| 7 | cJSON `v1.7.18`, VeraCrypt `1.26.29`, zstd `v1.5.7`, zxing-cpp `v3.1.1`, utf8proc `v2.10.0` | `v1.7.19`, `1.26.31`, `v1.6.0`, `v3.2.1`, `v2.12.0` | Release notes not read | VeraCrypt is used for primitives only; utf8proc is desktop only |

Current as of this comparison: libavif `v1.4.2`, FatFs `4.0.4`, e2fsprogs `v1.47.4`, FFmpeg `n9.1`, libpng
`v1.6.59`, libwebp `v1.6.0`, bzip2 `1.0.8`.

Not comparable by tag: BoringSSL (commit of 2026-08-12, 371 commits behind master on 2026-12-08). dislocker and
libgav1 were unversioned when this comparison was made; they are now pinned to v0.7.4 and v0.20.0.

## Bumps applied (2026-12-08 to 2026-12-09)

**ntfs-3g `2026.7.7` to `2026.11.30`** (commit `76c5f3d`). The local patch applies unchanged, and all 36 compiled
sources still exist. Upstream now uses `INT_MAX` and `UINT_MAX` in five files without including `<limits.h>`
(`ea.c`, `object_id.c`, `reparse.c`, `security.c`, `unistr.c`), so the generated `config.h` in `CMakeLists.txt`
includes it (guarded by `HAVE_LIMITS_H`, which is defined earlier in that file); without it the new tree does not
compile on glibc. `filesystems/test/run_ntfs_backend_test.sh` (the `native_ntfs_backend_tests` job) gives the same
result before and after: 23 tests, 2,526 checks, same stderr.

**libarchive `v3.8.9` to `v3.8.11`** (commit `03036ff`) **and xz `v5.8.3` to `v5.8.5`** (commit `4ff438e`).
libarchive cuts releases from master, so this is 271 commits of upstream change including new features, not
only fixes. Three things had to change:

- `libarchive-7zip-encryption.patch` no longer applied. It was rebased with a three-way merge; the one conflict
  was upstream adding `compressor_name()` where the patch inserts its 7zAES code, and both were kept.
- RAR5 hook 3: upstream rewrote `consume()` (only a negative return is fatal now).
- RAR5 hook 3b (new): upstream's rewritten `read_var()` peeks the stream directly, bypassing the decrypted
  header view, so every RAR5 archive with encrypted file names failed with "Base block header is too large".
  All 15 other anchors still matched and everything compiled, so only a real decryption test could show this.
  The repository had no RAR test; `archive_rar5_encrypted_test` (libarchive's own encrypted fixtures, embedded)
  now covers it, passes, and fails without hook 3b.

Also changed in this tree, separately from the above: zstd `v1.6.0`, zlib `v1.4`, dislocker `v0.7.4` and the libgav1
label `v0.20.0`. Of these, only zstd was exercised here, through the archive tests below. zlib is built only on
Windows, and neither the dislocker bump (it needed a new include path) nor the Windows build was run.

Verified on a Linux host with libarchive, xz, zstd and the patched code built with AddressSanitizer:
`archive_engine_test`, `archive_create_options_test`, `archive_split_test` and `archive_rar5_encrypted_test`, no
reports, using this tree's own `archive_deps.cmake`, patch and hooks. Not verified here: the Android (NDK, BoringSSL)
and Windows builds; this host used system OpenSSL 3.0, and the tests that need the whole project CMake (it fetched
libgav1 from googlesource) were not run. Run `native_host_tests` and an Android build before merging.

Not bumped: mbedTLS (its integration could not be tested without the full build), and everything in the table
from row 5 on.

## Tooling

- `scripts/check_native_pins.py` (CI, offline): every pin has a version label; no new mutable-tag pins.
- `scripts/check_native_pins.py --upstream`: the comparison above, on demand. The "Native pins report"
  workflow runs it weekly and writes the result to the run summary. It never fails the build.
