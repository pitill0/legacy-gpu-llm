#!/bin/sh

set -eu

PROJECT_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
DEFAULT_PROFILE="$PROJECT_ROOT/profiles/nvidia/pascal/gtx-1060-6gb/profile.env"
PROFILE=${PROFILE:-$DEFAULT_PROFILE}

fail() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

info() {
    printf '==> %s\n' "$*"
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || fail "required command not found: $1"
}

load_profile() {
    [ -r "$PROFILE" ] || fail "profile not readable: $PROFILE"

    # profile.env is project-controlled shell syntax. Environment variables set
    # by the caller take precedence over profile defaults.
    ORIGINAL_IMAGE_NAME=${IMAGE_NAME-}
    ORIGINAL_CUDA_ARCHITECTURES=${CUDA_ARCHITECTURES-}
    ORIGINAL_N_GPU_LAYERS=${N_GPU_LAYERS-}
    ORIGINAL_CONTEXT_SIZE=${CONTEXT_SIZE-}
    ORIGINAL_FLASH_ATTENTION=${FLASH_ATTENTION-}
    ORIGINAL_BATCH_SIZE=${BATCH_SIZE-}
    ORIGINAL_UBATCH_SIZE=${UBATCH_SIZE-}
    ORIGINAL_GPU_DEVICE=${GPU_DEVICE-}
    ORIGINAL_SYSTEM_PROMPT=${SYSTEM_PROMPT-}

    # shellcheck disable=SC1090
    . "$PROFILE"

    [ -z "$ORIGINAL_IMAGE_NAME" ] || IMAGE_NAME=$ORIGINAL_IMAGE_NAME
    [ -z "$ORIGINAL_CUDA_ARCHITECTURES" ] || CUDA_ARCHITECTURES=$ORIGINAL_CUDA_ARCHITECTURES
    [ -z "$ORIGINAL_N_GPU_LAYERS" ] || N_GPU_LAYERS=$ORIGINAL_N_GPU_LAYERS
    [ -z "$ORIGINAL_CONTEXT_SIZE" ] || CONTEXT_SIZE=$ORIGINAL_CONTEXT_SIZE
    [ -z "$ORIGINAL_FLASH_ATTENTION" ] || FLASH_ATTENTION=$ORIGINAL_FLASH_ATTENTION
    [ -z "$ORIGINAL_BATCH_SIZE" ] || BATCH_SIZE=$ORIGINAL_BATCH_SIZE
    [ -z "$ORIGINAL_UBATCH_SIZE" ] || UBATCH_SIZE=$ORIGINAL_UBATCH_SIZE
    [ -z "$ORIGINAL_GPU_DEVICE" ] || GPU_DEVICE=$ORIGINAL_GPU_DEVICE
    [ -z "$ORIGINAL_SYSTEM_PROMPT" ] || SYSTEM_PROMPT=$ORIGINAL_SYSTEM_PROMPT

    export IMAGE_NAME CUDA_ARCHITECTURES N_GPU_LAYERS CONTEXT_SIZE
    export FLASH_ATTENTION BATCH_SIZE UBATCH_SIZE GPU_DEVICE SYSTEM_PROMPT
}

ensure_image() {
    require_command podman
    podman image exists "$IMAGE_NAME" || fail "container image not found: $IMAGE_NAME (run ./scripts/build first)"
}
