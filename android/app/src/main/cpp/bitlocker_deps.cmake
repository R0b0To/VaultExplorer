# ─────────────────────────────────────────────────────────────────────────
# BitLocker support: Dislocker (https://github.com/Aorimn/dislocker)
#
# Unlike the previous libbde (libyal) backend, dislocker supports both
# read AND write (decrypt + re-encrypt) via its dislock()/enlock() API.
#
# The upstream sources are fetched via FetchContent, then the app's own
# patched files (android/app/src/main/cpp/dislocker/) are copied on top
# to add the virtual I/O backend -- see virtual_io.h for the design.
# ─────────────────────────────────────────────────────────────────────────

FetchContent_Declare(
    dislocker_upstream
    GIT_REPOSITORY https://github.com/Aorimn/dislocker.git
    GIT_TAG        21ef6e58deb400502121e80fc0dfc7d9974e364f # v0.7.4
)
FetchContent_GetProperties(dislocker_upstream)
if(NOT dislocker_upstream_POPULATED)
    FetchContent_Populate(dislocker_upstream)
endif()

set(DISLOCKER_SRC ${dislocker_upstream_SOURCE_DIR}/src)
set(DISLOCKER_INC ${dislocker_upstream_SOURCE_DIR}/include)
set(DISLOCKER_PATCHES ${CMAKE_CURRENT_SOURCE_DIR}/dislocker)

# ── Overlay our patched files onto the fetched source tree ──────────────
# These are the files from the user's virtual_io patch set. They modify
# existing dislocker files (to route I/O through dis_virtual_io_t) and
# add one new source file (virtual_io.c). Using file(COPY) during
# configure means the patched versions are what actually get compiled.
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
    ${DISLOCKER_PATCHES}/common.c
    ${DISLOCKER_PATCHES}/config.c
    ${DISLOCKER_PATCHES}/dislocker.c
    ${DISLOCKER_PATCHES}/sectors.c
    ${DISLOCKER_PATCHES}/virtual_io.c
    ${DISLOCKER_PATCHES}/encoding.c
    ${DISLOCKER_PATCHES}/vmk_export.c
    ${DISLOCKER_PATCHES}/common.h
    ${DISLOCKER_PATCHES}/config.h
    ${DISLOCKER_PATCHES}/config.priv.h
    ${DISLOCKER_PATCHES}/virtual_io.h
    ${DISLOCKER_PATCHES}/vmk_export.h
    ${DISLOCKER_PATCHES}/backend/dis_accel.h
)
file(COPY ${DISLOCKER_PATCHES}/common.c    DESTINATION ${DISLOCKER_SRC})
file(COPY ${DISLOCKER_PATCHES}/config.c    DESTINATION ${DISLOCKER_SRC})
file(COPY ${DISLOCKER_PATCHES}/dislocker.c DESTINATION ${DISLOCKER_SRC})
file(COPY ${DISLOCKER_PATCHES}/sectors.c   DESTINATION ${DISLOCKER_SRC}/inouts)
file(COPY ${DISLOCKER_PATCHES}/virtual_io.c DESTINATION ${DISLOCKER_SRC})
file(COPY ${DISLOCKER_PATCHES}/encoding.c  DESTINATION ${DISLOCKER_SRC}/ntfs)
# App-only addition (not a patch of an upstream file): lets bitlocker_backend.cpp
# read the unlocked VMK -- see vmk_export.h.
file(COPY ${DISLOCKER_PATCHES}/vmk_export.c DESTINATION ${DISLOCKER_SRC})

# Headers go into the include tree so #include "dislocker/..." resolves.
file(COPY ${DISLOCKER_PATCHES}/common.h      DESTINATION ${DISLOCKER_INC}/dislocker)
file(COPY ${DISLOCKER_PATCHES}/config.h      DESTINATION ${DISLOCKER_INC}/dislocker)
file(COPY ${DISLOCKER_PATCHES}/config.priv.h DESTINATION ${DISLOCKER_INC}/dislocker)
file(COPY ${DISLOCKER_PATCHES}/virtual_io.h  DESTINATION ${DISLOCKER_INC}/dislocker)
file(COPY ${DISLOCKER_PATCHES}/vmk_export.h  DESTINATION ${DISLOCKER_INC}/dislocker)

# ── Patch metadata.c to support negative virtual fds ─────────────────────
file(READ ${DISLOCKER_SRC}/metadata/metadata.c METADATA_C)
string(REPLACE "fd < 0" "fd == -1" METADATA_C "${METADATA_C}")
string(REPLACE "volume_fd < 0" "volume_fd == -1" METADATA_C "${METADATA_C}")
file(WRITE ${DISLOCKER_SRC}/metadata/metadata.c "${METADATA_C}")

