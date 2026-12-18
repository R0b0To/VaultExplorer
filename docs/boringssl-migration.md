# Moving the native engine from mbedTLS to BoringSSL

Goal: one crypto library. Everything the engine needs from a crypto library goes through
`android/app/src/main/cpp/crypto/ve_crypto.h` (namespace `vecrypto`), which is implemented on BoringSSL. Status: every
native module is ported (phase 2 below), the mbedTLS `FetchContent` and all `mbedcrypto` link lines are gone, and
dislocker has its own BoringSSL back end. What is **not** done is a full Android/NDK and Windows build and arm64
measurements: all verification so far is on an x86-64 Linux host (see "Not verified yet").

Why not Mbed TLS 4.x instead: in 4.x the AES, GCM, CCM, ChaCha-Poly, cipher, PKCS#5, SHA-256, entropy and CTR-DRBG
headers this engine uses all moved to `mbedtls/private/` (not public API), so "upgrading" is a rewrite onto PSA of
roughly the same size as this migration, and dislocker's mbedTLS back end breaks as well. 3.6 LTS is supported until
March 2027; the 4.x LTS line is 4.1 (until March 2029).

## Phase 1 (done): facade, gap fillers, first modules

`ve_crypto` provides thin wrappers over BoringSSL (hashes, PBKDF2, AES-CBC/CFB/CTR, AES-GCM with any IV length,
ChaCha20-Poly1305, RNG, `OPENSSL_cleanse`) and implements what BoringSSL lacks:

| Needed by | mbedTLS call | `vecrypto` | Notes |
|---|---|---|---|
| VeraCrypt, LUKS, BitLocker XTS | `mbedtls_aes_xts_*` | `AesXts` | AES-128/256, ciphertext stealing, in place. Decrypt runs whole sectors through one pipelined CBC-decrypt call. |
| BitLocker datums | `mbedtls_ccm_*` | `aesCcmSeal/Open` | any nonce 7..13, tag 4..16 (BoringSSL only has fixed-parameter CCM) |
| LUKS `sha3-*` | `MBEDTLS_MD_SHA3_*` | `Hash::Sha3_*` | own Keccak; `HashCtx`, `Hmac`, `pbkdf2Portable` |
| LUKS `ripemd160` | `MBEDTLS_MD_RIPEMD160` | `Hash::Ripemd160` | BoringSSL `decrepit` (no `EVP_MD`), through the same portable HMAC/PBKDF2 |
| everything | `mbedtls_platform_zeroize` | `zeroize` | `OPENSSL_cleanse` |
| CryFS | `mbedtls_ctr_drbg_*`, entropy | `randomBytes` | `RAND_bytes` |
| prims, xfer, xchacha | `mbedtls_md_*`, `pkcs5`, `gcm`, `cipher` (CBC+PKCS#7), `chachapoly` | `hash`, `hmac`, `pbkdf2`, `aesGcm*`, `aesCbc`, `chaCha20Poly1305*` | PKCS#7 handled in `prims.cpp` (branch-free validity check) |

Ported in this phase: `crypto/prims.cpp`, `xfer/xfer_hash.cpp`, `crypto/xchacha20poly1305.cpp`,
`containers/bl_expand.h` (+ `bl_disk_expand_tool.cpp`).

### Verification done (on an x86-64 Linux host, BoringSSL ef0c0723, mbedTLS 3.6.7, dislocker 21ef6e58)

- `ve_crypto_test`: 1095 known-answer vectors whose expected values come from Python `hashlib`/`hmac`/`cryptography`
  (OpenSSL 3), never from the code under test, plus structure, tamper and parameter tests; 17,343 checks including a
  random differential run against mbedTLS 3.6.7 (hash, HMAC, PBKDF2 for all 11 hashes, XTS incl. ciphertext stealing, CCM,
  GCM with 1..40-byte IVs, CFB/CTR state carry, ChaCha-Poly). Zero failures.
- Mutation check: ten deliberate bugs (Keccak constant and padding, XTS reduction polynomial and stealing order, CCM flags
  / long-AAD header / tag compare, HMAC-SHA-3 block size, PBKDF2 XOR, CTR state) were each caught.
- ASan + UBSan (+ leak check): clean on `ve_crypto_test`, `prims_test`, `bl_expand_test`, `cryfs_block_cipher_test`, `xfer_test`.
- Existing project tests on the ported code: `prims_test` 1084/1084 (links no mbedTLS), `xfer_test` 233/233,
  `foldervault_test` 4816/4816, `cryfs_block_cipher_test`, `bl_expand_test` (also with the dislocker cross-check: dislocker's
  own CCM decryption accepts records sealed through the ported header), `disk_partition_test`.

## Gating items before mbedTLS can be removed

1. **Builds without BoringSSL assembly** (`OPENSSL_NO_ASM` is set for every Android x86/x86_64 ABI and all Windows desktop
   builds). With asm off, BoringSSL's AES is ~30x slower and AES-GCM measured ~107 MB/s against ~356 MB/s for mbedTLS. For
   **volume XTS this is no longer an issue**: `crypto/xts_engine` uses AES-NI/VAES intrinsics that do not depend on BoringSSL's
   assembly (see `docs/volume-crypto-engine.md`). It still affects BoringSSL's AES-GCM / SHA / PBKDF2 on those targets, which
   includes the folder-vault AEAD path on Windows desktop, and now also the PBKDF2 fast path (`SHA*_Transform` is plain C
   there; still not slower than mbedTLS' C code in principle, but unmeasured). Build BoringSSL with asm there (NASM on Windows x64;
   confirm the GAS `.S` path for the Android x86 ABIs) before relying on it.
2. ~~XTS encrypt slower than mbedTLS~~ superseded: the engine is 5-14x faster than either library's per-block XTS on x86; arm64
   is still unmeasured on hardware.
3. **RIPEMD-160 comes from BoringSSL `decrepit`**, which makes no stability promise. If it disappears, vendor VeraCrypt's
   `Rmd160.c` (the tree is already fetched).
4. BoringSSL has no releases: every update of the pin is a manual review (the `native-pins-report` job already covers pins).

## Phase 2 (done): all remaining modules, dislocker, build files

Ported: `scrypt`, `eme`, `siv`, `cryfs_block_cipher`, `user_entropy`, `luks_cipher`, `keyfile_mixing.h`, `cipher_shim`,
`luks_header`, `single_file_crypto`, `foldervault/fv_crypto`, `jni/crypto_bridge`, plus the zeroize-only files in
session/, containers/, ffi/ and jni/. `vecrypto` gained:

- `pbkdf2Block()` and a **compression-function PBKDF2** for SHA-1/224/256/384/512: both HMAC passes run directly on
  `SHA*_Transform` with the padding prepared once (two compressions per iteration, no context copies, cancel poll every
  1024 iterations). `pbkdf2()` is built on it; `pbkdf2Portable()` (generic HMAC loop) stays as the independent cross-check.
- `base64Encode/Decode` (LUKS2 JSON), tolerant of `\n`/`\r\n` and trailing spaces like mbedTLS was, strict otherwise.
- `cipher_shim`'s `pbkdf2HmacVe()`: any vecrypto hash, blocks derived on at most one thread per hardware thread, cancellable.
  LUKS keyslot derivation now goes through it, so a cancelled LUKS unlock stops promptly (it could not before).

`foldervault/fv_crypto.cpp` keeps BoringSSL's EVP directly for the AEAD (pooled contexts: the one-shot `vecrypto::aesGcm*`
build a fresh `EVP_CIPHER_CTX` per call, which matters at 4 KiB chunks); the mbedTLS AEAD fallback and `FV_AEAD_EVP` are gone.

