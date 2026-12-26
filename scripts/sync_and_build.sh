#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SRC_DIR="${SRC_DIR:-/run/media/$USER/ONESPOT_BUILD}"
BUILD_VARIANT="${BUILD_VARIANT:-user}"
SYNC_JOBS="${SYNC_JOBS:-8}"
BUILD_JOBS="${BUILD_JOBS:-16}"

# Avoid miniconda/homebrew Python or shared library interference during AOSP builds
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$HOME/.local/bin"

if ! mountpoint -q "$SRC_DIR"; then
    echo "ERROR: $SRC_DIR is not mounted."
    echo "Run: ./scripts/mount_udisks.sh"
    exit 1
fi

for req in git git-lfs python3 make bc rsync curl openssl zip unzip; do
    if ! command -v "$req" >/dev/null 2>&1; then
        echo "ERROR: Missing required build tool '$req'."
        exit 1
    fi
done

git lfs install --skip-repo >/dev/null 2>&1 || true

# Ensure Git identity exists so `repo init` never crashes or prompts interactively
if [ -z "$(git config --global user.name || true)" ]; then
    git config --global user.name "OneSpot OS Builder"
fi
if [ -z "$(git config --global user.email || true)" ]; then
    git config --global user.email "builder@localhost"
fi

# Ensure custom app APKs are built before ROM sync/compile
for app in OneSpot DotDialer DotMessages; do
    if [ ! -f "$ROM_ROOT/packages/apps/$app/prebuilt/$app.apk" ]; then
        echo "Building missing APK for $app..."
        "$SCRIPT_DIR/build_apps.sh"
        break
    fi
done

if ! command -v repo >/dev/null 2>&1; then
    mkdir -p "$HOME/.local/bin"
    curl -sL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/.local/bin/repo"
    chmod a+x "$HOME/.local/bin/repo"
fi

cd "$SRC_DIR"

if [ ! -f ".repo/.init_done" ]; then
    repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b seventeen --depth=1 --git-lfs </dev/null
    touch .repo/.init_done
fi

mkdir -p .repo/local_manifests
cp "$ROM_ROOT/manifests/sweet.xml" .repo/local_manifests/sweet.xml

echo "[1/5] Syncing base OS (PixelOS seventeen) + sweet device trees (--depth=1 shallow)..."
if [ "${SKIP_SYNC:-0}" = "1" ] && [ -d "frameworks/base" ]; then
    echo "SKIP_SYNC=1 set; skipping repo sync."
else
    SYNC_OK=0
    for attempt in 1 2 3 4 5; do
        if [ "$attempt" -eq 1 ]; then
            J_ARG="$SYNC_JOBS"
        else
            J_ARG=2
            echo "Retrying repo sync (attempt $attempt/5 with -j$J_ARG after transient rate limit)..."
            sleep 20
        fi
        if repo sync -c --no-clone-bundle --no-tags -j"$J_ARG"; then
            SYNC_OK=1
            break
        fi
    done
    if [ "$SYNC_OK" -ne 1 ]; then
        echo "ERROR: repo sync failed after 5 attempts."
        exit 1
    fi
fi

echo "[2/5] Installing OneSpot, DotDialer, DotMessages & ColorOS-inspired overlays..."
for app in OneSpot DotDialer DotMessages; do
    mkdir -p "packages/apps/$app"
    rsync -a --delete "$ROM_ROOT/packages/apps/$app/" "packages/apps/$app/"
done

rsync -a "$ROM_ROOT/configs/overlay-sweet-custom/" "device/xiaomi/sweet/overlay-custom/"
mkdir -p vendor/sweet-custom
cp "$ROM_ROOT/configs/sweet_custom_addon.mk" vendor/sweet-custom/sweet_custom_addon.mk

ADDON_LINE='$(call inherit-product-if-exists, vendor/sweet-custom/sweet_custom_addon.mk)'
if ! grep -Fq "$ADDON_LINE" device/xiaomi/sweet/custom_sweet.mk; then
    printf '\n%s\n' "$ADDON_LINE" >> device/xiaomi/sweet/custom_sweet.mk
fi

echo "[3/5] Generating and staging private release keys..."
"$SCRIPT_DIR/gen_release_keys.sh" "$SRC_DIR"
mkdir -p vendor/lineage-priv/keys
cp "$ROM_ROOT/keys/release-keys/"* vendor/lineage-priv/keys/
rm -rf vendor/sweet-custom/keys

echo "[4/5] Applying any optional framework/device patches..."
for dir in frameworks_base device_sweet device_sm6150_common; do
    target_repo="frameworks/base"
    [ "$dir" = "device_sweet" ] && target_repo="device/xiaomi/sweet"
    [ "$dir" = "device_sm6150_common" ] && target_repo="device/xiaomi/sm6150-common"
    if [ -d "$ROM_ROOT/patches/$dir" ]; then
        for p in "$ROM_ROOT/patches/$dir"/*.patch; do
            [ -e "$p" ] || continue
            git -C "$target_repo" apply --check "$p" 2>/dev/null && git -C "$target_repo" apply "$p" || echo "Skipped: $p"
        done
    fi
done

echo "[5/5] Building OneSpot OS for sweet ($BUILD_VARIANT)..."
set +u
source build/envsetup.sh
breakfast sweet "$BUILD_VARIANT"
set -u
m -j"$BUILD_JOBS" pixelos
