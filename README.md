# Singularity — Keyball39 ZMK firmware

Singularity is a Bluetooth Keyball39 split: the left half is the central and
trackball host, and the right half connects only to the left.

![Singularity Keyball39](docs/assets/keyball39.jpg)

## Fast path

One-time native CachyOS setup:

```sh
scripts/setup.sh
```

Build and flash the daily-use left central:

```sh
scripts/build.sh left
scripts/flash.sh left
```

The left firmware enables ZMK Studio over Bluetooth. After that first physical
flash, supported key-binding experiments can be saved live from
<https://zmk.studio/> without rebuilding or rebooting the keyboard.

Start with [`docs/README.md`](docs/README.md) for the complete local build,
Bluetooth Studio, hardware, flashing/recovery, and dated research documentation.