**dislocker**: `dislocker/backend/ssl_bindings.h` replaces upstream's mbedTLS binding (`AES_KEY`, `AES_encrypt/decrypt`,
`AES_cbc_encrypt`, `SHA256`, `OPENSSL_cleanse`; XTS/XEX stay dislocker's own `aes-xts.c` on top of single-block ECB).
`bitlocker_deps.cmake` puts that directory on the include path instead of upstream's and links `crypto`.

### Verification (x86-64 Linux host, BoringSSL ef0c0723, mbedTLS 3.6.7 as the baseline, dislocker 21ef6e58)

- `ve_crypto_test`: 24,075 checks (KATs from OpenSSL 3, structure/tamper/parameter tests, `pbkdf2Block` against the generic
  implementation across key/salt/iteration boundaries and the cancel contract, base64 RFC vectors and rejects, and the
  differential run against mbedTLS).
- LUKS: the cryptsetup 2.7 differential suite in `crypto/test/luks_compat` (now built on BoringSSL, not mbedTLS or system
  OpenSSL): `t_cipher` 69/69, `t_read`, `t_create`, `t_ops`, `t_misc`, `t_crash`, `t_hostile` all pass, `t_fuzz` under
  ASan+UBSan: no memory errors; its two timeouts are a crafted LUKS1 `mkDigestIterations = 2^32-1` that hangs the previous
  mbedTLS build identically (a cap on digest iterations would fix it; not done here).
- `foldervault_test` 4816/4816, `foldervault_storage_test`, `cryfs_block_cipher_test`, `user_entropy_test`, `prims_tests`
  1084/1084, `xts_engine_test` 26,787, `cascade_range_test` 21,153, `kdf_table_test`, `vc_header_build/backup/expand_test`,
  `bl_expand_test` (with and without the dislocker cross-check), `jni_password_utf8_test`, `ve_xfer_test`, all with no mbedTLS
  linked. dislocker's own XTS/CBC/SHA-256 through the new binding header match `vecrypto::AesXts` / `aesCbc` / `hash`
  (322 checks), and all 30 `dislocker_lib` sources compile against it.
