# Hardware

## Photograph

![Singularity Keyball39](assets/keyball39.jpg)

The documentation copy is rotated and stripped of metadata for predictable
rendering. The original file supplied on 2026-08-11 remains at the repository
root as `photo_2026-08-11_19-54-38.jpg`.

## Configured hardware

- Keyboard: 39-key wireless Keyball39 split.
- Controllers: two nice!nano v2 boards using nRF52840.
- Split role: left central, right peripheral.
- Host connection: left over Bluetooth for daily use; USB is also enabled.
- Trackball: PMW3610 on the left half over SPI, using badjeff's
  `pixart,pmw3610-alt` driver fork; CPI 1000 and X-axis inversion are set in the
  left overlay.
- Matrix: four rows by twelve columns, `col2row`, with 39 positions selected by
  the matrix transform.
- Power: deep sleep/soft-off is enabled by the project configuration.

## Photograph observations

Observed directly from the supplied image:

- the trackball is physically on the left half;
- both halves have nice!nano-format controllers and installed rectangular display
  modules;
- the left display is rendering layer/status content while the right display is
  blank in this photograph;
- keycaps carry QWERTY-style legends; the firmware base layer now uses standard
  QWERTY alphanumeric rows.

The build matrix includes `nice_view_adapter nice_view` for both halves, and the
installed panels visually match that setup.
`config/boards/shields/keyball_nano/keyball39.dtsi` also declares an SSD1306
128x32 OLED and initially chooses it. Verified local builds show that the later
nice!view overlays win: both generated `zephyr.dts` files choose
`zephyr,display = &nice_view`. The SSD1306 node remains dormant configuration.
The compiled precedence is known; the right panel's physical operation is not,
because it was blank in the photograph and was not exercised during this work.

## Physical layout definitions

There are two layout descriptions with different consumers:

- `config/boards/shields/keyball_nano/keyball39.dtsi` contains ZMK's native
  `zmk,physical-layout`. ZMK Studio requires this compiled layout.
- `config/keyball39.json` uses the `id`/`name`/`layouts`/`layout`/`sensors` shape
  used by nickcoutsos Keymap Editor's QMK/KLE-derived layout metadata. It is a
  visual/source-editing aid, not the runtime Studio layout.

Keep both descriptions synchronized when physical key positions change.

## Reset buttons

Each nice!nano has its own reset button. Double-tap the button on the half being
flashed to mount its `NICENANO` bootloader drive. A single tap is only a reboot.
See [Flashing and recovery](flashing-and-recovery.md).
