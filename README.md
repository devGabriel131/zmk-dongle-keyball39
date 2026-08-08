# Keyball39 ZMK firmware — Bluetooth split

This branch does not require a dongle. The left half is the central device and
connects directly to the computer over Bluetooth (or USB); the right half
connects wirelessly to the left.

## Build without Nix

This branch includes a GitHub Actions build, so no local firmware toolchain is
required. Commit and push the added files:

```sh
git add build.yaml .github/workflows/build.yml README.md
git commit -m "ci: add non-Nix Bluetooth firmware build"
git push
```

Open the repository's **Actions** tab, select **Build ZMK firmware**, and wait
for it to finish. Download and unzip the `firmware` artifact. It contains:

- `keyball39_left.uf2` — Bluetooth/USB central
- `keyball39_right.uf2` — wireless peripheral
- `settings_reset.uf2` — clears saved pairing/settings

## Flash and pair

1. Double-press reset on the left controller and copy `keyball39_left.uf2` to
   the USB drive that appears.
2. Double-press reset on the right controller and copy
   `keyball39_right.uf2` to it.
3. Power both halves on. Pair the **left half** with the computer from its
   Bluetooth settings. Do not pair the right half separately.

If the halves do not reconnect, flash `settings_reset.uf2` to both halves, then
immediately flash each half's normal firmware again. This erases existing
Bluetooth pairings.

## Local build (optional)

ZMK also supports Docker/Podman and native West/Zephyr toolchains. Once one is
installed, initialize the workspace with:

```sh
west init -l config
west update
west zephyr-export
```

Build the left central with:

```sh
west build -s zmk/app -d build/left \
  -b 'nice_nano@2.0.0//zmk' -- \
  -DZMK_CONFIG="$PWD/config" \
  -DSHIELD='keyball39_left nice_view_adapter nice_view'
```

The output is `build/left/zephyr/zmk.uf2`. For the right half, use
`build/right` and `keyball39_right` instead.
