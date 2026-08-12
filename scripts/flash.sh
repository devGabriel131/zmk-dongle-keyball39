#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-}"
SIDE="${2:-}"
WAIT_SECONDS="${WAIT_SECONDS:-90}"

firmware_for() {
    case "$1" in
        left) printf '%s\n' "$ROOT/firmware/keyball39_left.uf2" ;;
        right) printf '%s\n' "$ROOT/firmware/keyball39_right.uf2" ;;
        reset) printf '%s\n' "$ROOT/firmware/settings_reset.uf2" ;;
        *) return 2 ;;
    esac
}

wait_for_bootloader() {
    local deadline=$((SECONDS + WAIT_SECONDS))
    local attempted_device=""
    local device
    local mountpoint

    while (( SECONDS < deadline )); do
        mountpoint="$(findmnt --raw --noheadings --source LABEL=NICENANO --output TARGET 2>/dev/null || true)"
        if [[ -n "$mountpoint" ]]; then
            printf '%s\n' "$mountpoint"
            return 0
        fi

        device="$(findfs LABEL=NICENANO 2>/dev/null || true)"
        if [[ -n "$device" && "$device" != "$attempted_device" ]]; then
            attempted_device="$device"
            if command -v udisksctl >/dev/null 2>&1; then
                printf 'Found %s; mounting it with udisksctl...\n' "$device" >&2
                udisksctl mount --block-device "$device" >/dev/null 2>&1 || true
            fi
        fi

        sleep 0.25
    done

    printf 'Timed out waiting for a mounted NICENANO bootloader drive.\n' >&2
    return 1
}

wait_for_unmount() {
    while findmnt --raw --noheadings --source LABEL=NICENANO --output TARGET >/dev/null 2>&1; do
        sleep 0.25
    done
}

copy_firmware() {
    local file="$1"
    local mountpoint

    if [[ ! -f "$file" ]]; then
        printf 'Missing %s. Build it first.\n' "$file" >&2
        exit 1
    fi

    printf 'Double-tap reset on the intended half; waiting for NICENANO...\n' >&2
    mountpoint="$(wait_for_bootloader)"
    cp "$file" "$mountpoint/"
    sync -f "$mountpoint" 2>/dev/null || true
    printf 'Copied %s. The controller will reboot automatically.\n' "$(basename "$file")"
}

case "$MODE" in
    left|right|reset)
        copy_firmware "$(firmware_for "$MODE")"
        ;;
    recover)
        if [[ "$SIDE" != left && "$SIDE" != right ]]; then
            printf 'Usage: %s recover [left|right]\n' "$0" >&2
            exit 2
        fi
        copy_firmware "$(firmware_for reset)"
        wait_for_unmount
        printf '\nSettings cleared. The normal firmware must be restored now.\n' >&2
        copy_firmware "$(firmware_for "$SIDE")"
        ;;
    *)
        printf 'Usage: %s [left|right|reset|recover left|recover right]\n' "$0" >&2
        exit 2
        ;;
esac
