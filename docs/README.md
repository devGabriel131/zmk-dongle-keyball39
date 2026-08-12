# Singularity documentation

![Singularity Keyball39](assets/keyball39.jpg)

Singularity is a 39-key Keyball39 split running ZMK on two nice!nano v2
controllers. The left half owns the trackball, acts as the split central, and is
the only half paired with the computer. The right half is a split peripheral.

```text
computer <-- Bluetooth or USB --> left central <-- split BLE --> right peripheral
```

The firmware base layer now uses standard QWERTY alphanumeric rows, matching
the letter legends. Thumb keys retain the Keyball39's custom modifiers and layers.

## Choose the shortest update loop

| Change | Fastest path | Rebuild | Physical flash |
| --- | --- | --- | --- |
| Try different key bindings on existing layers | ZMK Studio over Bluetooth | No | No |
| Rename/reorder an existing layer | ZMK Studio over Bluetooth | No | No |
| Change tap-dance, macro, hold-tap, combo, timeout, or firmware behavior definitions | Edit source, then `scripts/build.sh left` | Left | Left |
| Change left trackball, central Bluetooth, or left shield configuration | `scripts/build.sh left` | Left | Left |
| Change right matrix/peripheral configuration | `scripts/build.sh right` | Right | Right |
| Upgrade ZMK/Zephyr or recover broken split pairings | Build and flash the affected halves; often both | Usually both | Usually both |

ZMK Studio modifies the stored runtime keymap, not the firmware image. It is the
lowest-downtime experiment loop, but accepted changes still need to be copied
back into `config/keyball39.keymap` so Git remains the durable source of truth.
See [Bluetooth and ZMK Studio](bluetooth-studio.md) for the persistence rule.

## Documents

- [Local development](local-development.md) — native CachyOS setup, cached builds,
  artifacts, and CI fallback.
- [Bluetooth and ZMK Studio](bluetooth-studio.md) — pairing, runtime editing,
  unlock gesture, capability boundaries, and source-of-truth discipline.
- [Flashing and recovery](flashing-and-recovery.md) — reset-button gateways,
  automated UF2 copy, and settings reset.
- [Hardware](hardware.md) — observed keyboard, controllers, displays, matrix,
  trackball, and topology.
- [Research log](research.md) — dated findings, decisions, unknowns, and primary
  sources.

## Authoritative project files

- `config/keyball39.keymap`: factory keymap and behavior definitions.
- `config/keyball39.conf`: global ZMK configuration.
- `config/boards/shields/keyball_nano/`: hardware and per-half configuration.
- `config/west.yml`: pinned ZMK and external driver revisions.
- `build.yaml`: CI build matrix.
- `scripts/setup.sh`, `scripts/build.sh`, `scripts/flash.sh`: local fast path.

Generated state is intentionally untracked: `.venv/`, `.west/`, `zmk/`,
`zephyr/`, `modules/`, `tools/`, `build/`, and `firmware/`.
