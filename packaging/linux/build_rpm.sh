#!/usr/bin/env bash
# Packages a Flutter Linux release bundle as an installable .rpm (installs to /opt/vaultexplorer, adds
# /usr/bin/vaultexplorer, a menu entry, icons and the licence files). The counterpart of the .deb that
# build_packages.sh makes; the file list and metadata live in vaultexplorer.spec next to this script.
#
#   packaging/linux/build_rpm.sh <bundle-dir> <version> <out-dir> [build-number]
#
#   <bundle-dir>   build/linux/x64/release/bundle (contains vaultexplorer, lib/, data/)
#   <version>      e.g. 1.66.0 (the part of pubspec.yaml's version before the "+")
#   <out-dir>      where the finished package is written
#   [build-number] optional, e.g. 67; becomes the RPM release (1.66.0-67). Default 1.
#
# Needs: bash, rpmbuild (package rpm-build; on Fedora also redhat-rpm-config). Run it on the Fedora release the
# bundle was built on: rpmbuild computes the library requirements from the bundle's ELF files, so they name the
# sonames of that release (libjsoncpp.so.26, for one, is not libjsoncpp.so.25 on Ubuntu).
# The result is named VaultExplorer-v<version>-linux-<arch>.<dist>.rpm, e.g. VaultExplorer-v1.66.0-linux-x64.fc45.rpm.
set -euo pipefail

if [[ $# -lt 3 ]]; then
  awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"
  exit 2
fi

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
BUNDLE="$(cd "$1" && pwd)"
VERSION="$2"
mkdir -p "$3"
OUT="$(cd "$3" && pwd)"
BUILD_NUMBER="${4:-}"

APP_ID="com.aeidolon.vaultexplorer"
BIN="vaultexplorer"

command -v rpmbuild >/dev/null || { echo "error: rpmbuild not found (install rpm-build)" >&2; exit 1; }
[[ -x "$BUNDLE/$BIN" ]] || { echo "error: $BUNDLE/$BIN not found or not executable" >&2; exit 1; }
[[ -f "$BUNDLE/data/app_icon.png" ]] || { echo "error: $BUNDLE/data/app_icon.png missing; was linux/CMakeLists.txt's icon install step skipped?" >&2; exit 1; }
[[ -f "$BUNDLE/lib/libvaultexplorer_engine.so" ]] || { echo "error: $BUNDLE/lib/libvaultexplorer_engine.so missing; build the engine first (scripts/build_desktop_engine.sh)" >&2; exit 1; }
for f in LICENSE NOTICE.md; do
  [[ -f "$REPO/$f" ]] || { echo "error: $REPO/$f not found" >&2; exit 1; }
done

RPM_ARCH="$(rpm --eval '%{_arch}')"
case "$RPM_ARCH" in
  x86_64)  ARCH_TAG="x64" ;;
  aarch64) ARCH_TAG="arm64" ;;
  *)       ARCH_TAG="$RPM_ARCH" ;;
esac
DIST="$(rpm --eval '%{?dist}')"          # ".fc45" on Fedora, empty where there is no dist tag
BASENAME="VaultExplorer-v${VERSION}-linux-${ARCH_TAG}${DIST}"
RPM_VERSION="${VERSION//-/'~'}"          # a "-beta" suffix is not allowed in an RPM version; "~" sorts it before the release
RPM_RELEASE="${BUILD_NUMBER:-1}"
CHANGELOG_DATE="$(LC_ALL=C date -u -d "@${SOURCE_DATE_EPOCH:-$(date +%s)}" '+%a %b %d %Y')"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# ---------------------------------------------------------------- file tree
echo "==> staging"
STAGE="$WORK/stage"
mkdir -p "$STAGE/opt/$BIN" "$STAGE/usr/bin" "$STAGE/usr/share/applications" "$STAGE/usr/share/icons" \
         "$STAGE/usr/share/licenses/$BIN"