# ── Patch xstd/xstdio.c: dis_stdio_end() must not close stdout/stderr ────
# dis_initialize() points every log level at stdout (no log file is set) and dis_destroy() ends with
# dis_stdio_end(), which upstream implements as fclose(fds[L_CRITICAL]) -- i.e. it closed the *process's*
# stdout after every unlock attempt, successful or not. That is harmless where nobody prints to stdout
# afterwards (Android), but on Windows the next write to the closed stream (the next unlock attempt's own
# log lines) hits the CRT's invalid-parameter handler and kills the process. Only close a log *file*
# dislocker opened itself. The edit is idempotent (the fetched tree is reused across configures) and
# fails the configure loudly if the pinned upstream text ever changes, rather than silently not applying.
file(READ ${DISLOCKER_SRC}/xstd/xstdio.c XSTDIO_C)
if(NOT XSTDIO_C MATCHES "VaultExplorer: never fclose")
    set(XSTDIO_END_OLD "\tif(verbosity > L_QUIET)\n\t\tfclose(fds[L_CRITICAL]);")
    set(XSTDIO_END_NEW "\t/* VaultExplorer: never fclose() the process's stdout/stderr (see bitlocker_deps.cmake) */\n\tif(verbosity > L_QUIET && fds[L_CRITICAL] != NULL &&\n\t   fds[L_CRITICAL] != stdout && fds[L_CRITICAL] != stderr)\n\t\tfclose(fds[L_CRITICAL]);")
    string(FIND "${XSTDIO_C}" "${XSTDIO_END_OLD}" XSTDIO_END_POS)
    if(XSTDIO_END_POS EQUAL -1)
        message(FATAL_ERROR "bitlocker_deps.cmake: dis_stdio_end() in the fetched dislocker no longer matches the "
                            "text this patch expects (xstd/xstdio.c) -- update the patch for the new upstream source.")
    endif()
    string(REPLACE "${XSTDIO_END_OLD}" "${XSTDIO_END_NEW}" XSTDIO_C "${XSTDIO_C}")
    file(WRITE ${DISLOCKER_SRC}/xstd/xstdio.c "${XSTDIO_C}")
endif()

# ── Patch dislocker XTS path to use VaultExplorer's bulk xtsengine ───────
# Replaces dislocker's per-block AES-ECB XTS loop (aes-xts.c) with xtsengine
# (AES-NI / VAES / ARMv8 Crypto) via dis_accel.h. Kept idempotent and loudly
# failing on upstream mismatch, matching the xstdio.c patch above.
file(READ ${DISLOCKER_INC}/dislocker/encryption/encommon.priv.h ENCOMMON_PRIV_H)
if(NOT ENCOMMON_PRIV_H MATCHES "ve_xts_key")
    set(ENCOMMON_PRIV_OLD "\tAES_CONTEXT TWEAK_D_ctx; /* useless, never used */\n};")
    set(ENCOMMON_PRIV_NEW "\tAES_CONTEXT TWEAK_D_ctx; /* useless, never used */\n#ifdef VE_DISLOCKER_XTS_ENGINE\n\tvoid* ve_xts_key;\n#endif\n};")
    string(FIND "${ENCOMMON_PRIV_H}" "${ENCOMMON_PRIV_OLD}" ENCOMMON_PRIV_POS)
    if(ENCOMMON_PRIV_POS EQUAL -1)
        message(FATAL_ERROR "bitlocker_deps.cmake: struct _aes_contexts in encommon.priv.h no longer matches expected text.")
    endif()
    string(REPLACE "${ENCOMMON_PRIV_OLD}" "${ENCOMMON_PRIV_NEW}" ENCOMMON_PRIV_H "${ENCOMMON_PRIV_H}")
    file(WRITE ${DISLOCKER_INC}/dislocker/encryption/encommon.priv.h "${ENCOMMON_PRIV_H}")
endif()

