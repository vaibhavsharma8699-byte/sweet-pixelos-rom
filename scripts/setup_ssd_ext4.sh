#!/usr/bin/env bash
set -euo pipefail

# Creates and mounts a sparse ext4 image (useful when building on an exFAT drive).
# AOSP requires POSIX permissions, symlinks, and case-sensitivity,
# which exFAT cannot provide. A sparse image allocates disk blocks only as written.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
IMG_PATH="${IMG_PATH:-$ROM_ROOT/build_workspace.img}"
MOUNT_POINT="${MOUNT_POINT:-/tmp/onespot_src}"
IMG_SIZE="${IMG_SIZE:-380G}"

if mountpoint -q "$MOUNT_POINT"; then
    echo "Already mounted at $MOUNT_POINT"
    df -h "$MOUNT_POINT"
    exit 0
fi

if [ ! -f "$IMG_PATH" ]; then
    AVAIL_KB=$(df -Pk "$ROM_ROOT" | awk 'NR==2 {print $4}')
    AVAIL_GB=$((AVAIL_KB / 1024 / 1024))
    echo "Creating sparse ext4 image ($IMG_SIZE virtual max) at $IMG_PATH (free: ${AVAIL_GB} GB)..."
    truncate -s "$IMG_SIZE" "$IMG_PATH"
    mkfs.ext4 -F -m 1 -O sparse_super,extent,has_journal -L ONESPOT_BUILD "$IMG_PATH"
fi

mkdir -p "$MOUNT_POINT"
echo "Mounting $IMG_PATH -> $MOUNT_POINT (requires sudo)..."
sudo mount -o loop,noatime,discard "$IMG_PATH" "$MOUNT_POINT"
sudo chown -R "$(id -u):$(id -g)" "$MOUNT_POINT"
echo "Mounted successfully:"
df -h "$MOUNT_POINT"
