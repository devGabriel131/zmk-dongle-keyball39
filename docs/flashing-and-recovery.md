# Flashing and recovery

## Invariant

The nice!nano bootloader accepts UF2 files through a USB mass-storage volume.
Bluetooth carries normal HID, split traffic, and ZMK Studio RPC; it does not
replace the physical firmware-flash gateway.

There is no `&bootloader` or `&sys_reset` binding in the keymap. The physical
reset button on each nice!nano is therefore the only current way to enter the
bootloader.

## Normal flash

Build first:

```sh
scripts/build.sh left
```

Connect the intended half by USB, then run:

```sh
scripts/flash.sh left
```

The helper waits up to 90 seconds for a filesystem labeled `NICENANO`. While it
waits, double-tap that half's reset button, with the taps about 0.5 seconds apart.
If the bootloader appears as an unmounted block device, the helper mounts it
through `udisksctl`; no file-manager automount is required. It then copies
`firmware/keyball39_left.uf2`. The controller unmounts and reboots automatically.

For the right half:

```sh
scripts/build.sh right
scripts/flash.sh right
```

A single reset-button tap only reboots. If a sleeping/soft-off board ignores the
double-tap, tap once to wake it and then double-tap.

Both halves expose the same bootloader label. The helper cannot identify which
physical half mounted, so double-tap only the half matching the command.

## Lowest-downtime rule

- ZMK Studio-supported binding experiment: flash neither half.
- Source keymap or central change: flash left only.
- Right matrix/peripheral change: flash right.
- ZMK/Zephyr or split-protocol change: build and flash both unless the change is
  proven central-only.

The halves can be flashed independently. Keep the untouched half powered; once
the flashed half reboots, the split should reconnect using its stored settings.

## Pairing recovery

Settings reset erases stored Bluetooth and ZMK settings, including bonds and
Studio runtime keymap changes. It is destructive recovery, not a normal update.
Build all required images first:

```sh
scripts/build.sh reset
scripts/build.sh left
scripts/build.sh right
```

Recover one half with two guided bootloader gateways:

```sh
scripts/flash.sh recover left
# repeat separately if needed
scripts/flash.sh recover right
```

For each half the helper performs this sequence:

1. wait for the first double-tap and copy `settings_reset.uf2`;
2. wait for the settings-reset image to reboot;
3. wait for a second double-tap and copy that half's normal UF2.

After resetting both halves, power them on and pair only the left half with the
computer again. If a Studio runtime keymap had not been copied back to source,
it is gone after settings reset.

## Manual fallback

The files under `firmware/` can always be copied manually to the mounted
`NICENANO` volume. The reset-button sequence and per-half image selection remain
the same.