file(READ ${DISLOCKER_SRC}/encryption/encommon.c ENCOMMON_C)
if(NOT ENCOMMON_C MATCHES "ve_dis_xts_create")
    set(ENCOMMON_INC_OLD "#include \"ssl_bindings.h\"")
    set(ENCOMMON_INC_NEW "#include \"ssl_bindings.h\"\n#ifdef VE_DISLOCKER_XTS_ENGINE\n#include \"dis_accel.h\"\n#endif")
    set(ENCOMMON_X128_OLD "\t\tcase AES_XTS_128:\n\t\t\tAES_SETENC_KEY(&crypt->ctx.FVEK_E_ctx, fvekey, 128);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.FVEK_D_ctx, fvekey, 128);\n\t\t\tAES_SETENC_KEY(&crypt->ctx.TWEAK_E_ctx, fvekey + 0x10, 128);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.TWEAK_D_ctx, fvekey + 0x10, 128);\n\t\t\treturn DIS_RET_SUCCESS;")
    set(ENCOMMON_X128_NEW "\t\tcase AES_XTS_128:\n\t\t\tAES_SETENC_KEY(&crypt->ctx.FVEK_E_ctx, fvekey, 128);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.FVEK_D_ctx, fvekey, 128);\n\t\t\tAES_SETENC_KEY(&crypt->ctx.TWEAK_E_ctx, fvekey + 0x10, 128);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.TWEAK_D_ctx, fvekey + 0x10, 128);\n#ifdef VE_DISLOCKER_XTS_ENGINE\n\t\t\tif (crypt->ctx.ve_xts_key) ve_dis_xts_free(crypt->ctx.ve_xts_key);\n\t\t\tcrypt->ctx.ve_xts_key = ve_dis_xts_create(fvekey, 32);\n#endif\n\t\t\treturn DIS_RET_SUCCESS;")
    set(ENCOMMON_X256_OLD "\t\tcase AES_XTS_256:\n\t\t\tAES_SETENC_KEY(&crypt->ctx.FVEK_E_ctx, fvekey, 256);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.FVEK_D_ctx, fvekey, 256);\n\t\t\tAES_SETENC_KEY(&crypt->ctx.TWEAK_E_ctx, fvekey + 0x20, 256);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.TWEAK_D_ctx, fvekey + 0x20, 256);\n\t\t\treturn DIS_RET_SUCCESS;")
    set(ENCOMMON_X256_NEW "\t\tcase AES_XTS_256:\n\t\t\tAES_SETENC_KEY(&crypt->ctx.FVEK_E_ctx, fvekey, 256);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.FVEK_D_ctx, fvekey, 256);\n\t\t\tAES_SETENC_KEY(&crypt->ctx.TWEAK_E_ctx, fvekey + 0x20, 256);\n\t\t\tAES_SETDEC_KEY(&crypt->ctx.TWEAK_D_ctx, fvekey + 0x20, 256);\n#ifdef VE_DISLOCKER_XTS_ENGINE\n\t\t\tif (crypt->ctx.ve_xts_key) ve_dis_xts_free(crypt->ctx.ve_xts_key);\n\t\t\tcrypt->ctx.ve_xts_key = ve_dis_xts_create(fvekey, 64);\n#endif\n\t\t\treturn DIS_RET_SUCCESS;")
    set(ENCOMMON_FREE_OLD "\tAES_FREE(&crypt->ctx.TWEAK_E_ctx);\n\tdis_free(crypt);")
    set(ENCOMMON_FREE_NEW "\tAES_FREE(&crypt->ctx.TWEAK_E_ctx);\n#ifdef VE_DISLOCKER_XTS_ENGINE\n\tif (crypt->ctx.ve_xts_key) {\n\t\tve_dis_xts_free(crypt->ctx.ve_xts_key);\n\t\tcrypt->ctx.ve_xts_key = NULL;\n\t}\n#endif\n\tdis_free(crypt);")
    foreach(PAIR "ENCOMMON_INC" "ENCOMMON_X128" "ENCOMMON_X256" "ENCOMMON_FREE")
        string(FIND "${ENCOMMON_C}" "${${PAIR}_OLD}" _POS)
        if(_POS EQUAL -1)
            message(FATAL_ERROR "bitlocker_deps.cmake: encommon.c no longer matches expected text for ${PAIR}.")
        endif()
        string(REPLACE "${${PAIR}_OLD}" "${${PAIR}_NEW}" ENCOMMON_C "${ENCOMMON_C}")
    endforeach()
    file(WRITE ${DISLOCKER_SRC}/encryption/encommon.c "${ENCOMMON_C}")
endif()

