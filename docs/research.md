# Research log

Checked 2026-08-11. Prefer the pinned source and version-matched documentation
below over remembered ZMK behavior.

## Findings and decisions

### Pinned firmware generation

`config/west.yml` pins ZMK to
`ead91ca094c6cd778574f73b9ae011ddab611c66`, a 2026-05-04 upstream commit. That
ZMK manifest pins Zephyr to `v4.1.0+zmk-fixes`, whose required SDK version is
0.17.0. The local scripts keep these versions aligned instead of building an
arbitrary current `main`.

Decision: preserve the ZMK SHA until an explicit upgrade is built and tested on
both halves. The PMW3610 module currently tracks badjeff's `main`, which is less
reproducible than the ZMK pin and remains an upgrade risk.

### Fastest keymap iteration

Current ZMK Studio supports live keymap changes while the keyboard remains in
use and supports BLE from Linux web/native clients. At the pinned firmware,
`CONFIG_ZMK_STUDIO=y` selects RPC on the split central and the Studio Kconfig
enables its BLE GATT transport by default when ZMK BLE is present.

Decision: enable Studio only through the left shield configuration, add a
physical unlock binding, and use BLE Studio for bounded binding experiments.
The durable configuration remains `config/keyball39.keymap` because Studio's
runtime settings persist in controller flash and current import/export is not a
supported source-control workflow.

Studio is not Bluetooth firmware flashing. Behavior definitions, advanced
properties, combos, hardware config, and new firmware still require a build and
UF2 flash.

### Native workstation loop

Initial workstation audit found `uv` and Python but no West, CMake, Ninja,
ccache, Zephyr SDK compiler, Docker, or Podman on `PATH`. The Bluetooth controller
was powered and pairable. No paired device named `Singularity` was visible during
the audit, so the BLE runtime path cannot be physically exercised until the left
half is awake and advertising.

Decision: bootstrap a repository-local native environment without root. Use
CPython 3.12, CMake 3.31, Ninja, West, ARM-only Zephyr SDK 0.17.0, a verified
static ccache binary, one persistent build directory per target, and Ninja's
parallel build. CI remains a reproducibility fallback.

### Keymap GUI identity

`config/keyball39.json` matches nickcoutsos Keymap Editor's custom layout
metadata: a QMK `info.json`/KLE-derived format using `layouts` and per-key
`row`/`col` visual positions. Keymap Editor edits source files and is useful when
a visual source editor is desired, but it does not remove the build/flash step.
ZMK Studio uses the separate native physical layout compiled from the shield
DTS and edits runtime settings.

Decision: ZMK Studio is the shortest experiment loop; Keymap Editor is an
optional visual source-editing loop. Do not conflate their two layout formats.

### Photograph and display

The supplied photograph confirms a left-side trackball and installed display
modules on both halves. The left panel displays content. The CI/local shield list
adds `nice_view_adapter nice_view`, while the Keyball DTS also chooses an SSD1306
OLED.

Build verification generated `zephyr.dts` for both halves. In both files the
final chosen display is `&nice_view`; the later nice!view overlays override the
Keyball DTS's earlier SSD1306 choice. The right physical panel was not exercised,
so its blank state in the photograph is still unexplained.

Decision: document the compiled precedence but do not delete the dormant SSD1306
node as part of build/Studio work. Test both physical panels before display
cleanup.

## Primary sources

- [Pinned ZMK commit](https://github.com/zmkfirmware/zmk/commit/ead91ca094c6cd778574f73b9ae011ddab611c66)
- [Pinned ZMK manifest and Zephyr revision](https://github.com/zmkfirmware/zmk/blob/ead91ca094c6cd778574f73b9ae011ddab611c66/app/west.yml)
- [ZMK Studio feature and build requirements](https://zmk.dev/docs/features/studio)
- [ZMK Studio RPC transports](https://zmk.dev/docs/development/studio-rpc-protocol)
- [Pinned Studio Kconfig, including default BLE transport](https://github.com/zmkfirmware/zmk/blob/ead91ca094c6cd778574f73b9ae011ddab611c66/app/src/studio/Kconfig)
- [ZMK native setup](https://zmk.dev/docs/development/local-toolchain/setup/native)
- [ZMK local build, split directories, and incremental builds](https://zmk.dev/docs/development/local-toolchain/build-flash)
- [Zephyr 4.1 getting started and `west sdk install`](https://docs.zephyrproject.org/4.1.0/develop/getting_started/index.html)
- [Keymap Editor layout format](https://github.com/nickcoutsos/keymap-editor/wiki/Defining-keyboard-layouts)
- [Official ccache 4.13.6 release](https://github.com/ccache/ccache/releases/tag/v4.13.6)

## Verification record

Observed on 2026-08-11:

- repository-local setup completed with Python 3.12.13, West 1.5.0, CMake
  3.31.10, Ninja 1.13.0, Zephyr SDK 0.17.0, and ccache 4.13.6;
- the left firmware built in 10.49 s, used 439,312 bytes flash/125,234 bytes RAM,
  and produced an 879,104-byte UF2 with SHA-256
  `6470d3f692eac28da46db085801f25fb3369bf4f6a70841ef76e5ba1f8bb4c8f`;
- its generated Kconfig has Studio locking, BLE transport, UART transport, and
  keymap settings storage enabled; its generated DTS contains the physical
  layout and the SYS-layer `&studio_unlock` binding;
- the right firmware built in 9.05 s, used 319,636 bytes flash/87,392 bytes RAM,
  and produced a 639,488-byte UF2 with SHA-256
  `15e36056fa601992920eb2cdb1b6308e49b36ebcdcd85ac2e8ad1108cb62044b`;
- settings reset built in 5.22 s and produced a 104,960-byte UF2 with SHA-256
  `1157700553f4a6ddc703d3dd4e140c631c3ca19dedbea15eb2b6973b219af7a2`;
- a no-change left rebuild took 0.32 s; touching the keymap input triggered a
  complete CMake/devicetree relink path in 3.85 s;
- `scripts/flash.sh left` found the built artifact and waited for `NICENANO`,
  then timed out as expected because no physical reset double-tap occurred;
- a 10-second BlueZ scan found no advertising device named `Singularity`.

The remaining physical proof is to flash the left, pair it, unlock Studio, and
save a test binding. That requires the keyboard to be awake plus the owner's
reset-button and pairing actions; it cannot be completed from an unadvertised,
unmounted device.

## Known build warnings

The successful builds still report migration warnings: the legacy
`config/boards` shield location, deprecated devicetree `label` properties,
deprecated `KSCAN`, the right peripheral inheriting an inapplicable default USB
assignment, and an empty PMW3610 library target on the right. None prevented UF2
generation. Treat them as future source migrations, not reasons to suppress
warnings or block the fast loop.