- `crypto/test/single_file_compat` (new): `single_file_crypto` through a CLI, 412+ checks over XChaCha20-Poly1305, AES-GCM and
  AES Crypt: round trips around chunk/block boundaries, wrong password, tampered bytes, cross-decryption with the previous
  build in both directions, and AES Crypt interop with pyAesCrypt.

### Performance against the mbedTLS implementation (same machine, 1 core)

| Operation | before (mbedTLS) | after |
|---|---|---|
| PBKDF2-HMAC-SHA512, 200k iterations | 0.21 s | 0.08 s |
| PBKDF2-HMAC-SHA256, 500k iterations | 0.40 s | 0.05 s |
| PBKDF2-HMAC-SHA1, 500k iterations | 0.33 s | 0.09 s |
| LUKS1 unlock, SHA-256, 2M iterations | 3.18 s | 0.40 s |
| LUKS2 unlock, SHA-512, 1M iterations | 1.06 s | 0.42 s |
| LUKS1 unlock, SHA-1, 2M iterations | 2.71 s | 0.75 s |
| single-file encrypt/decrypt 128 MiB, XChaCha20-Poly1305 | 0.77 / 0.76 s | 0.22 / 0.19 s |
| same, AES-GCM | 1.12 / 1.17 s | 0.23 / 0.20 s |
| same, AES cascade (index 3) | 1.22 / 1.21 s | 0.31 / 0.29 s |
| AES-256-GCM, 1 MiB buffers | 355 MB/s | ~14,000 MB/s |

AES-XTS volume I/O is served by `crypto/xts_engine` (unchanged). The x86 numbers come from AES-NI/SHA-NI builds;
Android arm64 and the no-asm targets are not measured (gating item 1).

### Behaviour changes worth knowing

- **AES Crypt (cipher index 2) encryptor fixed.** It added a full PKCS#7-style padding block when the size was a multiple of
  16 (the format pads only partial blocks), so such files decrypted to 16 extra bytes (and an empty file to 16 bytes), and a
  last chunk of exactly 64 KiB wrote 16 bytes past its buffer. All of that predates the migration (the previous build fails
  the same tests); it now follows the format and pyAesCrypt reads and writes the same files. Files already encrypted by the
  old encryptor with a size that is a multiple of 16 still decrypt to the data plus 16 trailing `0x10` bytes.
- `pbkdf2*` with 0 iterations now fails; mbedTLS silently treated it as 1. A LUKS header claiming 0 iterations is rejected.
- LUKS progress callbacks now send the app's own `HashId` numbering (SHA-512 = 0, SHA-256 = 1, others 255) instead of
  mbedTLS' internal enum, which the UI labelled wrongly.
- PBKDF2 salts are no longer limited to 252 bytes on the VeraCrypt/LUKS SHA path.

### Not verified yet

- A real Android (NDK) build, an arm64 build, and the Windows desktop engine build: CMake was edited by hand and checked by
  reading, `scripts/check_native_pins.py`, `check_engine_portable.py`, `check_ffi_layout.py` and `check_code_boundaries.py`;
  the JNI/FFI/session/container files that only changed `zeroize` were syntax-checked where their third-party headers
  allowed, not built.
- Anything on a device: BoringSSL's arm64 SHA-2/AES paths should beat mbedTLS' but that is unmeasured.
- Gating items 1 and 3 above.

## Running the tests by hand

    # BoringSSL only (the permanent configuration)
    g++ -std=c++20 -O2 -I. -I$BSSL/include crypto/test/ve_crypto_test.cpp crypto/ve_crypto.cpp \
        $BSSL_BUILD/libdecrepit.a $BSSL_BUILD/libcrypto.a -lpthread -o ve_crypto_test && ./ve_crypto_test
    # with the (optional, no longer built by CMake) mbedTLS oracle and throughput comparison; needs an mbedTLS 3.6 release
    # tarball (not the git archive of a tag: it lacks the `framework` submodule)
    g++ ... -DVE_WITH_MBEDTLS_ORACLE -I$MBEDTLS/include ... $MBEDTLS/library/libmbedcrypto.a ... && ./ve_crypto_test --bench

    # LUKS against real cryptsetup, and the single-file feature against pyAesCrypt (+ optionally another build)
    export VC=... BSSL=... BSSL_BUILD=...
    make -C crypto/test/luks_compat && (cd crypto/test/luks_compat && ./run_all.sh)
    make -C crypto/test/single_file_compat && HARNESS=crypto/test/single_file_compat/build/sfc_cli python3 crypto/test/single_file_compat/t_single_file.py

Regenerate the vectors with `python3 crypto/test/gen_ve_crypto_kat.py > crypto/test/ve_crypto_kat.inc`
(needs `cryptography`; the script asserts a few published vectors before emitting anything).
