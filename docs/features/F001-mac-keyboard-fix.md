# F001 — Mac-like Danish Apple keyboard on Ubuntu/GNOME

**Status:** Done — shipped in commit `956dca0` (initial commit). Adopted into cardmem 27 Nov 2026 from `README.md`, `docs/troubleshooting.md` and `docs/what-we-learned.md`.

## Problem

A wired Danish Apple USB keyboard (Apple Inc. Apple Keyboard, `05ac:0250`) on a ThinkPad running Ubuntu/GNOME was detected fine by the normal HID stack (`hid`, `hid_generic`), but `@` was only reachable as `Alt+2` (normal Ubuntu Danish layout). On macOS the same physical keyboard gives `@` on Option + the `'`/`*` key. Ubuntu's `Danish (Macintosh)` variant still mapped that key's Level3 to `dead_doubleacute`.

## Solution (as built)

- `scripts/install.sh` patches the `Danish (Macintosh)` block in `/usr/share/X11/xkb/symbols/dk` with `key <BKSL> {[ apostrophe, asterisk, at, at ]};`, after creating a one-time backup at `/usr/share/X11/xkb/symbols/dk.ubuntu-mac-keyboard-backup`.
- Validates the patched layout by compiling it with `setxkbmap -print | xkbcomp` (skipped with a message when no DISPLAY/tools).
- Sets GNOME `org.gnome.desktop.input-sources` `sources` and `mru-sources` to `[('xkb', 'dk+mac_nodeadkeys')]` only (a leftover plain `dk` makes GNOME fall back to the wrong mapping) and `xkb-options` to `['lv3:alt_switch']` (both Alts = Option).
- Options: `--right-alt-only` (`lv3:ralt_switch`), `--no-gsettings`, `--dry-run`, `--both-alt`, `-h`.
- `scripts/verify.sh` checks USB/input detection, GNOME settings, that the symbols file maps BKSL to `@`, and a compile check; then prints the `xev` live-test instructions.
- `scripts/uninstall.sh` restores the backup and resets GNOME to `[('xkb','dk')]` + `lv3:ralt_switch` (`--no-gsettings` to skip).

## Known limits

- An `xkb-data` package update can overwrite the `dk` symbols file; re-run `install.sh`.
- `lv3:alt_switch` can steal left-Alt shortcuts in some apps; `--right-alt-only` avoids it.
- No automated tests — verification is `verify.sh` + `xev` on a real machine.

## Reuse

Discovery check: this toolkit uses no cross-cutting capability (no mail, auth, push, storage, LLM, cron, telemetry, UI). It is a local Bash patch of a system XKB file. Nothing in `@broberg/*` applies → build (already built). No Lens foundry epic: there is no web UI.

## Journeys

None drafted. The tool is shipped and the flows (install → verify → uninstall) are fully described in `README.md`; no new user-facing scope is planned. New scope gets journeys when it arrives.

## Stories

- **F001.1** — Install script: patch XKB + GNOME settings, with backup, options and dry-run. (Done)
- **F001.2** — Verify script: detection, settings and mapping check + live-test instructions. (Done)
- **F001.3** — Uninstall script: restore backup and reset GNOME input settings. (Done)
- **F001.4** — User docs: README, troubleshooting, what-we-learned. (Done)
