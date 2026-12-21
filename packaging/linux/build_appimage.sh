#!/usr/bin/env bash
# Packages a Flutter Linux release bundle as an AppImage: one file that runs on most distributions
# (chmod +x VaultExplorer-*.AppImage, then run it). Nothing is installed.
#
#   packaging/linux/build_appimage.sh <bundle-dir> <version> <out-dir>
#
#   <bundle-dir>   build/linux/x64/release/bundle (contains vaultexplorer, lib/, data/)
#   <version>      e.g. 1.66.0 (the part of pubspec.yaml's version before the "+")
#   <out-dir>      where the finished AppImage is written: VaultExplorer-v<version>-linux-x64.AppImage
#
# Like the portable .tar.gz, the AppImage uses the system's GTK 3, GLib, libsecret and libmpv (a bundled GTK or
# libmpv drags in the whole graphics stack and breaks on other people's drivers and themes). It carries only the
# libraries the bundle needs that a distribution does not install by default: those whose file name matches
# VE_APPIMAGE_EXTRA_LIBS (default: jsoncpp). They go next to the app and are put on LD_LIBRARY_PATH by AppRun.
#
# Run it on the oldest distribution the AppImage should work on: the glibc and libstdc++ of the build machine are the
# floor (CI builds on Ubuntu 24.04). The script prints the glibc and libstdc++ versions the bundle actually needs.
#
# Needs: bash, curl (the first time), sha256sum, ldd, and objdump (optional, for the glibc report). appimagetool is
# downloaded once (pinned version, SHA-256 checked) into ~/.cache/vaultexplorer; no FUSE is needed to run it.
#
# Environment:
#   APPIMAGETOOL            path of an appimagetool binary to use instead of downloading the pinned one
#   VE_APPIMAGE_EXTRA_LIBS  extended regex of library file names to bundle (default '^libjsoncpp\.so')
#   APPIMAGE_UPDATE_INFO    update information to embed so AppImageUpdate can find new versions, e.g.
#                           'gh-releases-zsync|R0b0To|VaultExplorer|latest|VaultExplorer-*-linux-x64.AppImage.zsync'
#                           (needs zsyncmake to also write the .zsync file; unset = no update information)
set -euo pipefail

if [[ $# -lt 3 ]]; then
  awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"
  exit 2
fi

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE="$(cd "$1" && pwd)"
VERSION="$2"
mkdir -p "$3"
OUT="$(cd "$3" && pwd)"

APP_ID="com.aeidolon.vaultexplorer"
BIN="vaultexplorer"
EXTRA_LIBS_RE="${VE_APPIMAGE_EXTRA_LIBS:-^libjsoncpp\.so}"

# Pinned like the project's native sources: a version, and the checksum of exactly that file.
APPIMAGETOOL_VERSION="1.9.1"
APPIMAGETOOL_SHA256="ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0"
APPIMAGETOOL_URL="https://github.com/AppImage/appimagetool/releases/download/$APPIMAGETOOL_VERSION/appimagetool-x86_64.AppImage"

[[ -x "$BUNDLE/$BIN" ]] || { echo "error: $BUNDLE/$BIN not found or not executable" >&2; exit 1; }
[[ -f "$BUNDLE/data/app_icon.png" ]] || { echo "error: $BUNDLE/data/app_icon.png missing; was linux/CMakeLists.txt's icon install step skipped?" >&2; exit 1; }
[[ -f "$BUNDLE/lib/libvaultexplorer_engine.so" ]] || { echo "error: $BUNDLE/lib/libvaultexplorer_engine.so missing; build the engine first (scripts/build_desktop_engine.sh)" >&2; exit 1; }

case "$(uname -m)" in
  x86_64) ARCH="x86_64"; ARCH_TAG="x64" ;;
  *)      ARCH="$(uname -m)"; ARCH_TAG="$ARCH" ;;
esac
BASENAME="VaultExplorer-v${VERSION}-linux-${ARCH_TAG}"

# ---------------------------------------------------------------- appimagetool
if [[ -n "${APPIMAGETOOL:-}" ]]; then
  TOOL="$APPIMAGETOOL"
else
  [[ "$ARCH" == x86_64 ]] || { echo "error: only the x86_64 appimagetool is pinned here; set APPIMAGETOOL to use another" >&2; exit 1; }
  CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/vaultexplorer"
  TOOL="$CACHE/appimagetool-$APPIMAGETOOL_VERSION"
  if ! [[ -x "$TOOL" ]] || ! echo "$APPIMAGETOOL_SHA256  $TOOL" | sha256sum -c --quiet - 2>/dev/null; then
    echo "==> downloading appimagetool $APPIMAGETOOL_VERSION"
    mkdir -p "$CACHE"
    curl -fsSL --retry 3 -o "$TOOL.part" "$APPIMAGETOOL_URL"
    echo "$APPIMAGETOOL_SHA256  $TOOL.part" | sha256sum -c --quiet - || {
      rm -f "$TOOL.part"; echo "error: appimagetool does not match the pinned SHA-256" >&2; exit 1; }
    chmod +x "$TOOL.part"
    mv "$TOOL.part" "$TOOL"
  fi
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# ---------------------------------------------------------------- AppDir
echo "==> AppDir"
APPDIR="$WORK/VaultExplorer.AppDir"
APP="$APPDIR/usr/lib/$BIN"
mkdir -p "$APP" "$APPDIR/usr/share/applications"
cp -a "$BUNDLE/." "$APP/"

