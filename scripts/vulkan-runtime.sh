#!/bin/sh

# Shared Vulkan container runtime selection.
#
# VULKAN_RUNTIME names a profile under profiles/vulkan. The default preserves
# the maintainer-tested NVIDIA CDI path. mesa-dri is a candidate profile and
# must remain labelled unverified until contributor evidence is reviewed.

VULKAN_SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
VULKAN_PROJECT_ROOT=$(CDPATH= cd -- "$VULKAN_SCRIPT_DIR/.." && pwd)

vulkan_fail() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

load_vulkan_runtime() {
    VULKAN_RUNTIME=${VULKAN_RUNTIME:-nvidia-cdi}
    VULKAN_PROFILE=${VULKAN_PROFILE:-$VULKAN_PROJECT_ROOT/profiles/vulkan/$VULKAN_RUNTIME.env}

    [ -r "$VULKAN_PROFILE" ] ||
        vulkan_fail "Vulkan runtime profile not found: $VULKAN_PROFILE"

    # Profiles are project-controlled shell syntax.
    # shellcheck disable=SC1090
    . "$VULKAN_PROFILE"

    : "${VULKAN_RUNTIME_KIND:?profile must set VULKAN_RUNTIME_KIND}"
    : "${VULKAN_DEVICE:?profile must set VULKAN_DEVICE}"

    if [ "$VULKAN_RUNTIME_KIND" = mesa-dri ] &&
       [ "$VULKAN_DEVICE" = auto ]; then
        VULKAN_DEVICE=
        for candidate in /dev/dri/renderD*; do
            if [ -c "$candidate" ]; then
                VULKAN_DEVICE=$candidate
                break
            fi
        done
        [ -n "$VULKAN_DEVICE" ] ||
            vulkan_fail "no /dev/dri/renderD* device was found"
    fi

    export VULKAN_RUNTIME VULKAN_PROFILE VULKAN_RUNTIME_KIND VULKAN_DEVICE
}

print_vulkan_runtime() {
    printf 'Runtime profile: %s\n' "$VULKAN_RUNTIME"
    printf 'Runtime kind: %s\n' "$VULKAN_RUNTIME_KIND"
    printf 'Device mapping: %s\n' "$VULKAN_DEVICE"
}

vulkan_fix_output_ownership() {
    [ "$(id -u)" -eq 0 ] || return 0
    [ -n "${SUDO_UID:-}" ] || return 0
    [ -n "${SUDO_GID:-}" ] || return 0

    for path in "$@"; do
        [ -e "$path" ] || continue
        if ! chown "$SUDO_UID:$SUDO_GID" "$path"; then
            printf 'warning: could not restore ownership of %s to %s:%s\n' \
                "$path" "$SUDO_UID" "$SUDO_GID" >&2
        fi
    done
}

vulkan_podman_run() {
    case "$VULKAN_RUNTIME_KIND" in
        nvidia-cdi)
            podman run --rm \
                --device "$VULKAN_DEVICE" \
                --security-opt=label=disable \
                --env NVIDIA_DRIVER_CAPABILITIES="${NVIDIA_DRIVER_CAPABILITIES:-graphics,utility}" \
                "$@"
            ;;
        mesa-dri)
            [ -e "$VULKAN_DEVICE" ] ||
                vulkan_fail "Mesa/DRI device path not found: $VULKAN_DEVICE"

            podman run --rm \
                --device "$VULKAN_DEVICE" \
                --security-opt=label=disable \
                --group-add "${VULKAN_GROUP_ADD:-keep-groups}" \
                "$@"
            ;;
        *)
            vulkan_fail "unsupported VULKAN_RUNTIME_KIND: $VULKAN_RUNTIME_KIND"
            ;;
    esac
}
