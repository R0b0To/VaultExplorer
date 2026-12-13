# ─────────────────────────────────────────────────────────────────────────
# Archive engine: libarchive (https://github.com/libarchive/libarchive)
#
# Powers the native ZIP/RAR4/RAR5/7-Zip/TAR archive browser (see
# archive/archive_engine.h) that replaces the pure-Dart `archive` package.
# ─────────────────────────────────────────────────────────────────────────

# ── bzip2 ───────────────────────────────────────────────────────────────
FetchContent_Declare(
    bzip2_upstream
    GIT_REPOSITORY https://github.com/libarchive/bzip2.git
    GIT_TAG        bzip2-1.0.8
)
FetchContent_GetProperties(bzip2_upstream)
if(NOT bzip2_upstream_POPULATED)
    FetchContent_Populate(bzip2_upstream)
endif()

add_library(bz2_static STATIC
    ${bzip2_upstream_SOURCE_DIR}/blocksort.c
    ${bzip2_upstream_SOURCE_DIR}/huffman.c
    ${bzip2_upstream_SOURCE_DIR}/crctable.c
    ${bzip2_upstream_SOURCE_DIR}/randtable.c
    ${bzip2_upstream_SOURCE_DIR}/compress.c
    ${bzip2_upstream_SOURCE_DIR}/decompress.c
    ${bzip2_upstream_SOURCE_DIR}/bzlib.c
)
target_include_directories(bz2_static PUBLIC ${bzip2_upstream_SOURCE_DIR})
target_compile_definitions(bz2_static PRIVATE _FILE_OFFSET_BITS=64)
target_compile_options(bz2_static PRIVATE -Wno-unused-but-set-variable)

# ── xz / liblzma ──────────────────────────────────────────────────────
FetchContent_Declare(
    xz_upstream
    GIT_REPOSITORY https://github.com/tukaani-project/xz.git
    GIT_TAG        4ff438ec456af147cd881dc2e168c7d555ef5b51 # v5.8.5
)
set(BUILD_TESTING OFF CACHE BOOL "Disable xz tests" FORCE)
set(XZ_NLS OFF CACHE BOOL "Disable xz translations" FORCE)
set(XZ_DOC OFF CACHE BOOL "Disable xz documentation" FORCE)
set(XZ_TOOL_XZ OFF CACHE BOOL "Disable the xz CLI tool" FORCE)
set(XZ_TOOL_XZDEC OFF CACHE BOOL "Disable the xzdec CLI tool" FORCE)
set(XZ_TOOL_LZMADEC OFF CACHE BOOL "Disable the lzmadec CLI tool" FORCE)
set(XZ_TOOL_LZMAINFO OFF CACHE BOOL "Disable the lzmainfo CLI tool" FORCE)
set(XZ_TOOL_SCRIPTS OFF CACHE BOOL "Disable xz's helper scripts" FORCE)
FetchContent_MakeAvailable(xz_upstream)
if(TARGET liblzma)
    target_include_directories(liblzma INTERFACE $<BUILD_INTERFACE:${xz_upstream_SOURCE_DIR}/src/liblzma/api>)
endif()

