# Bluetooth and ZMK Studio

## Goal

Use ZMK Studio over the keyboard's existing Bluetooth connection for binding
experiments with no compile, USB cable, reboot, or split downtime. Firmware
flashing over Bluetooth is **not** part of ZMK Studio; source-level firmware
changes still use UF2 over USB.

## Firmware support in this repository

The left shield enables `CONFIG_ZMK_STUDIO=y`. At the pinned ZMK revision this
automatically enables the Studio BLE GATT transport on a Bluetooth-capable
central. The right half does not run the Studio RPC service.

The left CI and local build also use the `studio-rpc-usb-uart` snippet. Bluetooth
remains the daily transport; the snippet adds a USB serial fallback and keeps
otherwise-unreferenced behaviors compiled so Studio can assign them.

Studio also requires:

- a devicetree physical layout: `keyball_physical_layout` in
  `config/boards/shields/keyball_nano/keyball39.dtsi`;
- no legacy `chosen { zmk,matrix-transform = ...; }`: this shield selects the
  physical layout instead;
- an intentional unlock binding: `&studio_unlock` is on the SYS layer's third
  bottom-row binding.

The first left firmware containing these settings must be built and physically
flashed once. Studio cannot add its own firmware support to an older image.

## Pairing topology

Pair **Singularity/left only** with the computer. Never pair the right half with
the computer; it is a peripheral of the left half.

The firmware keeps this name static. An older dynamic `Keyball39` value may be
stored in controller settings from previous firmware, but static naming prevents
that persisted value from overriding `Singularity` after an upgrade.

Desktop Bluetooth settings are the simplest route. The equivalent BlueZ flow is:

```text
bluetoothctl
power on
scan on
# wait for Singularity and note its address
pair <address>
trust <address>
connect <address>
scan off
quit
```

Do not copy an address into this document: it belongs to the physical controller
and must be discovered locally. If `Singularity` is not advertising, wake the
left half and use `BT_SEL 0` from the SYS layer. Use `BT_CLR` only when deliberately
removing that profile's stored bond; clearing it requires pairing again.

## Runtime editing procedure

1. Pair and connect the left half over Bluetooth.
2. Open <https://zmk.studio/> in Chrome or Edge on Linux, or use the official
   native app from <https://zmk.studio/download>.
3. Choose the Bluetooth device named `Singularity`.
4. Unlock Studio on the keyboard: hold the base-layer `Enter/SYS` layer-tap key,
   then press the left inner thumb position that is `Mod/Alt` on the base layer.
   In source, this resolves to `&lt SYS ENTER` + the SYS-layer
   `&studio_unlock` binding.
5. Change and save bindings. The keyboard remains usable while the runtime
   keymap is changed.

If the machine is connected to the keyboard through both USB and Bluetooth,
select the same ZMK output as the Studio transport. For Bluetooth Studio, keep
BLE output active; the SYS-layer `&out OUT_TOG` binding switches USB/BLE output.

## What Studio can change at the pinned ZMK generation

Supported without flashing:

- bindings on existing layers;
- predefined and already-defined user behaviors;
- layer names, order, and enabled state within layers already present in the
  devicetree keymap;
- selection among physical layouts already compiled into firmware.

Still source + build + flash:

- defining a new behavior;
- changing hold-tap, tap-dance, macro, or other behavior properties;
- defining combos;
- adding more layers than are compiled into the keymap;
- defining a new physical layout;
- trackball, display, BLE, power, split, Kconfig, or devicetree changes;
- installing new firmware.

The project currently has eight compiled layers, so Studio can edit those eight;
there are no reserved extra layers.

## Persistence and Git source of truth

Studio saves runtime keymap settings to the left controller's persistent flash.
Once runtime changes exist, flashing firmware with a modified `.keymap` does not
make that source keymap active automatically. ZMK's documented rule is to use
**Restore Stock Settings** in Studio before expecting the newly flashed
`config/keyball39.keymap` to become active.

Use this experiment loop:

1. make a bounded binding experiment in Studio;
2. type with it and decide to retain or revert it;
3. for a retained change, reproduce it in `config/keyball39.keymap`;
4. build and flash the left image;
5. choose **Restore Stock Settings** in Studio so the flashed source becomes
   authoritative again.

This avoids an invisible production keymap that exists only in controller flash.
Current Studio documentation lists keymap import/export as planned rather than
supported, so do not treat Studio storage as a version-control format.

## Security boundary

Firmware locking requires the physical `&studio_unlock` action before writes.
The pinned default also locks on disconnect and after an idle timeout. Studio
changes only the keyboard's compiled runtime-editable settings; it is not a
general Bluetooth firmware update channel.
