#!/bin/sh
# Builds and runs fat_repair_test.cpp on the host: filesystems/fat_repair.cpp
# against the FatFs commit CMakeLists.txt pins (cloned into a cache directory the
# first time; set FATFS_SRC to use an existing checkout) with this app's ffconf.h.
# Needs: g++, gcc, git (+ network the first time) and, for the consistency
# checks, dosfstools (mkfs.fat, fsck.fat) and exfatprogs (fsck.exfat).
#   Debian/Ubuntu: apt-get install g++ git dosfstools exfatprogs
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
CPP=$(cd "$HERE/../.." && pwd)
CMAKE="$CPP/CMakeLists.txt"

SHA=$(awk '/^ +fatfs$/{f=1} f && /GIT_TAG/{print $2; exit}' "$CMAKE")
[ -n "$SHA" ] || { echo "could not read the FatFs GIT_TAG from $CMAKE" >&2; exit 2; }
CACHE="${FAT_TEST_CACHE:-${TMPDIR:-/tmp}/vaultexplorer-fat-host-cache}/$SHA"
SRC="${FATFS_SRC:-$CACHE/src}"

if [ ! -f "$SRC/src/ff.c" ]; then
    echo "fetching FatFs $SHA ..."
    rm -rf "$SRC"; mkdir -p "$SRC"
    git -C "$SRC" init -q
    git -C "$SRC" remote add origin https://github.com/stm32duino/FatFs.git
    git -C "$SRC" fetch -q --depth 1 origin "$SHA"
    git -C "$SRC" checkout -q FETCH_HEAD
fi

OUT="${TMPDIR:-/tmp}/fat_repair_test.$$"
OBJ="$OUT.d"
mkdir -p "$OBJ"
trap 'rm -rf "$OUT" "$OBJ"' EXIT
# -I filesystems first: that is where the app's ffconf.h lives.
INC="-I $CPP/filesystems -I $SRC/src"
for f in ff ffunicode ffsystem; do
    ${CC:-gcc} -c -O1 -g -w $INC "$SRC/src/$f.c" -o "$OBJ/$f.o"
done
${CXX:-g++} -std=c++17 -O1 -g -Wall -Wno-unused-result -Wno-unused-function $INC -I "$CPP" \
    "$HERE/fat_repair_test.cpp" "$CPP/filesystems/fat_repair.cpp" "$OBJ"/*.o -o "$OUT"
"$OUT"
