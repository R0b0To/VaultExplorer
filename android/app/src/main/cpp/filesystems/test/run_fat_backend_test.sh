#!/bin/sh
# Builds and runs fat_backend_test.cpp on the host. See the header of that file for what it covers.
# FatFs is cloned from GitHub at the commit CMakeLists.txt pins (into a cache directory the first time;
# set FATFS_SRC to use an existing checkout's src/ instead) and built with this repo's ffconf.h.
# Needs: g++, gcc, git (+ network the first time) and libssl-dev (the <openssl/aes.h> header only --
# volume_state.h pulls in the cipher types).
#   Debian/Ubuntu: apt-get install g++ git libssl-dev
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
CPP=$(cd "$HERE/../.." && pwd)
CMAKE="$CPP/CMakeLists.txt"

SHA=$(awk '/stm32duino\/FatFs/{f=1} f && /GIT_TAG/{print $2; exit}' "$CMAKE")
[ -n "$SHA" ] || { echo "could not read the FatFs GIT_TAG from $CMAKE" >&2; exit 2; }
CACHE="${FAT_TEST_CACHE:-${TMPDIR:-/tmp}/vaultexplorer-fat-host-cache}/$SHA"
SRC="${FATFS_SRC:-$CACHE/repo/src}"

if [ ! -f "$SRC/ff.c" ]; then
    echo "fetching FatFs $SHA ..."
    rm -rf "$CACHE/repo"; mkdir -p "$CACHE/repo"
    git -C "$CACHE/repo" init -q
    git -C "$CACHE/repo" remote add origin https://github.com/stm32duino/FatFs.git
    git -C "$CACHE/repo" fetch -q --depth 1 origin "$SHA"
    git -C "$CACHE/repo" checkout -q FETCH_HEAD
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
# FatFs's own directory comes first so its ff.h and diskio.h win over the stubs in host_stubs/.
INC="-I $SRC -I $CPP/filesystems -I $HERE/host_stubs -I $CPP -I $CPP/containers -I $CPP/session
     -I $CPP/io -I $CPP/crypto -I $CPP/Common -I $CPP/jni"
for f in ff ffunicode; do ${CC:-gcc} -c -w -O1 $INC "$SRC/$f.c" -o "$WORK/$f.o"; done
${CXX:-g++} -std=c++17 -O1 -g -Wall -Wno-unused-result -D_GNU_SOURCE $INC \
    "$HERE/fat_backend_test.cpp" "$CPP/filesystems/fat_backend.cpp" "$CPP/filesystems/filesystem_paths.cpp" \
    "$CPP/containers/container_utils.cpp" "$WORK/ff.o" "$WORK/ffunicode.o" -o "$WORK/fat_backend_test"
"$WORK/fat_backend_test"
