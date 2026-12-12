# Host tests for the bulk AES-XTS engine (crypto/xts_engine*) and its use by crypto/cascade and crypto/luks_cipher.
# Included from CMakeLists.txt's host-test section, so it runs in that scope: it appends to VAULTEXPLORER_HOST_TESTS and
# expects the ve_crypto target, the VC_* VeraCrypt source variables and (for the second test) mbedcrypto.

# 1. The engine on its own: known-answer vectors, differential tests against vecrypto::AesXts, every kernel the CPU
#    supports (`xts_engine_test --bench` prints throughput per kernel).
add_executable(xts_engine_test crypto/test/xts_engine_test.cpp)
target_link_libraries(xts_engine_test ve_crypto)
list(APPEND VAULTEXPLORER_HOST_TESTS xts_engine_test)
add_test(NAME xts_engine_test COMMAND xts_engine_test)

# 2. cascade + LUKS: the range API must equal the original per-sector, per-block algorithm for all 15 cascade ids and
#    for LUKS XTS (all ciphers, IV modes and sector sizes). cipher_shim.cpp pulls in VeraCrypt's cipher sources, which
#    are compiled here with the same definitions as the main library.
if(DEFINED VC_CRYPTO_DIR AND TARGET mbedcrypto)
    add_executable(cascade_range_test
            crypto/test/cascade_range_test.cpp
            crypto/cascade.cpp
            crypto/cipher_shim.cpp
            crypto/luks_cipher.cpp
            crypto/thread.c
            ${VC_CRYPTO_DIR}/Twofish.c
            ${VC_CRYPTO_DIR}/Serpent.c
            ${VC_CRYPTO_DIR}/Camellia.c
            ${VC_CRYPTO_DIR}/kuznyechik.c
            ${VC_CRYPTO_DIR}/Whirlpool.c
            ${VC_CRYPTO_DIR}/Streebog.c
            ${VC_CRYPTO_DIR}/blake2s.c
            ${VC_CRYPTO_DIR}/cpu.c
            ${VC_ARGON2_DIR}/src/argon2.c
            ${VC_ARGON2_DIR}/src/core.c
            ${VC_ARGON2_DIR}/src/ref.c
            ${ARGON2_SIMD_SOURCES}
            ${VC_ARGON2_DIR}/src/blake2/blake2b.c)
    target_compile_definitions(cascade_range_test PRIVATE
            CRYPTOPP_DISABLE_ASM CRYPTOPP_DISABLE_SSE2 CRYPTOPP_DISABLE_SSSE3 CRYPTOPP_DISABLE_SHANI
            CpuId=VeraCrypt_CpuId)
    target_include_directories(cascade_range_test PRIVATE
            ${CMAKE_CURRENT_SOURCE_DIR}
            ${CMAKE_CURRENT_SOURCE_DIR}/crypto
            ${mbedtls_SOURCE_DIR}/include
            ${VC_SRC_DIR} ${VC_CRYPTO_DIR} ${VC_ARGON2_DIR}/include ${VC_ARGON2_DIR}/src)
    target_link_libraries(cascade_range_test ve_crypto mbedcrypto)
    list(APPEND VAULTEXPLORER_HOST_TESTS cascade_range_test)
    add_test(NAME cascade_range_test COMMAND cascade_range_test)
endif()

# 3. How the volume read/write path splits crypto work over threads (io/parallel_range.h), with simulated thread counts.
add_executable(parallel_range_test io/test/parallel_range_test.cpp)
target_include_directories(parallel_range_test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
find_package(Threads REQUIRED)
target_link_libraries(parallel_range_test Threads::Threads)
list(APPEND VAULTEXPLORER_HOST_TESTS parallel_range_test)
add_test(NAME parallel_range_test COMMAND parallel_range_test)
