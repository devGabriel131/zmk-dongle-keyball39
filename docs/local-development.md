# Local development

The target workstation is CachyOS/Arch Linux. The primary build path is a native
West/Zephyr workspace inside this repository, not Nix and not a CI round trip.
The setup is user-local: it does not require root or modify system packages.

## One-time setup

From the repository root:

```sh
scripts/setup.sh
```

The script:

1. creates `.venv/` with CPython 3.12 through `uv`;
2. installs pinned West 1.5.0, CMake 3.31.10, and Ninja 1.13.0;
3. initializes this directory from `config/west.yml` and downloads the pinned
   West workspace;
4. installs Zephyr's Python packages;
5. installs only the ARM toolchain and host tools from Zephyr SDK 0.17.0 into
   `tools/zephyr-sdk-0.17.0/`;
6. downloads the official static ccache 4.13.6 binary, verifies its SHA-256, and
   places it under `tools/ccache/`.

`uv` is the only prerequisite not bootstrapped by the script. The workstation
already has it at `/usr/bin/uv`. Re-running setup is safe and updates the checked
out West projects to the revisions pinned in `config/west.yml`.

Why CPython 3.12: it is conservative for Zephyr 4.1's Python dependencies. The
workstation's system Python is newer and is deliberately not used for the build
environment.

Why CMake 3: ZMK's native setup documentation warns that some optional Zephyr
modules do not support CMake 4. The project pins a current CMake 3 release inside
the virtual environment instead of changing the system CMake.

## Daily build commands

Build the left central, which is the only image needed for normal keymap and
central configuration changes:

```sh
scripts/build.sh left
```

Other targets:

```sh
scripts/build.sh right   # right split peripheral
scripts/build.sh reset   # settings_reset.uf2
scripts/build.sh all     # left, then right
```

Artifacts are copied to stable names:

```text
firmware/keyball39_left.uf2
firmware/keyball39_right.uf2
firmware/settings_reset.uf2
```

### Measured on the target workstation

Observed 2026-08-11 with the pinned toolchain and warm source checkout:

| Operation | Wall time |
| --- | ---: |
| Initial left build | 10.49 s |
| Initial right build | 9.05 s |
| Initial settings-reset build | 5.22 s |
| Left build with no changed inputs | 0.32 s |
| Left build after touching the keymap input | 3.85 s |

The Studio-enabled left image used 439,312 bytes of flash and 125,234 bytes of
RAM. The right image used 319,636 bytes of flash and 87,392 bytes of RAM.
Generated artifact sizes were 879,104 bytes (left), 639,488 bytes (right), and
104,960 bytes (settings reset). These measurements are evidence for this exact
checkout and machine, not guarantees after dependency or feature changes.

The first build creates a dedicated CMake/Ninja directory under `build/`. Later
invocations call `west build -d build/<target>` and reuse the generated build
system and unchanged object files. Ninja uses all logical CPUs by default; set
`JOBS=<n>` to cap it. ccache is enabled during initial configuration and retains
compiler results across pristine rebuilds.

Inspect ccache without changing it:

```sh
tools/ccache/ccache --show-stats
```

Force a clean CMake regeneration only when board/shield/CMake state requires it:

```sh
PRISTINE=1 scripts/build.sh left
```

Do not make pristine builds the daily path. They throw away the fastest cache.

## Which half needs a new image?

The central resolves the keymap. Binding, layer, macro, hold-tap, Bluetooth host,
and left trackball changes normally require only the left image. The right image
is needed for right-side matrix/peripheral configuration or when a ZMK/Zephyr
upgrade changes the split protocol. Recovery from stale split settings can
require both halves.

The first firmware containing ZMK Studio support must be flashed to the left.
After that, supported binding experiments can be saved over Bluetooth without a
build or flash. See [Bluetooth and ZMK Studio](bluetooth-studio.md).

## Flash

Once a target is built:

```sh
scripts/flash.sh left
```

The helper waits for the `NICENANO` bootloader volume and copies the correct UF2.
A human still has to connect USB and double-tap the reset button on the intended
half. Details and recovery steps are in
[Flashing and recovery](flashing-and-recovery.md).

## CI fallback

`.github/workflows/build.yml` invokes ZMK's reusable user-config build at the
same ZMK SHA as `config/west.yml`. CI produces all entries from `build.yaml`.
Use it to confirm reproducibility or if the local workspace is unavailable; it
is deliberately not the daily edit loop.

## Nix status

`flake.nix` and `flake.lock` are legacy. This CachyOS workstation is not a Nix
host. Do not spend edit-loop time on `nix build`; retire the files only after the
native path is proven and with an explicit deletion decision.
