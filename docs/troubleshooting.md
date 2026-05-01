# Troubleshooting

## 1. Confirm The Keyboard Is Detected

USB keyboards normally do not need a separate Ubuntu driver. First check that
Linux can see the device:

```bash
lsusb
```

Apple devices usually show vendor ID `05ac`.

If the keyboard is connected through an Apple Cinema Display, dock, or hub, you
may see display/audio/camera devices as well as the keyboard. Replugging the
hub/display can force USB re-enumeration.

Live USB monitoring:

```bash
udevadm monitor --kernel --udev --subsystem-match=usb
```

## 2. Confirm It Is An Input Device

```bash
cat /proc/bus/input/devices
```

Look for something like:

```text
Apple Inc. Apple Keyboard
Handlers=sysrq kbd event16 leds
```

## 3. Check GNOME's Active Layout

```bash
gsettings get org.gnome.desktop.input-sources sources
gsettings get org.gnome.desktop.input-sources mru-sources
gsettings get org.gnome.desktop.input-sources xkb-options
```

The working setup from this repo uses:

```text
sources: [('xkb', 'dk+mac_nodeadkeys')]
xkb-options: ['lv3:alt_switch']
```

`lv3:alt_switch` makes both Alt keys behave like Option/AltGr. Use
`lv3:ralt_switch` if you only want right Alt/Option.

## 4. Confirm The Physical Key

Use `xev`:

```bash
xev -event keyboard
```

Click the `xev` window and press `Alt/Option + '/*`.

Before the fix, the Danish layout may show:

```text
keycode 51 (keysym dead_doubleacute)
```

After the fix, it should show:

```text
keycode 51 (keysym at)
```

## 5. If It Worked And Then Stopped

Ubuntu package updates can replace `/usr/share/X11/xkb/symbols/dk`. Run:

```bash
./scripts/install.sh
```

again after the update.

## 6. Restore Original Layout

```bash
./scripts/uninstall.sh
```

The installer keeps the original file here:

```text
/usr/share/X11/xkb/symbols/dk.ubuntu-mac-keyboard-backup
```

