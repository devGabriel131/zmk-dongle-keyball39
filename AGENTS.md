# Singularity — Keyball39 ZMK Firmware

**Singularity** is the project name for this build. The hardware is a **Keyball39**
— 39-key wireless split keyboard with an integrated trackball (based on
Yowkees/keyball) — and the firmware advertises over Bluetooth as `Singularity`.
This repo is a *ZMK user config* (shields + keymap + build glue), not the ZMK
source tree; upstream ZMK is pulled in via `config/west.yml`. "Keyball39" remains
the hardware/shield identity (shield ids, board files, and build targets keep that
name); "Singularity" is the project + advertised device name.

## Mission
Keep a keyboard I actually type on daily working reliably, and evolve it toward a
riced, Vim-first workflow: tune the keymap, drive a live keyboard-layer UI, log
input to hunt down error-prone keys, and iterate on configs as fast as the
hardware flash loop allows.

## Hardware
- Controllers: 2x **nice!nano v2** (nRF52840), one per half.
- Trackball: **PMW3610** optical sensor on the **left** half, over SPI. Driver is
  badjeff's `pixart,pmw3610-alt` fork (pinned in `west.yml`), CPI 1000, `invert-x`.
- Display: on-board OLED (`keyball39.dtsi` chooses an SSD1306 128x32; build shield
  also layers `nice_view_adapter nice_view`).
- Matrix: 4 rows x 12 cols, `col2row`, defined in `keyball39.dtsi`.

## Topology & connectivity (current `no-dongle` branch)
- **Left half = BLE central.** Talks to the computer over **Bluetooth** (USB also
  wired but BT is the daily path). Hosts the trackball listener locally.
- **Right half = BLE peripheral.** Connects only to the left half, never to the
  computer directly.
- Chain: `computer -> left -> right`. Pair only the left half.
- The repo/remote is still named `...dongle...` for historical reasons; the active
  branch **dropped the dongle** (see `git log`: "drop dongle, restore left-central").
  `origin/dongle` still holds the old dongle-based setup.

## Keymap (`config/keyball39.keymap`)
- Base layout is **Colemak** (`default_layer` labeled `COLEMAK`) — **not QWERTY**.
- 8 layers: `DEFAULT/COLEMAK`, `ALT`, `SYS`, `MOD`, `MOUSE`, `SCROLL`, `SNIPE`, `PLAIN`.
- Number row via **tap-dances** (letter on tap, digit on double-tap): `td_q..td_o`.
- `td_shift` tap-dance: shift / `mo ALT` / compose. `lm` = layer-mod macro.
- Trackball modes (wired in `keyball39_left.overlay`): automouse activates `MOUSE`
  on movement (720ms timeout), `SCROLL` maps XY->wheel, `SNIPE` scales to 1/4 speed.
- BT/USB output toggle (`&out OUT_TOG`) + `&bt` controls live on the `SYS` layer.
- Tuning: hold-tap `tapping-term-ms = 160`, `lt` balanced / `mt` tap-preferred.

## Repo layout
- `config/keyball39.keymap` — keymap, behaviors, macros, tap-dances.
- `config/keyball39.conf` — global Kconfig (BLE tuning, deep sleep, mouse, display).
- `config/west.yml` — pins upstream `zmkfirmware/zmk` to a known-good SHA + pmw3610 driver.
- `config/keyball39.json` — physical-layout descriptor (see GUI note below).
- `config/boards/shields/keyball_nano/` — shield: `.dtsi`, `_left/_right.overlay`,
  `.conf`, `Kconfig.*`. Left overlay owns the trackball/SPI + soft-off wakeup wiring.
- `build.yaml` + `.github/workflows/build.yml` — CI build matrix (left/right/settings_reset).
- `flake.nix` / `flake.lock` — legacy Nix build path (Nix host only; not the CachyOS workstation).

## Build & flash
The daily machine is **CachyOS (Arch-based), Wayland/Hyprland — NOT a Nix host**,
so the local build must run on a **native West/Zephyr toolchain**, not `nix`.
The `flake.nix` path is stale for this workstation and should be replaced/retired.

