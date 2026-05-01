#!/usr/bin/env bash
set -euo pipefail

SYMBOLS_FILE="/usr/share/X11/xkb/symbols/dk"
BACKUP_FILE="/usr/share/X11/xkb/symbols/dk.ubuntu-mac-keyboard-backup"
LEVEL3_OPTION="lv3:alt_switch"
APPLY_GSETTINGS=1
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./scripts/install.sh [options]

Options:
  --both-alt        Use both left and right Alt/Option as Level3 (default)
  --right-alt-only  Use only right Alt/Option as Level3
  --no-gsettings    Patch XKB only; do not change GNOME input settings
  --dry-run         Create and validate the patch without installing it
  -h, --help        Show this help
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --both-alt)
      LEVEL3_OPTION="lv3:alt_switch"
      ;;
    --right-alt-only)
      LEVEL3_OPTION="lv3:ralt_switch"
      ;;
    --no-gsettings)
      APPLY_GSETTINGS=0
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}

sudo_cmd() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

patch_file() {
  local source_file="$1"
  local target_file="$2"

  awk '
    BEGIN {
      in_mac = 0
      mac_has_bksl = 0
    }

    /^xkb_symbols "mac"[[:space:]]*\{/ {
      in_mac = 1
      mac_has_bksl = 0
      print
      next
    }

    in_mac && /key[[:space:]]+<BKSL>/ {
      print "    key <BKSL>\t{[apostrophe,   asterisk,          at,           at ]};"
      mac_has_bksl = 1
      next
    }

    in_mac && /include "kpdl\(dot\)"/ && !mac_has_bksl {
      print "    key <BKSL>\t{[apostrophe,   asterisk,          at,           at ]};"
      mac_has_bksl = 1
    }

    in_mac && /^};/ {
      in_mac = 0
    }

    { print }
  ' "$source_file" > "$target_file"
}

validate_layout() {
  local patched_file="$1"
  local tmpdir compiled errfile

  tmpdir="$(mktemp -d)"
  compiled="$(mktemp)"
  errfile="$(mktemp)"
  mkdir -p "$tmpdir/symbols"
  cp "$patched_file" "$tmpdir/symbols/dk"

  if command -v setxkbmap >/dev/null 2>&1 &&
     command -v xkbcomp >/dev/null 2>&1 &&
     [ -n "${DISPLAY:-}" ]; then
    if ! { setxkbmap -I"$tmpdir" -model pc105 -layout dk -variant mac_nodeadkeys -option "$LEVEL3_OPTION" -print 2>"$errfile"; } |
      xkbcomp -I"$tmpdir" -xkb - "$compiled" >/dev/null 2>>"$errfile"; then
      cat "$errfile" >&2
      exit 1
    fi

    if ! grep -A3 'key <BKSL>' "$compiled" | grep -q 'at'; then
      echo "Validation failed: compiled BKSL mapping does not contain at." >&2
      exit 1
    fi
  else
    echo "Skipping compile validation because setxkbmap/xkbcomp/DISPLAY is unavailable."
  fi

  rm -rf "$tmpdir" "$compiled" "$errfile"
}

apply_gsettings() {
  if ! command -v gsettings >/dev/null 2>&1; then
    echo "gsettings not found; skipping GNOME input settings."
    return
  fi

  gsettings set org.gnome.desktop.input-sources xkb-model "'pc105'"
  gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'dk+mac_nodeadkeys')]"
  gsettings set org.gnome.desktop.input-sources mru-sources "[('xkb', 'dk+mac_nodeadkeys')]"
  gsettings set org.gnome.desktop.input-sources current 0
  gsettings set org.gnome.desktop.input-sources xkb-options "['$LEVEL3_OPTION']"
}

need_cmd awk
need_cmd cp
need_cmd install
need_cmd mktemp

if [ ! -f "$SYMBOLS_FILE" ]; then
  echo "XKB Danish symbols file not found: $SYMBOLS_FILE" >&2
  exit 1
fi

tmpfile="$(mktemp)"
patch_file "$SYMBOLS_FILE" "$tmpfile"
validate_layout "$tmpfile"

if cmp -s "$SYMBOLS_FILE" "$tmpfile"; then
  echo "XKB file already contains the Apple @ mapping."
else
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "Dry run: XKB patch is valid but was not installed."
  else
    if [ ! -f "$BACKUP_FILE" ]; then
      sudo_cmd cp -a "$SYMBOLS_FILE" "$BACKUP_FILE"
      echo "Backup created: $BACKUP_FILE"
    else
      echo "Backup already exists: $BACKUP_FILE"
    fi

    sudo_cmd install -m 0644 "$tmpfile" "$SYMBOLS_FILE"
    echo "Patched: $SYMBOLS_FILE"
  fi
fi

rm -f "$tmpfile"

if [ "$DRY_RUN" -eq 0 ] && [ "$APPLY_GSETTINGS" -eq 1 ]; then
  apply_gsettings
  echo "GNOME input source set to dk+mac_nodeadkeys with $LEVEL3_OPTION."
fi

echo "Done. If the current session does not update immediately, log out and back in."