file(READ ${DISLOCKER_SRC}/encryption/decrypt.c DECRYPT_C)
if(NOT DECRYPT_C MATCHES "ve_dis_xts_crypt_with_tweak")
    set(DEC_INC_OLD "#include \"dislocker/encryption/encommon.priv.h\"")
    set(DEC_INC_NEW "#include \"dislocker/encryption/encommon.priv.h\"\n#ifdef VE_DISLOCKER_XTS_ENGINE\n#include \"dis_accel.h\"\n#endif")
    set(DEC_XTS_OLD "\tAES_XTS(\n\t\t&ctx->FVEK_D_ctx,\n\t\t&ctx->TWEAK_E_ctx,\n\t\tAES_DECRYPT,\n\t\tsector_size,\n\t\tiv.multi,\n\t\tsector,\n\t\tbuffer\n\t);")
    set(DEC_XTS_NEW "#ifdef VE_DISLOCKER_XTS_ENGINE\n\tif (ctx->ve_xts_key &&\n\t    ve_dis_xts_crypt_with_tweak(ctx->ve_xts_key, 0, iv.multi, sector_size, sector, buffer))\n\t\treturn;\n#endif\n\tAES_XTS(\n\t\t&ctx->FVEK_D_ctx,\n\t\t&ctx->TWEAK_E_ctx,\n\t\tAES_DECRYPT,\n\t\tsector_size,\n\t\tiv.multi,\n\t\tsector,\n\t\tbuffer\n\t);")
    foreach(PAIR "DEC_INC" "DEC_XTS")
        string(FIND "${DECRYPT_C}" "${${PAIR}_OLD}" _POS)
        if(_POS EQUAL -1)
            message(FATAL_ERROR "bitlocker_deps.cmake: decrypt.c no longer matches expected text for ${PAIR}.")
        endif()
        string(REPLACE "${${PAIR}_OLD}" "${${PAIR}_NEW}" DECRYPT_C "${DECRYPT_C}")
    endforeach()
    file(WRITE ${DISLOCKER_SRC}/encryption/decrypt.c "${DECRYPT_C}")
endif()

file(READ ${DISLOCKER_SRC}/encryption/encrypt.c ENCRYPT_C)
if(NOT ENCRYPT_C MATCHES "ve_dis_xts_crypt_with_tweak")
    set(ENC_INC_OLD "#include \"dislocker/encryption/encommon.priv.h\"")
    set(ENC_INC_NEW "#include \"dislocker/encryption/encommon.priv.h\"\n#ifdef VE_DISLOCKER_XTS_ENGINE\n#include \"dis_accel.h\"\n#endif")
    set(ENC_XTS_OLD "\tAES_XTS(\n\t\t&ctx->FVEK_E_ctx,\n\t\t&ctx->TWEAK_E_ctx,\n\t\tAES_ENCRYPT,\n\t\tsector_size,\n\t\tiv.multi,\n\t\tsector,\n\t\tbuffer\n\t);")
    set(ENC_XTS_NEW "#ifdef VE_DISLOCKER_XTS_ENGINE\n\tif (ctx->ve_xts_key &&\n\t    ve_dis_xts_crypt_with_tweak(ctx->ve_xts_key, 1, iv.multi, sector_size, sector, buffer))\n\t\treturn;\n#endif\n\tAES_XTS(\n\t\t&ctx->FVEK_E_ctx,\n\t\t&ctx->TWEAK_E_ctx,\n\t\tAES_ENCRYPT,\n\t\tsector_size,\n\t\tiv.multi,\n\t\tsector,\n\t\tbuffer\n\t);")
    foreach(PAIR "ENC_INC" "ENC_XTS")
        string(FIND "${ENCRYPT_C}" "${${PAIR}_OLD}" _POS)
        if(_POS EQUAL -1)
            message(FATAL_ERROR "bitlocker_deps.cmake: encrypt.c no longer matches expected text for ${PAIR}.")
        endif()
        string(REPLACE "${${PAIR}_OLD}" "${${PAIR}_NEW}" ENCRYPT_C "${ENCRYPT_C}")
    endforeach()
    file(WRITE ${DISLOCKER_SRC}/encryption/encrypt.c "${ENCRYPT_C}")
endif()