- **Fast (local, target path — needs setup):** native West/Zephyr on CachyOS.
  Install the Zephyr SDK + `west` (Arch/AUR), then:
  `west init -l config && west update && west zephyr-export`, and build each half
  with `west build -s zmk/app -d build/left -b 'nice_nano@2.0.0//zmk' --
  -DZMK_CONFIG="$PWD/config" -DSHIELD='keyball39_left nice_view_adapter nice_view'`
  (repeat with `build/right` + `keyball39_right`). Output: `build/<side>/zephyr/zmk.uf2`.
  Speed the loop with `ccache` + parallel jobs; this is the "max-performance local
  build" goal — keep the flash cycle off the CI round-trip. Docker/Podman is the
  fallback if the native SDK is painful.
- **Legacy (Nix):** `nix run` / `nix build .#{left,right,settings_reset}` via
  `lilyinstarlight/zmk-nix` (bump `commonHash` when `west.yml` changes). Only usable
  on a Nix host — not this machine.
- **Slow (CI):** push -> GitHub Actions "Build ZMK firmware" -> download+unzip the
  `firmware` artifact. Reusable workflow pinned to the same ZMK SHA as `west.yml`.
- **Artifacts:** `keyball39_left.uf2`, `keyball39_right.uf2`, `settings_reset.uf2`.
- **Flash:** enter the bootloader (see gateway below) -> copy the half's UF2 to the
  mounted USB drive. If halves won't reconnect, flash `settings_reset.uf2` to both
  then reflash normal firmware.

### Reset-button gateway (WHEN to press the board button)
The board button is the nice!nano **reset button**, one per half. There is **no**
keymap bootloader binding (no `&bootloader`/`&sys_reset` in `keyball39.keymap`), so
this physical button is the **only** way into flash mode. Press it at these gateways:

- **To flash any firmware:** **double-tap** the reset button (~within 0.5 s) on the
  half being flashed. A USB mass-storage drive mounts (`NICENANO`) — drag the `.uf2`
  onto it; the board reboots into the new firmware on its own. A **single tap = plain
  reboot**, not flash mode.
- **Per half, separately:** flashing left needs left's double-tap; flashing right
  needs right's double-tap. One drive at a time.
- **Settings reset = two gateways per half:** double-tap -> copy `settings_reset.uf2`,
  then immediately double-tap **again** -> copy the normal `*.uf2`. Clears BLE pairings.
- **If a double-tap doesn't mount the drive:** the board may be asleep/soft-off (deep
  sleep is enabled, 30 min idle) — tap once to wake, then double-tap for bootloader.

## Aesthetic direction (ricing)
- Theme: **Ciri (The Witcher) in a cyberpunk setting** — cyberpunk-extra, neon/riced.
- "Speed is ricing" — snappy config iteration and low-latency feel are part of the look.
- Applies to any on-device layer UI and to companion desktop/Hypr theming.

## Roadmap / desired features
- **Hyprvim in tandem:** evolve the keymap alongside a Vim-style Hyprland workflow so
  keyboard layers and WM navigation reinforce each other.
- **Keyboard layer UI:** live on-screen (and/or on-device display) indicator of the
  active layer, cyberpunk-styled.
- **Input logging -> fewer backspaces:** capture keystrokes to measure error/backspace
  rate and drive keymap changes that reduce corrections. Keep any logging local,
  consented, and inspectable.
- **Native CachyOS build loop:** stand up the native West/Zephyr toolchain (Zephyr
  SDK + `west`, `ccache`, parallel jobs) so config changes flash fast without CI or
  Nix. Retire `flake.nix` once the native path is proven.

## Open questions / TODO
- **Keymap GUI:** the `config/keyball39.json` physical-layout format matches
  **nickcoutsos/keymap-editor** (`info.json`-style: `id`/`name`/`layouts`/`layout`/
  `sensors`). Likely the "GUI project" whose name was forgotten — confirm before relying on it.
- **Layout picture:** hint mentioned a layout image "in repo" — none present. Add one
  (or a generated layer diagram) if a visual reference is wanted.
- **Display duality (UNRESOLVED):** dtsi selects an SSD1306 OLED while the build shield
  also pulls `nice_view`. Owner cannot confirm the installed panel yet — do not touch
  display config until confirmed.
