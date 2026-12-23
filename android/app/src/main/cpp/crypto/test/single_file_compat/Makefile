# Host-side differential harness for crypto/single_file_crypto.cpp (the app's encrypt/decrypt-a-file feature:
# XChaCha20-Poly1305, AES-GCM, AES Crypt v2 and the VeraCrypt-cipher cascades). Builds the unmodified production
# source plus sfc_cli.cpp; t_single_file.py drives it against pyAesCrypt (AES Crypt interop) and, when SFC_BASE
# points at a second build, against that build (round trips in both directions).
#   VC   = VeraCrypt src dir at the commit pinned in CMakeLists.txt     BSSL = BoringSSL source tree
#   BSSL_BUILD = dir with libcrypto.a + libdecrepit.a (default $(BSSL)/build)
#   make            -> build/sfc_cli
SRC  ?= $(abspath $(CURDIR)/../../..)
VC   ?= $(error set VC=/path/to/VeraCrypt/src)
BSSL ?= $(error set BSSL=/path/to/boringssl)
BSSL_BUILD ?= $(BSSL)/build
OUT  ?= build
INC  := -I$(SRC) -I$(SRC)/Common -I$(SRC)/crypto -I$(SRC)/platform -I$(VC) -I$(VC)/Crypto -I$(VC)/Crypto/Argon2/include \
        -I$(BSSL)/include -I/usr/include/cjson
DEFS := -DCRYPTOPP_DISABLE_ASM -DCRYPTOPP_DISABLE_SSE2 -DCRYPTOPP_DISABLE_SSSE3 -DCRYPTOPP_DISABLE_SHANI \
        -D_GNU_SOURCE -D_FILE_OFFSET_BITS=64 -DCpuId=VeraCrypt_CpuId
CXXFLAGS := -std=c++20 -O2 -g -fPIC -w $(INC) $(DEFS)
CFLAGS   := -O2 -g -fPIC -w $(INC) $(DEFS)
CXXSRCS := $(SRC)/crypto/single_file_crypto.cpp $(SRC)/crypto/age_file.cpp $(SRC)/crypto/scrypt.cpp $(SRC)/crypto/cascade.cpp $(SRC)/crypto/cipher_shim.cpp \
           $(SRC)/crypto/xchacha20poly1305.cpp $(SRC)/crypto/user_entropy.cpp $(SRC)/crypto/ve_crypto.cpp \
           $(SRC)/crypto/xts_engine.cpp $(SRC)/crypto/xts_engine_x86.cpp $(SRC)/crypto/xts_engine_arm64.cpp
CSRCS := $(VC)/Crypto/Twofish.c $(VC)/Crypto/Serpent.c $(VC)/Crypto/Camellia.c $(VC)/Crypto/kuznyechik.c \
         $(VC)/Crypto/Whirlpool.c $(VC)/Crypto/Streebog.c $(VC)/Crypto/blake2s.c \
         $(VC)/Crypto/Argon2/src/argon2.c $(VC)/Crypto/Argon2/src/ref.c $(VC)/Crypto/Argon2/src/blake2/blake2b.c \
         $(SRC)/Common/Endian.c
OBJS := $(patsubst %.cpp,$(OUT)/%.o,$(notdir $(CXXSRCS))) $(patsubst %.c,$(OUT)/%.o,$(notdir $(CSRCS))) \
        $(OUT)/cpu.o $(OUT)/opt_sse2.o $(OUT)/opt_avx2.o $(OUT)/core.o $(OUT)/thread.o $(OUT)/sfc_cli.o
vpath %.cpp $(SRC)/crypto .
vpath %.c $(VC)/Crypto $(VC)/Crypto/Argon2/src $(VC)/Crypto/Argon2/src/blake2 $(SRC)/Common $(SRC)/crypto
$(OUT)/sfc_cli: $(OBJS)
	g++ -o $@ $^ $(BSSL_BUILD)/libdecrepit.a $(BSSL_BUILD)/libcrypto.a -lcjson -lpthread
$(OUT)/%.o: %.cpp ; @mkdir -p $(OUT) && g++ $(CXXFLAGS) -c $< -o $@
$(OUT)/%.o: %.c ; @mkdir -p $(OUT) && gcc $(CFLAGS) -c $< -o $@
$(OUT)/cpu.o: $(VC)/Crypto/cpu.c ; @mkdir -p $(OUT) && gcc $(CFLAGS) -fgnu89-inline -c $< -o $@
$(OUT)/core.o: $(VC)/Crypto/Argon2/src/core.c ; @mkdir -p $(OUT) && gcc $(CFLAGS) -include $(SRC)/crypto/thread.h -c $< -o $@
$(OUT)/thread.o: $(SRC)/crypto/thread.c ; @mkdir -p $(OUT) && gcc $(CFLAGS) -c $< -o $@
$(OUT)/opt_sse2.o: $(VC)/Crypto/Argon2/src/opt_sse2.c ; @mkdir -p $(OUT) && gcc $(CFLAGS) -msse2 -c $< -o $@
$(OUT)/opt_avx2.o: $(VC)/Crypto/Argon2/src/opt_avx2.c ; @mkdir -p $(OUT) && gcc $(CFLAGS) -mavx2 -c $< -o $@
