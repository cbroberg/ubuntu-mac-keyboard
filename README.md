# Ubuntu Mac Keyboard

Make a Danish wired Apple USB keyboard behave more like it does on macOS when
used on Ubuntu/GNOME.

This repository documents a real ThinkPad + Ubuntu + wired Apple keyboard
setup, where the keyboard was detected correctly, but `@` was only available
as `Alt+2`. The fix maps `@` to the Apple keyboard's physical `'`/`*` key when
using `Alt/Option`, and configures GNOME to use the patched Danish Mac layout.

## What This Fix Does

- Patches Ubuntu's Danish XKB layout file:
  `/usr/share/X11/xkb/symbols/dk`
- Adds this mapping to `Danish (Macintosh)`:

  ```text
  BKSL = apostrophe, asterisk, at, at
  ```

- Sets GNOME input sources to:

  ```text
  [('xkb', 'dk+mac_nodeadkeys')]
  ```

- Sets both Alt keys as Level3/Option by default:

  ```text
  ['lv3:alt_switch']
  ```

After install, both of these should produce `@`:

```text
Left Alt/Option  + '/* key
Right Alt/Option + '/* key
```

## Quick Install

```bash
git clone https://github.com/cbroberg/ubuntu-mac-keyboard.git
cd ubuntu-mac-keyboard
./scripts/install.sh
```

Use only right Alt/Option for special characters:

```bash
./scripts/install.sh --right-alt-only
```

Patch XKB only, without changing GNOME input settings:

```bash
./scripts/install.sh --no-gsettings
```

## Verify

```bash
./scripts/verify.sh
```

For a live key test:

```bash
xev -event keyboard
```

Click the `xev` window and press `Alt/Option + '/*`. A working setup reports
`keysym 0x40, at`.

## Uninstall

```bash
./scripts/uninstall.sh
```

The installer creates this backup before modifying the system XKB file:

```text
/usr/share/X11/xkb/symbols/dk.ubuntu-mac-keyboard-backup
```

## Notes

Ubuntu updates to `xkb-data` can overwrite `/usr/share/X11/xkb/symbols/dk`.
If the mapping disappears after an update, run `./scripts/install.sh` again.

This fix was tested on Ubuntu/GNOME Wayland. It uses XKB, so the same idea may
work on other XKB-based Linux desktops, but the GNOME `gsettings` part is
Ubuntu/GNOME specific.

