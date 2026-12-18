/* -*- coding: utf-8 -*- */
/* -*- mode: c -*- */
/*
 * C bridge allowing the patched dislocker C sources to call VaultExplorer's
 * bulk AES-XTS engine (crypto/xts_engine.cpp) and shared ThreadPool
 * (io/virtual_block_device.cpp) without pulling C++ headers into C.
 */
#ifndef VE_DIS_ACCEL_H
#define VE_DIS_ACCEL_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Returns an opaque AesXtsKey handle for 32-byte (XTS-128) or 64-byte (XTS-256)
 * key material (data key || tweak key), or NULL on failure. */
void* ve_dis_xts_create(const uint8_t* key_material, size_t key_len);

/* Wipes and frees a handle returned by ve_dis_xts_create(). Safe on NULL. */
void ve_dis_xts_free(void* handle);

/* Encrypts (encrypt != 0) or decrypts (encrypt == 0) `n_units` consecutive
 * data units of `unit_bytes` bytes each, starting at 64-bit tweak `first_unit`.
 * Returns 1 on success, 0 on failure. */
int ve_dis_xts_crypt_range(const void* handle, int encrypt, uint64_t first_unit,
                           size_t n_units, size_t unit_bytes,
                           const uint8_t* in, uint8_t* out);

/* Encrypts/decrypts one data unit with an explicit 16-byte little-endian tweak.
 * Returns 1 on success, 0 on failure. */
int ve_dis_xts_crypt_with_tweak(const void* handle, int encrypt,
                                const uint8_t tweak[16], size_t unit_bytes,
                                const uint8_t* in, uint8_t* out);

/* Runs fn(begin, end, ctx) over [0, count) split into contiguous chunks on the
 * shared engine ThreadPool (or inline when count < 2 * min_per_chunk). */
void ve_dis_parallel_for(size_t count, size_t min_per_chunk,
                         void (*fn)(size_t begin, size_t end, void* ctx),
                         void* ctx);

#ifdef __cplusplus
}
#endif

#endif /* VE_DIS_ACCEL_H */
