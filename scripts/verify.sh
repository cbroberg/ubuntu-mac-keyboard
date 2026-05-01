#!/usr/bin/env bash
set -euo pipefail

SYMBOLS_FILE="/usr/share/X11/xkb/symbols/dk"

section() {
  printf '\n== %s ==\n' "$1"
}

section "USB"
if command -v lsusb >/dev/null 2>&1; then
  lsusb | grep -Ei '05ac|apple|keyboard' || true
else
  echo "lsusb not found."
fi

section "Input Devices"
if [ -r /proc/bus/input/devices ]; then
  grep -A8 -Ei 'Apple.*Keyboard|05ac' /proc/bus/input/devices || true
else
  echo "/proc/bus/input/devices is not readable."
fi

section "GNOME Input Sources"
if command -v gsettings >/dev/null 2>&1; then
  gsettings get org.gnome.desktop.input-sources xkb-model || true
  gsettings get org.gnome.desktop.input-sources sources || true
  gsettings get org.gnome.desktop.input-sources mru-sources || true
  gsettings get org.gnome.desktop.input-sources xkb-options || true
else
  echo "gsettings not found."
fi

section "XKB Patch"
if [ -r "$SYMBOLS_FILE" ]; then
  if awk '
    /^xkb_symbols "mac"[[:space:]]*\{/ { in_mac = 1 }
    in_mac && /key[[:space:]]+<BKSL>/ && /at/ { found = 1 }
    in_mac && /^};/ { in_mac = 0 }
    END { exit found ? 0 : 1 }
  ' "$SYMBOLS_FILE"; then
    echo "OK: Danish Macintosh layout maps BKSL to @ on Level3."
  else
    echo "Missing: Danish Macintosh BKSL @ mapping is not installed."
  fi
else
  echo "Cannot read $SYMBOLS_FILE"
fi

section "Compiled Layout"
if command -v setxkbmap >/dev/null 2>&1 &&
   command -v xkbcomp >/dev/null 2>&1 &&
   [ -n "${DISPLAY:-}" ]; then
  compiled="$(mktemp)"
  errfile="$(mktemp)"
  if { setxkbmap -model pc105 -layout dk -variant mac_nodeadkeys -option lv3:alt_switch -print 2>"$errfile"; } |
    xkbcomp -xkb - "$compiled" >/dev/null 2>>"$errfile"; then
    grep -A3 'key <BKSL>' "$compiled" || true
  else
    cat "$errfile" >&2
  fi
  rm -f "$compiled" "$errfile"
else
  echo "Skipping compile check because setxkbmap/xkbcomp/DISPLAY is unavailable."
fi

section "Live Test"
echo "Run this for a live test:"
echo "  xev -event keyboard"
echo "Click the xev window, then press Alt/Option + '/*."
echo "Expected keysym: at"