# ── zstd ──────────────────────────────────────────────────────────────
FetchContent_Declare(
    zstd_upstream
    GIT_REPOSITORY https://github.com/facebook/zstd.git
    GIT_TAG        916e8e70b33317d469a41ee837e47317807815c8 # v1.6.0
    SOURCE_SUBDIR  build/cmake
)
set(ZSTD_BUILD_STATIC ON CACHE BOOL "" FORCE)
set(ZSTD_BUILD_SHARED OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_PROGRAMS OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_CONTRIB OFF CACHE BOOL "" FORCE)
set(ZSTD_MULTITHREAD_SUPPORT OFF CACHE BOOL "" FORCE)
set(ZSTD_LEGACY_SUPPORT OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_DICTBUILDER OFF CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(zstd_upstream)

# ── Pre-seed libarchive's own find_package() & check results ───────────

# 1. BZip2
set(BZIP2_FOUND TRUE CACHE BOOL "" FORCE)
set(BZIP2_INCLUDE_DIR ${bzip2_upstream_SOURCE_DIR} CACHE PATH "" FORCE)
set(BZIP2_LIBRARIES bz2_static CACHE STRING "" FORCE)
set(BZIP2_NEED_PREFIX FALSE CACHE BOOL "" FORCE)
set(HAVE_LIBBZ2 1 CACHE BOOL "" FORCE)
set(HAVE_BZLIB_H 1 CACHE BOOL "" FORCE)

# 2. LibLZMA (xz)
set(LIBLZMA_FOUND TRUE CACHE BOOL "" FORCE)
set(LibLZMA_FOUND TRUE CACHE BOOL "" FORCE)
set(LIBLZMA_INCLUDE_DIR ${xz_upstream_SOURCE_DIR}/src/liblzma/api CACHE PATH "" FORCE)
set(LIBLZMA_INCLUDE_DIRS ${xz_upstream_SOURCE_DIR}/src/liblzma/api CACHE PATH "" FORCE)
set(LIBLZMA_LIBRARY liblzma CACHE STRING "" FORCE)
set(LIBLZMA_LIBRARIES liblzma CACHE STRING "" FORCE)
set(LIBLZMA_HAS_AUTO_DECODER TRUE CACHE BOOL "" FORCE)
set(LIBLZMA_HAS_EASY_ENCODER TRUE CACHE BOOL "" FORCE)
set(LIBLZMA_HAS_LZMA_PRESET TRUE CACHE BOOL "" FORCE)
set(HAVE_LIBLZMA 1 CACHE BOOL "" FORCE)
set(HAVE_LZMA_H 1 CACHE BOOL "" FORCE)
set(HAVE_LZMA_AUTO_DECODER 1 CACHE BOOL "" FORCE)
set(HAVE_LZMA_EASY_ENCODER 1 CACHE BOOL "" FORCE)
set(HAVE_LZMA_LZMA_PRESET 1 CACHE BOOL "" FORCE)
set(HAVE_LZMA_STREAM_ENCODER_MT 1 CACHE BOOL "" FORCE)

# 3. ZSTD
set(ZSTD_FOUND TRUE CACHE BOOL "" FORCE)
set(ZSTD_INCLUDE_DIR ${zstd_upstream_SOURCE_DIR}/lib CACHE PATH "" FORCE)
set(ZSTD_LIBRARY libzstd_static CACHE STRING "" FORCE)
set(HAVE_ZSTD_H 1 CACHE BOOL "" FORCE)
set(HAVE_LIBZSTD 1 CACHE BOOL "" FORCE)
set(HAVE_ZSTD_compressStream 1 CACHE BOOL "" FORCE)
set(HAVE_ZSTD_minCLevel 1 CACHE BOOL "" FORCE)

# 4. OpenSSL / BoringSSL
set(OPENSSL_FOUND TRUE CACHE BOOL "" FORCE)
set(OpenSSL_FOUND TRUE CACHE BOOL "" FORCE)
set(OPENSSL_INCLUDE_DIR ${boringssl_SOURCE_DIR}/include CACHE PATH "" FORCE)
set(OPENSSL_CRYPTO_LIBRARY crypto CACHE STRING "" FORCE)
set(OPENSSL_CRYPTO_LIBRARIES crypto CACHE STRING "" FORCE)
set(OPENSSL_SSL_LIBRARY ssl CACHE STRING "" FORCE)
set(OPENSSL_LIBRARIES crypto CACHE STRING "" FORCE)
set(OPENSSL_VERSION "1.1.1" CACHE STRING "" FORCE)
set(HAVE_LIBCRYPTO 1 CACHE BOOL "" FORCE)
set(HAVE_OPENSSL_EVP_H 1 CACHE BOOL "" FORCE)
set(HAVE_OPENSSL_OPENSSLV_H 1 CACHE BOOL "" FORCE)
set(HAVE_PKCS5_PBKDF2_HMAC_SHA1 1 CACHE BOOL "" FORCE)

# 5. Pre-seed crypto algorithms so CHECK_CRYPTO skips TRY_COMPILE entirely
set(ARCHIVE_CRYPTO_MD5 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_MD5_OPENSSL 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA1 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA1_OPENSSL 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA256 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA256_OPENSSL 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA384 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA384_OPENSSL 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA512 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_SHA512_OPENSSL 1 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_RMD160 0 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_RMD160_OPENSSL 0 CACHE BOOL "" FORCE)
set(ARCHIVE_CRYPTO_RMD160_LIBMD 0 CACHE BOOL "" FORCE)

# 6. Disable libmd checks
set(LIBMD_FOUND FALSE CACHE BOOL "" FORCE)
set(LIBMD_LIBRARY "" CACHE STRING "" FORCE)

# ── libarchive itself ─────────────────────────────────────────────────
# libarchive's 7-Zip writer accepts a passphrase but never encrypts, and its
# reader refuses encrypted streams. This patch adds 7zAES (AES-256-CBC with
# 7-Zip's SHA-256 key derivation) to both. The script resets the fetched tree
# before applying, so re-configuring is safe, and fails configure if the patch
# stops applying (e.g. after a libarchive version bump).
#
# The patch file is declared a configure dependency: otherwise an incremental
# build (Ninja, as used by Gradle) never notices an edited patch, keeps the
# previously patched libarchive and links it against the newer engine code, so
# features added in the patch fail at runtime with "Undefined option".
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_LIST_DIR}/archive/patches/libarchive-7zip-encryption.patch"
    "${CMAKE_CURRENT_LIST_DIR}/archive/patches/apply_patch_once.cmake"
    "${CMAKE_CURRENT_LIST_DIR}/archive/patches/rar5_crypt_core.inc"
    "${CMAKE_CURRENT_LIST_DIR}/archive/patches/rar5_crypt_parse.inc")
