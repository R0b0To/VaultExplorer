/* -*- coding: utf-8 -*- */
/* -*- mode: c -*- */
/*
 * Crypto back end for the fetched dislocker sources (replaces upstream's encryption/mbedtls/ssl_bindings.h and
 * encryption/openssl/ssl_bindings.h), written against BoringSSL's low-level AES_KEY API.
 *
 * Why not upstream's OpenSSL back end: it re-keys an EVP_CIPHER_CTX for every AES call, and dislocker's XTS / CCM /
 * elephant-diffuser emulation makes one 16-byte ECB call per block, which would be far too slow. Here an AES context
 * is a plain AES_KEY (the key schedule is built once, in AES_SETENC_KEY / AES_SETDEC_KEY) and an ECB call is
 * AES_encrypt / AES_decrypt, i.e. AES-NI / ARMv8 crypto instructions when the CPU has them.
 *
 * dislocker includes this file as a bare "ssl_bindings.h"; bitlocker_deps.cmake puts this directory on the include
 * path instead of upstream's per-back-end one.
 */
#ifndef SSL_BINDINGS_H
#define SSL_BINDINGS_H

#include <stddef.h>
#include <stdint.h>

#include <openssl/aes.h>   /* AES_KEY, AES_set_*_key, AES_encrypt/decrypt, AES_cbc_encrypt, AES_ENCRYPT/AES_DECRYPT */
#include <openssl/mem.h>   /* OPENSSL_cleanse */
#include <openssl/sha.h>   /* SHA256(input, len, output): the same signature dislocker calls (in-place use is fine) */

/* Contexts and key schedules. Both return 0 on success, like the mbedTLS calls they replace. */
#define AES_CONTEXT                     AES_KEY
#define AES_SETENC_KEY(ctx, key, size)  AES_set_encrypt_key(key, (unsigned)(size), ctx)
#define AES_SETDEC_KEY(ctx, key, size)  AES_set_decrypt_key(key, (unsigned)(size), ctx)
#define AES_FREE(ctx)                   OPENSSL_cleanse((ctx), sizeof(*(ctx)))

/* One 16-byte block; `mode` is AES_ENCRYPT or AES_DECRYPT and the context must have been keyed for that direction. */
static inline int dis_aes_ecb(const AES_KEY *ctx, int mode, const unsigned char *in, unsigned char *out)
{
	if (mode == AES_ENCRYPT)
		AES_encrypt(in, out, ctx);
	else
		AES_decrypt(in, out, ctx);
	return 0;
}
#define AES_ECB_ENC(ctx, mode, in, out) dis_aes_ecb(ctx, mode, in, out)

/* CBC over `size` bytes (a multiple of 16); `iv` is updated in place, as with mbedtls_aes_crypt_cbc. */
static inline int dis_aes_cbc(const AES_KEY *ctx, int mode, size_t size, unsigned char iv[16],
                              const unsigned char *in, unsigned char *out)
{
	AES_cbc_encrypt(in, out, size, ctx, iv, mode == AES_ENCRYPT ? 1 : 0);
	return 0;
}
#define AES_CBC(ctx, mode, size, iv, in, out) dis_aes_cbc(ctx, mode, size, iv, in, out)

#include "dislocker/encryption/aes-xts.h"
/* Neither BoringSSL nor the AES_KEY API has an XEX / XTS mode: use dislocker's own (aes-xts.c), built on AES_ECB_ENC. */
#define AES_XEX(ctx1, ctx2, mode, size, iv, in, out) dis_aes_crypt_xex(ctx1, ctx2, mode, size, iv, in, out)
#define AES_XTS(ctx1, ctx2, mode, size, iv, in, out) dis_aes_crypt_xts(ctx1, ctx2, mode, size, iv, in, out)

#endif /* SSL_BINDINGS_H */
