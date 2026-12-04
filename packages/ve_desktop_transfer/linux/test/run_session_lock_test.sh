#!/usr/bin/env bash
# Builds and runs ve_session_lock_linux_test against a private D-Bus daemon (see the test's header).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out="$(mktemp -d)"
trap 'kill "${daemon_pid:-0}" 2>/dev/null || true; rm -rf "$out"' EXIT

g++ -std=c++17 -Wall -Wextra -Werror $(pkg-config --cflags gio-2.0) \
  "$here/ve_session_lock_linux_test.cc" "$here/../ve_session_lock_linux.cc" \
  $(pkg-config --libs gio-2.0) -o "$out/test"

# One private daemon plays both the system bus (logind) and the session bus (the desktop).
address="$(dbus-daemon --session --fork --print-address=1 --print-pid=2 2>"$out/pid")"
daemon_pid="$(tr -d '[:space:]' <"$out/pid")"
export DBUS_SESSION_BUS_ADDRESS="$address" DBUS_SYSTEM_BUS_ADDRESS="$address"
"$out/test"

# No bus at all: silent, no crash.
DBUS_SESSION_BUS_ADDRESS="unix:path=$out/none" DBUS_SYSTEM_BUS_ADDRESS="unix:path=$out/none" "$out/test" nobus