# ── Library sources (no CLI tools, no FUSE, no Ruby) ────────────────────
set(DISLOCKER_LIB_SOURCES
    ${DISLOCKER_SRC}/dislocker.c
    ${DISLOCKER_SRC}/common.c
    ${DISLOCKER_SRC}/config.c
    ${DISLOCKER_SRC}/virtual_io.c
    ${DISLOCKER_SRC}/vmk_export.c
    ${DISLOCKER_SRC}/xstd/xstdio.c
    ${DISLOCKER_SRC}/xstd/xstdlib.c
    ${DISLOCKER_SRC}/metadata/datums.c
    ${DISLOCKER_SRC}/metadata/metadata.c
    ${DISLOCKER_SRC}/metadata/vmk.c
    ${DISLOCKER_SRC}/metadata/fvek.c
    ${DISLOCKER_SRC}/metadata/extended_info.c
    ${DISLOCKER_SRC}/metadata/guid.c
    ${DISLOCKER_SRC}/metadata/print_metadata.c
    ${DISLOCKER_SRC}/accesses/stretch_key.c
    ${DISLOCKER_SRC}/accesses/accesses.c
    ${DISLOCKER_SRC}/accesses/rp/recovery_password.c
    ${DISLOCKER_SRC}/accesses/user_pass/user_pass.c
    ${DISLOCKER_SRC}/accesses/bek/bekfile.c
    ${DISLOCKER_SRC}/encryption/encommon.c
    ${DISLOCKER_SRC}/encryption/decrypt.c
    ${DISLOCKER_SRC}/encryption/encrypt.c
    ${DISLOCKER_SRC}/encryption/diffuser.c
    ${DISLOCKER_SRC}/encryption/crc32.c
    ${DISLOCKER_SRC}/encryption/aes-xts.c
    ${DISLOCKER_SRC}/ntfs/clock.c
    ${DISLOCKER_SRC}/ntfs/encoding.c
    ${DISLOCKER_SRC}/inouts/inouts.c
    ${DISLOCKER_SRC}/inouts/prepare.c
    ${DISLOCKER_SRC}/inouts/sectors.c
)

add_library(dislocker_lib STATIC ${DISLOCKER_LIB_SOURCES})

target_include_directories(dislocker_lib PUBLIC
    ${DISLOCKER_INC}
    # v0.7.4 moved ssl_bindings.h into a per-backend dir and changed the includes
    # (stretch_key.h, encommon.priv.h, aes-xts.c) to a bare #include "ssl_bindings.h".
    # Upstream adds this dir via its dislocker_crypto_backend INTERFACE target, which
    # we bypass by not using upstream's CMakeLists -- so add it ourselves.
    # The back end is our own (dislocker/backend/ssl_bindings.h, over BoringSSL's AES_KEY / AES_encrypt /
    # SHA256), not upstream's mbedtls or openssl one: upstream's OpenSSL back end re-keys an EVP context for every
    # 16-byte block, which dislocker's XTS / CCM / diffuser emulation calls constantly.
    ${DISLOCKER_PATCHES}/backend
    # So the patched ntfs/encoding.c can #include "crypto/utf16le_password.h" --
    # the same header crypto/single_file_crypto.cpp uses, for the shared
    # UTF-8 -> UTF-16LE password conversion. Verified against the real
    # fetched dislocker_upstream headers before this was added; see
    # crypto/test/utf16le_password_test.cpp for the regression coverage.
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(dislocker_lib PRIVATE
    PROGNAME="dislocker"
    AUTHOR="Romain_Coltel"
    VERSION="master-vaultexplorer"
    _FILE_OFFSET_BITS=64
    _GNU_SOURCE
    __LINUX
    __OS="Android"
    __ARCH="aarch64"
    __ARCH_X86_64
    # Disable core dump restriction (we're in an Android app, not a
    # security-sensitive standalone tool)
    __DIS_CORE_DUMPS
    VE_DISLOCKER_XTS_ENGINE
    crc32=dis_crc32
)

# Suppress warnings in upstream C code that we don't want to fix
target_compile_options(dislocker_lib PRIVATE
    -Wno-sign-conversion
    -Wno-conversion
    -Wno-pointer-sign
    -Wno-unused-parameter
    -Wno-missing-field-initializers
    -Wno-format
)

target_link_libraries(dislocker_lib PRIVATE crypto)   # BoringSSL (AES, SHA-256, OPENSSL_cleanse)
if(WIN32)
    # O_LARGEFILE is a no-op there (file offsets are already 64-bit); termios / ioctl / select headers are
    # satisfied by the stand-ins in ffi/compat_win (its password-prompt helpers are never called by the engine).
    target_compile_definitions(dislocker_lib PRIVATE O_LARGEFILE=0 O_NONBLOCK=0)
    target_compile_options(dislocker_lib PRIVATE
            "$<$<COMPILE_LANGUAGE:C>:SHELL:-include ${CMAKE_CURRENT_SOURCE_DIR}/ffi/compat/ve_win_types.h>")
    target_include_directories(dislocker_lib BEFORE PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/ffi/compat_win)
endif()

# Public include path for consumers (bitlocker_backend.cpp)
set(DISLOCKER_INCLUDE_DIRS
    ${DISLOCKER_INC}
    CACHE INTERNAL "dislocker public include dirs"
)