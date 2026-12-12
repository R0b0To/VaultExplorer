# Volume cipher engine

The hot path of every mounted VeraCrypt / LUKS volume is the sector cipher. This document describes the engine that
runs it, why it is shaped the way it is, how it is tested and what is still to do.

## The problem it solves

Before: each 512-byte sector was decrypted one 16-byte block at a time through a generic block-cipher interface
(`blockCipherEncryptBlock`). An AES round is a dependent chain, so one block at a time leaves the CPU's AES units mostly
idle. On x86 that was BoringSSL's `AES_encrypt` per block (~0.5-0.7 GB/s); on arm64 a hand-written NEON loop, also one
block at a time. Keeping 8-16 independent blocks in flight (XTS blocks are independent) is the difference.

## Design

* **Range API** (`crypto/xts_engine.h`): `crypt(key, enc, firstUnit, nUnits, unitBytes, in, out)`, `cryptStrided` (LUKS
  numbers 4096-byte sectors in 512-byte units, so the tweak advances by 8) and `cryptWithTweak` (explicit 16-byte tweak).
  `in` may equal `out`; thread-safe on a shared key.
* **Kernels**, chosen at run time by CPU features (`xtsengine::activeKernel()`):

  | kernel | needs | blocks in flight |
  |---|---|---|
  | `AesNi` | AES-NI, SSE4.1 | 8 |
  | `Vaes256` | VAES, VPCLMULQDQ, AVX2 (Intel client from Alder Lake, AMD Zen 3+, Intel server from Ice Lake) | 12 |
  | `Vaes512` | the above + AVX-512 F/BW/VL, chosen automatically on AMD only (Intel's AVX-512 frequency behaviour varies) | 16 |
  | `ArmV8` | AArch64 AES instructions (`AT_HWCAP`, Apple, Windows on ARM) | 8 |
  | `Portable` | anything | 1 (BoringSSL `AES_encrypt`) |

  The SIMD kernels are intrinsics with per-function `target` attributes: no compiler flags, no assembler (NASM / GAS),
  and the binary still starts on CPUs without the extension. The three x86 kernels are one macro-parameterised template
  (`xts_x86_vec_kernel.inc`), so a fix lands in all of them.
* **Own key expansion**, table-free (`aeskeygenassist` on x86, `AESE` with a zero key on ARM), so no key-dependent memory
  access, and no dependence on BoringSSL's internal `AES_KEY` layout (the old arm64 path read that layout directly).
* **Tweaks of eight units are encrypted together** and each unit's tweak chain stays in registers; the next group's tweaks are
  computed while the current group's AES rounds run. Decrypt and encrypt use the same structure.
* **Cascades run layer by layer over 16 KiB tiles** (`crypto/cascade.cpp`): every layer is applied to a tile before the next
  tile, so the data stays in L1/L2 instead of streaming through memory once per layer. Non-AES layers still use the generic
  one-block-at-a-time path (see "Next").
* **Threading**: `io/parallel_range.h` hands each pool thread one contiguous range. With the engine, 128 KiB is ~20 us of work
  (about the cost of waking a pool thread), so engine-backed volumes only split at >= 1024 units (512 KiB); volumes on the
  per-block path keep the old 256-unit threshold.

Callers: `cascadeEncryptSectors` / `cascadeDecryptSectors` (VeraCrypt), `luksCipherCrypt` (AES-XTS) and
`luksCryptUnits`, used by `virtual_block_device.cpp`, `ntfs_backend.cpp`, `single_file_crypto.cpp`, volume creation / expansion
fills (`container_create*.cpp`, `vc_free_space_fill.h`) and `vc_outer_reader.h`. The per-sector `cascadeEncryptSector` /
`cascadeDecryptSector` remain as one-sector wrappers.

## Measured (x86-64 Xeon with VAES + AVX-512, one thread, 256 KiB working set; +-20 %)

| AES-256-XTS, 512-byte units | MB/s |
|---|---|
| previous per-block path | ~700 |
| `Portable` kernel | ~650 |
| `AesNi` | 4,200-5,000 |
| `Vaes256` | 5,200-7,100 |
| `Vaes512` | 6,200-9,900 |

Whole cascade through `cascadeDecryptSectors`: AES 731 -> 6,115 MB/s (8.4x). **Every cascade containing Serpent, Twofish,
Camellia or Kuznyechik is unchanged (33-167 MB/s)**: those layers dominate. For scale, VeraCrypt's own SSE2 Serpent measures
~275-310 MB/s against ~100 MB/s portable C on the same core.

Not measured: any ARM hardware (the NEON kernel is verified for correctness under qemu, not for speed), cold-cache and
multi-thread scaling on a phone, end-to-end read throughput. Profile `cascadeDecryptSectors` against `physicalRead` on a
mid-range phone before deciding what to do next: if storage or SAF dominates, a faster cipher buys less than the table suggests.

## Verification

* `xts_engine_test`: the OpenSSL-generated XTS vectors, plus a differential run against `vecrypto::AesXts` (itself
  checked against those vectors) for random keys (AES-128/256), unit sizes 16..4096, counts 1..64, unit numbers that wrap
  past 2^64, strides 1/2/3/8/2^32+1/huge, in place and out of place, unaligned buffers with guard bytes, 8 threads on one
  key, and a key without a hardware schedule (routed to the portable kernel). Runs every kernel the CPU supports.
* `cascade_range_test`: all 15 cascade ids against a verbatim copy of the original per-sector algorithm (ids x kernels x
  counts x in-place/out-of-place x the per-sector wrappers), a context re-keyed repeatedly across ids, and LUKS XTS (AES-128/256,
  Serpent, Twofish, Camellia, Kuznyechik; plain64 and plain incl. runs straddling 2^32; 512..4096-byte sectors).
* `parallel_range_test`: the chunking arithmetic with 1..64 simulated threads, plus exception propagation.
* Mutation checks: 21 deliberate bugs in the kernels, key expansion, cascade ordering, LUKS stride and 32-bit guard were each caught
  (one escape - a stale engine key surviving re-keying - exposed a missing test, now `testContextReuse`).
* ASan + UBSan + leak check, and TSan on the multi-thread test: clean. AArch64 kernel: the engine tests under `qemu-aarch64 -cpu max`.

## Next

1. **Serpent / Twofish / Camellia / Kuznyechik kernels** (the cascades above). x86: VeraCrypt's own SSE2 Serpent and its
   Camellia-AES-NI / Twofish x64 assembly are in the tree but disabled (`CRYPTOPP_DISABLE_ASM`) - candidates to enable behind the
   same run-time dispatch. arm64: nothing exists upstream; bitsliced Serpent maps well to NEON, Camellia can reuse `AESE` for its
   S-box.
2. On-device measurement (arm64 big and little cores, armeabi-v7a, which uses the portable kernel today).
3. Unlock latency is a separate cost centre (PBKDF2 / Argon2 over several PRF candidates, already spread over the thread pool);
   see `docs/boringssl-migration.md`.
