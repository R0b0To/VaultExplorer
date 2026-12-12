# Moving the native engine from mbedTLS to BoringSSL

Goal: one crypto library. Everything the engine needs from a crypto library goes through
`android/app/src/main/cpp/crypto/ve_crypto.h` (namespace `vecrypto`), which is implemented on BoringSSL. Modules are
ported one at a time; a ported module links the CMake target `ve_crypto` and no longer needs `mbedcrypto`. mbedTLS is
deleted from the build only after the last module and the gating items below are done.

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
   includes the folder-vault AEAD path on Windows desktop (`FV_AEAD_EVP`). Build BoringSSL with asm there (NASM on Windows x64;
   confirm the GAS `.S` path for the Android x86 ABIs) before relying on it.
2. ~~XTS encrypt slower than mbedTLS~~ superseded: the engine is 5-14x faster than either library's per-block XTS on x86; arm64
   is still unmeasured on hardware.
3. **RIPEMD-160 comes from BoringSSL `decrepit`**, which makes no stability promise. If it disappears, vendor VeraCrypt's
   `Rmd160.c` (the tree is already fetched).
4. BoringSSL has no releases: every update of the pin is a manual review (the `native-pins-report` job already covers pins).

## Remaining modules (mbedtls_ references, non-test, at the end of phase 1)

`crypto/luks_header.cpp` 102 (base64, XTS, SHA-3/RIPEMD, PBKDF2), `crypto/single_file_crypto.cpp` 97,
`session/session_prepare.cpp` 36, `foldervault/fv_crypto.cpp` 33, `crypto/cryfs_block_cipher.cpp` 31, `crypto/siv.cpp` 30,
`containers/container_create.cpp` 30, `crypto/eme.cpp` 26, `crypto/cipher_shim.cpp` 21, `jni/crypto_bridge.cpp` 19,
`crypto/user_entropy.cpp` 15, `containers/container_repair.cpp` 13, `crypto/scrypt.cpp` 11, then about 15 files with 1-9 each
(mostly `mbedtls_platform_zeroize` -> `vecrypto::zeroize`). `crypto/cascade.*` and the XTS parts of `cipher_shim` / `luks_cipher` are now served by the bulk engine (`docs/volume-crypto-engine.md`) and no longer need porting to the per-block facade. Dislocker's crypto back end
(own `ssl_bindings.h` over `AES_KEY`/`AES_cbc_encrypt`/`SHA256`; upstream's OpenSSL back end re-keys an `EVP_CIPHER_CTX` for
every 16-byte ECB call and would be far too slow for dislocker's XTS/CCM emulation) come after those.

Suggested order: mechanical zeroize files, `scrypt`/`eme`/`siv`/`cryfs_block_cipher`, `fv_crypto`, `luks_header` and the
hash/PBKDF2 parts of `cipher_shim` (their block-cipher side is covered by the engine), `single_file_crypto`,
session/containers, JNI/FFI, dislocker, then
the clean-up: delete the mbedTLS `FetchContent`, `mbedcrypto` link lines and `target_compile_options(mbedcrypto ...)`, the
`libmbedtls-dev` CI installs, `check_native_pins.py` / `NOTICE.md` entries (keep the one for the copy bundled in nextlib),
the oracle half of `ve_crypto_test`, and move `bl_expand_test`'s fixtures onto `ve_crypto`.

## Running the tests by hand

    # BoringSSL only (the permanent configuration)
    g++ -std=c++20 -O2 -I. -I$BSSL/include crypto/test/ve_crypto_test.cpp crypto/ve_crypto.cpp \
        $BSSL_BUILD/libdecrepit.a $BSSL_BUILD/libcrypto.a -lpthread -o ve_crypto_test && ./ve_crypto_test
    # with the transitional mbedTLS oracle and throughput comparison
    g++ ... -DVE_WITH_MBEDTLS_ORACLE -I$MBEDTLS/include ... $MBEDTLS/library/libmbedcrypto.a ... && ./ve_crypto_test --bench

Regenerate the vectors with `python3 crypto/test/gen_ve_crypto_kat.py > crypto/test/ve_crypto_kat.inc`
(needs `cryptography`; the script asserts a few published vectors before emitting anything).
