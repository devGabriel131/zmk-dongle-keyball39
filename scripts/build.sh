#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
WEST="$ROOT/.venv/bin/west"
SDK_DIR="$ROOT/tools/zephyr-sdk-0.17.0"
CCACHE="$ROOT/tools/ccache/ccache"
BOARD='nice_nano@2.0.0//zmk'
TARGET="${1:-left}"

if [[ ! -x "$WEST" || ! -x "$SDK_DIR/arm-zephyr-eabi/bin/arm-zephyr-eabi-gcc" ]]; then
    printf 'Local toolchain is incomplete. Run scripts/setup.sh first.\n' >&2
    exit 1
fi

export PATH="$ROOT/.venv/bin:$PATH"
export ZEPHYR_SDK_INSTALL_DIR="$SDK_DIR"
export CMAKE_BUILD_PARALLEL_LEVEL="${JOBS:-$(nproc)}"
export CCACHE_BASEDIR="$ROOT"

build_target() {
    local name="$1"
    local shield="$2"
    local artifact="$3"
    local snippet="${4:-}"
    local build_dir="$ROOT/build/$name"
    local -a configure_args

    configure_args=(
        -s "$ROOT/zmk/app"
        -d "$build_dir"
        -b "$BOARD"
    )

    if [[ -n "$snippet" ]]; then
        configure_args+=(-S "$snippet")
    fi

    configure_args+=(
        --
        "-DZMK_CONFIG=$ROOT/config"
        "-DSHIELD=$shield"
    )

    if [[ -x "$CCACHE" ]]; then
        configure_args+=("-DCMAKE_C_COMPILER_LAUNCHER=$CCACHE")
    fi

    if [[ "${PRISTINE:-0}" == 1 ]]; then
        "$WEST" build --pristine=always "${configure_args[@]}"
    elif [[ -f "$build_dir/build.ninja" ]]; then
        "$WEST" build -d "$build_dir"
    else
        "$WEST" build "${configure_args[@]}"
    fi

    mkdir -p "$ROOT/firmware"
    cp "$build_dir/zephyr/zmk.uf2" "$ROOT/firmware/$artifact"
    printf '\nReady: firmware/%s\n' "$artifact"
    sha256sum "$ROOT/firmware/$artifact"
}

case "$TARGET" in
    left)
        build_target left 'keyball39_left nice_view_adapter nice_view' keyball39_left.uf2 studio-rpc-usb-uart
        ;;
    right)
        build_target right 'keyball39_right nice_view_adapter nice_view' keyball39_right.uf2
        ;;
    reset)
        build_target settings-reset settings_reset settings_reset.uf2
        ;;
    all)
        build_target left 'keyball39_left nice_view_adapter nice_view' keyball39_left.uf2 studio-rpc-usb-uart
        build_target right 'keyball39_right nice_view_adapter nice_view' keyball39_right.uf2
        ;;
    *)
        printf 'Usage: %s [left|right|reset|all]\n' "$0" >&2
        exit 2
        ;;
esac
