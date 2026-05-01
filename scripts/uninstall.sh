#!/usr/bin/env bash
set -euo pipefail

SYMBOLS_FILE="/usr/share/X11/xkb/symbols/dk"
BACKUP_FILE="/usr/share/X11/xkb/symbols/dk.ubuntu-mac-keyboard-backup"
APPLY_GSETTINGS=1

usage() {
  cat <<'EOF'
Usage: ./scripts/uninstall.sh [options]

Options:
  --no-gsettings  Restore XKB only; do not change GNOME input settings
  -h, --help      Show this help
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --no-gsettings)
      APPLY_GSETTINGS=0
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

sudo_cmd() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

if [ ! -f "$BACKUP_FILE" ]; then
  echo "Backup not found: $BACKUP_FILE" >&2
  echo "Cannot restore automatically." >&2
  exit 1
fi

sudo_cmd install -m 0644 "$BACKUP_FILE" "$SYMBOLS_FILE"
echo "Restored: $SYMBOLS_FILE"

if [ "$APPLY_GSETTINGS" -eq 1 ] && command -v gsettings >/dev/null 2>&1; then
  gsettings set org.gnome.desktop.input-sources xkb-model "'pc105'"
  gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'dk')]"
  gsettings set org.gnome.desktop.input-sources mru-sources "[('xkb', 'dk')]"
  gsettings set org.gnome.desktop.input-sources current 0
  gsettings set org.gnome.desktop.input-sources xkb-options "['lv3:ralt_switch']"
  echo "GNOME input source reset to dk with right Alt as Level3."
fi

echo "Done. If the current session does not update immediately, log out and back in."

