#!/usr/bin/env bash
set -euo pipefail

# Passwordless ext4 image format + mount via udisks2 (for active desktop sessions).
# Formats in ~2s using lazy_itable_init + root_owner so no sudo is required at all.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
IMG_PATH="${IMG_PATH:-$ROM_ROOT/build_workspace.img}"
IMG_SIZE="${IMG_SIZE:-340G}"
LABEL="${LABEL:-ONESPOT_BUILD}"
MOUNT_POINT="/run/media/$USER/$LABEL"

if mountpoint -q "$MOUNT_POINT"; then
    echo "Already mounted at $MOUNT_POINT"
    df -h "$MOUNT_POINT"
    exit 0
fi

if [ ! -f "$IMG_PATH" ] || [ "${REFORMAT:-0}" = "1" ]; then
    rm -f "$IMG_PATH"
    echo "Creating $IMG_SIZE image at $IMG_PATH..."
    truncate -s "$IMG_SIZE" "$IMG_PATH"
    echo "Formatting ext4 (fast lazy init, owned by $USER)..."
    mkfs.ext4 -F -m 1 \
        -O sparse_super,extent,has_journal \
        -E "lazy_itable_init=1,lazy_journal_init=1,nodiscard,root_owner=$(id -u):$(id -g)" \
        -L "$LABEL" "$IMG_PATH"
fi

echo "Attaching loop device via udisksctl..."
LOOP_OUT="$(udisksctl loop-setup -f "$IMG_PATH")"
echo "$LOOP_OUT"
LOOP_DEV="$(echo "$LOOP_OUT" | grep -oE '/dev/loop[0-9]+' | head -n1)"

if [ -z "$LOOP_DEV" ]; then
    echo "ERROR: Could not determine loop device from: $LOOP_OUT"
    exit 1
fi

echo "Mounting $LOOP_DEV via udisksctl..."
udisksctl mount -b "$LOOP_DEV"
echo "Ready at $MOUNT_POINT"
df -h "$MOUNT_POINT"