cp -a "$BUNDLE/." "$STAGE/opt/$BIN/"
ln -s "/opt/$BIN/$BIN" "$STAGE/usr/bin/$BIN"
# The command-line tool, if scripts/build_cli.sh put it into the bundle.
CLI_DEFINE=()
if [[ -x "$BUNDLE/$BIN-cli" ]]; then
  ln -s "/opt/$BIN/$BIN-cli" "$STAGE/usr/bin/$BIN-cli"
  CLI_DEFINE=(--define "ve_cli 1")
fi
install -m 0644 "$HERE/$APP_ID.desktop" "$STAGE/usr/share/applications/$APP_ID.desktop"
cp -a "$HERE/icons/." "$STAGE/usr/share/icons/"
install -m 0644 "$REPO/LICENSE" "$REPO/NOTICE.md" "$STAGE/usr/share/licenses/$BIN/"

# Normalise permissions: directories 755, regular files 644, anything that was executable stays 755.
find "$STAGE" -type d -exec chmod 0755 {} +
find "$STAGE" -type f ! -perm /111 -exec chmod 0644 {} +
find "$STAGE" -type f -perm /111 -exec chmod 0755 {} +

# The libraries the bundle carries itself (lib/*.so*), as a regex for rpmbuild's requirement filter. Their names
# would otherwise show up as "Requires: libflutter_linux_gtk.so()(64bit)" that nothing in a distribution provides.
# "." is left unescaped on purpose (it only matches slightly more), "+" is the one character that would break it.
PRIVATE_LIBS="$(cd "$STAGE/opt/$BIN/lib" && find . -type f -name '*.so*' -printf '%f\n' | sort -u | sed 's/+/[+]/g' | paste -sd'|')"
[[ -n "$PRIVATE_LIBS" ]] || { echo "error: no libraries found in $BUNDLE/lib" >&2; exit 1; }
# libdartjni.so (the Dart JNI helper) links libjvm.so, found through the build machine's JDK. The app never needs a JVM on
# Linux (the .deb does not depend on one either), and a requirement for libjvm.so would make the package uninstallable
# without a JDK. rpmbuild would otherwise list it, so filter it like the private libraries.
PRIVATE_LIBS="$PRIVATE_LIBS|libjvm[.]so"

# ---------------------------------------------------------------- .rpm
echo "==> .rpm"
# Fedora's check-rpaths rejects the bundle's $ORIGIN-relative RPATH by default; that RPATH is how the app finds its
# own libraries, so tell it not to complain. Other distributions ignore the variable.
export QA_RPATHS=$(( 0x001F ))

rpmbuild -bb \
  --define "_topdir $WORK/rpmbuild" \
  --define "ve_version $RPM_VERSION" \
  --define "ve_release $RPM_RELEASE" \
  --define "ve_stage $STAGE" \
  --define "ve_private_libs $PRIVATE_LIBS" \
  --define "ve_changelog_date $CHANGELOG_DATE" \
  "${CLI_DEFINE[@]}" \
  "$HERE/vaultexplorer.spec" >"$WORK/rpmbuild.log" 2>&1 || {
  cat "$WORK/rpmbuild.log" >&2; echo "error: rpmbuild failed" >&2; exit 1; }

BUILT="$(find "$WORK/rpmbuild/RPMS" -type f -name '*.rpm' | head -n 1)"
[[ -n "$BUILT" ]] || { cat "$WORK/rpmbuild.log" >&2; echo "error: rpmbuild produced no .rpm" >&2; exit 1; }
cp "$BUILT" "$OUT/$BASENAME.rpm"

REQUIRES="$(rpm -qpR "$OUT/$BASENAME.rpm")"
if grep -E "^($PRIVATE_LIBS)" <<<"$REQUIRES"; then
  echo "error: the package requires libraries that it ships itself (listed above)" >&2; exit 1
fi
echo "    Requires:"
while IFS= read -r line; do echo "      $line"; done <<<"$REQUIRES"

echo "==> done"
ls -lh "$OUT/$BASENAME.rpm"