# >>> libarchive stale-tree reset
# The patch step leaves libarchive/*.c modified in the fetched tree. When GIT_TAG changes, FetchContent's update
# step then runs `git checkout <new commit>`, and git refuses ("Your local changes ... would be overwritten") as soon
# as upstream touched one of the patched files -- configure dies in *-populate-gitupdate.cmake. Drop the old patch
# edits first; PATCH_COMMAND below re-applies the patch to the new sources.
if(DEFINED FETCHCONTENT_BASE_DIR)
    set(_ve_la_src "${FETCHCONTENT_BASE_DIR}/libarchive_upstream-src")
else()
    set(_ve_la_src "${CMAKE_BINARY_DIR}/_deps/libarchive_upstream-src")
endif()
if(EXISTS "${_ve_la_src}/.git")
    find_program(GIT_EXECUTABLE git)
    if(GIT_EXECUTABLE)
        execute_process(COMMAND "${GIT_EXECUTABLE}" checkout -- libarchive
                        WORKING_DIRECTORY "${_ve_la_src}"
                        OUTPUT_QUIET ERROR_QUIET)
    endif()
endif()
# <<< libarchive stale-tree reset
FetchContent_Declare(
    libarchive_upstream
    GIT_REPOSITORY https://github.com/libarchive/libarchive.git
    GIT_TAG        03036ffa409a2aa1c5bbad35be2202641a040fda  # v3.8.11
    PATCH_COMMAND  ${CMAKE_COMMAND}
                   -DPATCH_FILE=${CMAKE_CURRENT_LIST_DIR}/archive/patches/libarchive-7zip-encryption.patch
                   -P ${CMAKE_CURRENT_LIST_DIR}/archive/patches/apply_patch_once.cmake
)

# Formats/filters required
set(ENABLE_ZLIB   ON  CACHE BOOL "" FORCE)  # gzip -- via NDK's system libz
set(ENABLE_BZip2  ON  CACHE BOOL "" FORCE)  # bzip2 -- vendored above
set(ENABLE_LZMA   ON  CACHE BOOL "" FORCE)  # xz/lzma -- vendored above
set(ENABLE_ZSTD   ON  CACHE BOOL "" FORCE)  # zstd -- vendored above
set(ENABLE_OPENSSL ON CACHE BOOL "" FORCE)  # AES-256 ZIP / RAR5 passphrases

