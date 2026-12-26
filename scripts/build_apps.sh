#!/usr/bin/env bash
set -euo pipefail

# Compiles OneSpot, DotDialer, and DotMessages APKs using Gradle + Android SDK
# and stages the release APKs into each module's prebuilt/ directory for Soong.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TOOLS_DIR="${TOOLS_DIR:-$HOME/.local/share/sweet-rom-tools}"

if [ -x "$TOOLS_DIR/jdk-17/bin/java" ]; then
    export JAVA_HOME="$TOOLS_DIR/jdk-17"
    export PATH="$JAVA_HOME/bin:$PATH"
elif [ -x /home/linuxbrew/.linuxbrew/opt/openjdk@17/bin/java ]; then
    export JAVA_HOME=/home/linuxbrew/.linuxbrew/opt/openjdk@17
    export PATH="$JAVA_HOME/bin:$PATH"
fi

if [ -z "${ANDROID_HOME:-}" ]; then
    for candidate in "$TOOLS_DIR/android-sdk" "$HOME/Android/Sdk" "/opt/android-sdk"; do
        if [ -d "$candidate" ]; then
            export ANDROID_HOME="$candidate"
            export ANDROID_SDK_ROOT="$candidate"
            break
        fi
    done
fi

if [ -z "${ANDROID_HOME:-}" ] || [ ! -d "$ANDROID_HOME/platforms/android-35" ]; then
    echo "ERROR: Android SDK (platform android-35 & build-tools) not found."
    echo "Set ANDROID_HOME or run $SCRIPT_DIR/install_android_sdk.sh first."
    exit 1
fi

export GRADLE_OPTS="${GRADLE_OPTS:-} -Djava.net.preferIPv4Stack=true"
export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-} -Djava.net.preferIPv4Stack=true"

for app in OneSpot DotDialer DotMessages; do
    APP_DIR="$ROM_ROOT/packages/apps/$app"
    echo "=== Building $app ==="
    cd "$APP_DIR"
    chmod +x ./gradlew
    ./gradlew --no-daemon assembleRelease
    mkdir -p "$APP_DIR/prebuilt"
    APK_PATH="$(find "$APP_DIR/app/build/outputs/apk/release" -name '*.apk' | head -n1)"
    if [ -z "$APK_PATH" ]; then
        echo "ERROR: Release APK not produced for $app"
        exit 1
    fi
    cp "$APK_PATH" "$APP_DIR/prebuilt/$app.apk"
    echo "Staged $APP_DIR/prebuilt/$app.apk"
done
