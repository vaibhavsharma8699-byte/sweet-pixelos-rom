#!/usr/bin/env bash
set -euo pipefail

# Installs portable Eclipse Temurin JDK 17 and Android 35 SDK on ext4 ($HOME/.local/share/sweet-rom-tools)
# because exFAT cannot store JDK/SDK symlinks.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TOOLS_DIR="${TOOLS_DIR:-$HOME/.local/share/sweet-rom-tools}"
SDK_DIR="${ANDROID_HOME:-$TOOLS_DIR/android-sdk}"
JDK_DIR="$TOOLS_DIR/jdk-17"

mkdir -p "$TOOLS_DIR"

if [ ! -x "$JDK_DIR/bin/java" ]; then
    echo "Downloading portable Eclipse Temurin JDK 17..."
    TMP_JDK="$TOOLS_DIR/.tmp_jdk17.tar.gz"
    curl -fL "https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse" -o "$TMP_JDK"
    rm -rf "$JDK_DIR"
    mkdir -p "$JDK_DIR"
    tar -xzf "$TMP_JDK" -C "$JDK_DIR" --strip-components=1
    rm -f "$TMP_JDK"
fi

export JAVA_HOME="$JDK_DIR"
export PATH="$JAVA_HOME/bin:$PATH"

mkdir -p "$SDK_DIR/cmdline-tools"
TMP_ZIP="$TOOLS_DIR/.tmp_cmdline_tools.zip"

if [ ! -x "$SDK_DIR/cmdline-tools/latest/bin/sdkmanager" ]; then
    echo "Downloading Android command-line tools..."
    curl -fL "https://dl.google.com/android/repository/commandlinetools-linux_latest.zip" -o "$TMP_ZIP"
    TMP_UNZIP="$TOOLS_DIR/.tmp_unzip_cmdline"
    rm -rf "$TMP_UNZIP"
    unzip -q "$TMP_ZIP" -d "$TMP_UNZIP"
    mv "$TMP_UNZIP/cmdline-tools" "$SDK_DIR/cmdline-tools/latest"
    rm -rf "$TMP_UNZIP" "$TMP_ZIP"
fi

export ANDROID_HOME="$SDK_DIR"
export ANDROID_SDK_ROOT="$SDK_DIR"
SDKMANAGER="$SDK_DIR/cmdline-tools/latest/bin/sdkmanager"

yes | "$SDKMANAGER" --sdk_root="$SDK_DIR" --licenses >/dev/null || true
"$SDKMANAGER" --sdk_root="$SDK_DIR" "platform-tools" "platforms;android-35" "build-tools;35.0.0"

echo "Portable JDK 17 and Android SDK installed in $TOOLS_DIR"
