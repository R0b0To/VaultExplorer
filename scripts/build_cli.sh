#!/usr/bin/env bash
# Builds vaultexplorer-cli, the command-line tool for Linux (docs/cli.md).
#
#   scripts/build_cli.sh [out-dir] [engine-library]
#
#   <out-dir>         default build/cli. Gets vaultexplorer-cli and, in lib/, the engine. Point it at a
#                     Flutter Linux bundle (build/linux/x64/release/bundle) to put the tool next to the app.
#   <engine-library>  default build/desktop-engine/libvaultexplorer_engine.so
#                     (scripts/build_desktop_engine.sh builds it)
#
# Needs a Dart SDK: $DART, `dart` on PATH, or the one in the Flutter submodule.
# Windows: scripts/build_windows.ps1 builds the tool along with the app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/build/cli}"
ENGINE="${2:-$ROOT/build/desktop-engine/libvaultexplorer_engine.so}"
DART="${DART:-$(command -v dart || echo "$ROOT/.flutter/bin/dart")}"

[[ -f "$ENGINE" ]] || { echo "error: $ENGINE not found; build the engine first (scripts/build_desktop_engine.sh)" >&2; exit 1; }
mkdir -p "$OUT/lib"
OUT="$(cd "$OUT" && pwd)"

(
  cd "$ROOT/packages/ve_cli"
  "$DART" pub get
  "$DART" compile exe bin/vaultexplorer_cli.dart -o "$OUT/vaultexplorer-cli"
)

# The tool looks for the engine in lib/ beside itself. A Flutter bundle (it has data/) already carries
# its own copy, which is left alone.
if [[ ! (-d "$OUT/data" && -f "$OUT/lib/libvaultexplorer_engine.so") ]]; then
  install -m 0644 "$ENGINE" "$OUT/lib/libvaultexplorer_engine.so"
fi

echo
echo "built : $OUT/vaultexplorer-cli"