# Libraries the bundle needs that are not on a typical desktop: copy whatever the bundle's ELF files resolve
# outside the bundle and whose name matches EXTRA_LIBS_RE. (Plugin libraries only look in their own RUNPATH,
# which is why AppRun adds this directory to LD_LIBRARY_PATH.)
EXTRA_DIR="$APP/appimage-libs"
bundled=()
while IFS= read -r -d '' elf; do
  while read -r name _ path _; do
    [[ -n "${path:-}" && "$path" == /* ]] || continue
    [[ "$path" == "$BUNDLE"/* ]] && continue
    [[ "$name" =~ $EXTRA_LIBS_RE ]] || continue
    [[ -e "$EXTRA_DIR/$name" ]] && continue
    mkdir -p "$EXTRA_DIR"
    cp -L "$path" "$EXTRA_DIR/$name"
    bundled+=("$name")
  done < <(LD_LIBRARY_PATH="$BUNDLE/lib" ldd "$elf" 2>/dev/null)
done < <(find "$BUNDLE" -type f \( -name "$BIN" -o -name '*.so' -o -name '*.so.*' \) -print0)
if (( ${#bundled[@]} )); then
  echo "    bundled: ${bundled[*]}"
else
  echo "    bundled: nothing extra (no library matched '$EXTRA_LIBS_RE')"
fi

cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
# Starts VaultExplorer from inside the mounted AppImage.
HERE="$(dirname "$(readlink -f "$0")")"
APP="$HERE/usr/lib/vaultexplorer"
if [ -d "$APP/appimage-libs" ]; then
  export LD_LIBRARY_PATH="$APP/appimage-libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
exec "$APP/vaultexplorer" "$@"
EOF
chmod 0755 "$APPDIR/AppRun"

# Desktop entry and icons: the same files the .deb and .rpm install, plus the AppImage version.
{ cat "$HERE/$APP_ID.desktop"; echo "X-AppImage-Version=$VERSION"; } > "$APPDIR/$APP_ID.desktop"
cp "$APPDIR/$APP_ID.desktop" "$APPDIR/usr/share/applications/$APP_ID.desktop"
cp -a "$HERE/icons/." "$APPDIR/usr/share/icons/"
cp "$HERE/icons/hicolor/256x256/apps/$APP_ID.png" "$APPDIR/$APP_ID.png"
ln -s "$APP_ID.png" "$APPDIR/.DirIcon"

# Normalise permissions: directories 755, regular files 644, anything that was executable stays 755.
find "$APPDIR" -type d -exec chmod 0755 {} +
find "$APPDIR" -type f ! -perm /111 -exec chmod 0644 {} +
find "$APPDIR" -type f -perm /111 -exec chmod 0755 {} +

# What the bundle needs from the system, for the report below: the newest glibc and libstdc++ symbol versions it uses.
glibc="unknown"; glibcxx="unknown"
if command -v objdump >/dev/null; then
  # objdump exits non-zero for files without dynamic symbols (the Dart snapshot, libapp.so), so ignore its status.
  dynsyms="$({ find "$BUNDLE" -type f \( -name "$BIN" -o -name '*.so' -o -name '*.so.*' \) -print0 \
    | xargs -0 -r -n1 objdump -T 2>/dev/null || true; })"
  newest() { { grep -o "$1_[0-9][0-9.]*" <<<"$dynsyms" || true; } | sort -Vu | tail -n 1; }
  glibc="$(newest GLIBC | sed 's/^GLIBC_//')"; glibc="${glibc:-unknown}"
  glibcxx="$(newest GLIBCXX | sed 's/^GLIBCXX_//')"; glibcxx="${glibcxx:-unknown}"
fi

# ---------------------------------------------------------------- AppImage
echo "==> AppImage"
ARGS=(--no-appstream)
if [[ -n "${APPIMAGE_UPDATE_INFO:-}" ]]; then ARGS+=(--updateinformation "$APPIMAGE_UPDATE_INFO"); fi
# appimagetool writes the .zsync file (if any) into the current directory, so run it from the output directory.
(cd "$OUT" && ARCH="$ARCH" "$TOOL" "${ARGS[@]}" "$APPDIR" "$BASENAME.AppImage") >"$WORK/appimagetool.log" 2>&1 || {
  cat "$WORK/appimagetool.log" >&2; echo "error: appimagetool failed" >&2; exit 1; }
chmod 0755 "$OUT/$BASENAME.AppImage"

echo "==> done"
echo "    needs glibc >= $glibc and libstdc++ with GLIBCXX_$glibcxx on the machine it runs on"
ls -lh "$OUT/$BASENAME.AppImage"
