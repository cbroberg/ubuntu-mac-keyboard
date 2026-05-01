# What We Learned

This started as a wired Apple USB keyboard on Ubuntu/GNOME running on a
ThinkPad.

## USB Detection

At first `lsusb` did not show the keyboard. After replugging while monitoring
USB events, Linux re-enumerated the Apple hub/display chain and the keyboard
appeared as:

```text
Apple Inc. Apple Keyboard
Vendor=05ac Product=0250
```

The relevant Linux input devices appeared as event devices under
`/proc/bus/input/devices`.

## Drivers

No custom Apple keyboard driver was needed. The normal Linux HID stack was
enough:

```text
hid
hid_generic
```

## Layout Problem

The keyboard worked, but `@` was only available as `Alt+2`, which is normal for
Ubuntu's Danish layout but not what the physical Danish Apple keyboard suggests.

Ubuntu includes Danish Macintosh variants, but on this setup the visible GNOME
layout still mapped the Apple `'/*` key to `dead_doubleacute` on Level3.

The working XKB fix was to patch the `Danish (Macintosh)` block in:

```text
/usr/share/X11/xkb/symbols/dk
```

and add:

```text
key <BKSL> {[ apostrophe, asterisk, at, at ]};
```

Then GNOME had to use only:

```text
dk+mac_nodeadkeys
```

If normal `dk` remained in the active/fallback list, GNOME could keep using the
wrong mapping.

## Alt/Option

`lv3:ralt_switch` makes only right Alt/Option produce Level3 characters.

`lv3:alt_switch` makes both left and right Alt/Option produce Level3
characters. That matched the desired Mac-like behavior, but it can affect
regular left-Alt shortcuts in some applications.

