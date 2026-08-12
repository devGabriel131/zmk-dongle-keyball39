#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
VENV="$ROOT/.venv"
WEST="$VENV/bin/west"
SDK_DIR="$ROOT/tools/zephyr-sdk-0.17.0"
CCACHE_DIR="$ROOT/tools/ccache"
CCACHE_VERSION="4.13.6"
CCACHE_ARCHIVE="ccache-${CCACHE_VERSION}-linux-x86_64-musl-static.tar.xz"
CCACHE_SHA256="156ec57c5198cc849d92834023d09910b83dc5504c6cf405d09e6ae7b208a3e5"

cd "$ROOT"

if ! command -v uv >/dev/null 2>&1; then
    printf 'Missing uv. Install it from https://docs.astral.sh/uv/getting-started/installation/\n' >&2
    exit 1
fi

if [[ ! -x "$VENV/bin/python" ]]; then
    uv venv --python 3.12 "$VENV"
fi

uv pip install --python "$VENV/bin/python" \
    'pip==26.1.2' \
    'cmake==3.31.10' \
    'ninja==1.13.0' \
    'west==1.5.0'

export PATH="$VENV/bin:$PATH"

if [[ ! -f "$ROOT/.west/config" ]]; then
    "$WEST" init -l config
fi

"$WEST" update --narrow --fetch-opt=--depth=1
"$WEST" zephyr-export
"$WEST" packages pip --install

if [[ ! -x "$SDK_DIR/arm-zephyr-eabi/bin/arm-zephyr-eabi-gcc" ]]; then
    "$WEST" sdk install \
        --install-dir "$SDK_DIR" \
        --toolchains arm-zephyr-eabi
fi

if [[ ! -x "$CCACHE_DIR/ccache" ]]; then
    archive="$(mktemp)"
    trap 'rm -f "$archive"' EXIT
    curl --fail --location --output "$archive" \
        "https://github.com/ccache/ccache/releases/download/v${CCACHE_VERSION}/${CCACHE_ARCHIVE}"
    printf '%s  %s\n' "$CCACHE_SHA256" "$archive" | sha256sum --check --status
    mkdir -p "$CCACHE_DIR"
    tar --extract --xz --file "$archive" --strip-components=1 --directory "$CCACHE_DIR"
    rm -f "$archive"
    trap - EXIT
fi

printf '\nLocal ZMK toolchain ready.\n'
printf '  Python: %s\n' "$("$VENV/bin/python" --version 2>&1)"
printf '  West:   %s\n' "$("$WEST" --version)"
printf '  CMake:  %s\n' "$(cmake --version | sed -n '1p')"
printf '  Ninja:  %s\n' "$(ninja --version)"
printf '  SDK:    %s\n' "$SDK_DIR"
printf '  ccache: %s\n' "$("$CCACHE_DIR/ccache" --version | sed -n '1p')"
printf '\nBuild the daily-use central firmware with: scripts/build.sh left\n'