# Disabled unnecessary backends
set(ENABLE_LZ4      OFF CACHE BOOL "" FORCE)
set(ENABLE_LZO      OFF CACHE BOOL "" FORCE)
set(ENABLE_LIBB2    OFF CACHE BOOL "" FORCE)
set(ENABLE_MBEDTLS  OFF CACHE BOOL "" FORCE)
set(ENABLE_NETTLE   OFF CACHE BOOL "" FORCE)
set(ENABLE_LIBXML2  OFF CACHE BOOL "" FORCE)
set(ENABLE_EXPAT    OFF CACHE BOOL "" FORCE)
set(ENABLE_PCREPOSIX OFF CACHE BOOL "" FORCE)
set(ENABLE_PCRE2POSIX OFF CACHE BOOL "" FORCE)
set(ENABLE_LIBGCC   OFF CACHE BOOL "" FORCE)
if(WIN32)
    # MinGW's C runtime has no POSIX regex (regcomp) and no PCRE is bundled; libarchive then hard-errors
    # in its "find a regex library" step. The engine does not use archive_match's regex patterns
    # (pathname globbing is built in), so build without one.
    set(POSIX_REGEX_LIB NONE CACHE STRING "" FORCE)
endif()
set(ENABLE_CNG      OFF CACHE BOOL "" FORCE)
set(ENABLE_XATTR    OFF CACHE BOOL "" FORCE)
set(ENABLE_ACL      OFF CACHE BOOL "" FORCE)
set(ENABLE_ICONV    OFF CACHE BOOL "" FORCE)

# CLI tools
set(ENABLE_TAR   OFF CACHE BOOL "" FORCE)
set(ENABLE_CPIO  OFF CACHE BOOL "" FORCE)
set(ENABLE_CAT   OFF CACHE BOOL "" FORCE)
set(ENABLE_UNZIP OFF CACHE BOOL "" FORCE)

set(ENABLE_TEST    OFF CACHE BOOL "" FORCE)
set(ENABLE_INSTALL OFF CACHE BOOL "" FORCE)
set(ENABLE_WERROR  OFF CACHE BOOL "" FORCE)

# libarchive calls find_package(OpenSSL). On MinGW, CMake's FindOpenSSL replaces the BoringSSL values pre-seeded
# above with whatever libcrypto it finds (an MSYS2 install usually has one), and the engine DLL can then end up
# needing libcrypto-3-x64.dll. Skip the search on Windows; the pre-seeded values are all libarchive needs.
if(WIN32)
    set(CMAKE_DISABLE_FIND_PACKAGE_OpenSSL TRUE)
endif()
FetchContent_MakeAvailable(libarchive_upstream)
unset(CMAKE_DISABLE_FIND_PACKAGE_OpenSSL)
if(WIN32)
    # libarchive's Windows branch does not use the pre-seeded OPENSSL_INCLUDE_DIR; hand it BoringSSL's headers.
    target_include_directories(archive_static PRIVATE ${boringssl_SOURCE_DIR}/include)
endif()

# Re-apply patches whenever apply_patch_once.cmake or the patch changes, even inside an existing .cxx build tree
execute_process(
    COMMAND ${CMAKE_COMMAND}
            -DPATCH_FILE=${CMAKE_CURRENT_LIST_DIR}/archive/patches/libarchive-7zip-encryption.patch
            -P ${CMAKE_CURRENT_LIST_DIR}/archive/patches/apply_patch_once.cmake
    WORKING_DIRECTORY ${libarchive_upstream_SOURCE_DIR}
    RESULT_VARIABLE apply_patch_res
)
if(NOT apply_patch_res EQUAL 0)
    message(FATAL_ERROR "Failed to patch libarchive sources")
endif()

set(ARCHIVE_ENGINE_LIBRARY archive_static CACHE INTERNAL "libarchive target to link against")
set(ARCHIVE_ENGINE_INCLUDE_DIRS
    ${libarchive_upstream_SOURCE_DIR}/libarchive
    CACHE INTERNAL "libarchive public headers")
