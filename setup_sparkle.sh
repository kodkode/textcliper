#!/bin/bash

# Downloads Sparkle's command-line tools into ./sparkle_tools (not stored in git)
# and checks that this Mac has the key that signs TextClipper updates.

set -euo pipefail
cd "$(dirname "$0")"

# To move to a newer release, change both values.
SPARKLE_VERSION="2.10.1"
SPARKLE_SHA256="1a856d2a9edb8e628de88121d7be04cf0e2167f8641650b78fca00b14244cf27"

DOWNLOAD_URL="https://github.com/sparkle-project/Sparkle/releases/download/${SPARKLE_VERSION}/Sparkle-${SPARKLE_VERSION}.tar.xz"
TOOLS_DIR="./sparkle_tools"
VERSION_FILE="$TOOLS_DIR/.version"

if [ -x "$TOOLS_DIR/bin/generate_appcast" ] && [ "$(cat "$VERSION_FILE" 2>/dev/null)" = "$SPARKLE_VERSION" ]; then
    echo "✅ Sparkle ${SPARKLE_VERSION} tools already present."
else
    echo "⬇️  Downloading Sparkle ${SPARKLE_VERSION}..."
    ARCHIVE="$(mktemp)"
    trap 'rm -f "$ARCHIVE"' EXIT
    curl -fL -o "$ARCHIVE" "$DOWNLOAD_URL"

    if ! echo "${SPARKLE_SHA256}  ${ARCHIVE}" | shasum -a 256 -c - >/dev/null; then
        echo "❌ The download does not match the expected checksum. Nothing was installed."
        exit 1
    fi

    mkdir -p "$TOOLS_DIR"
    tar -xf "$ARCHIVE" -C "$TOOLS_DIR" ./bin ./LICENSE
    echo "$SPARKLE_VERSION" > "$VERSION_FILE"
    echo "✅ Sparkle tools installed in $TOOLS_DIR"
fi

# The app only accepts updates signed with the key that matches Info.plist, so
# never generate a new one here. -p only looks up the key in the Keychain.
EXPECTED_KEY="$(plutil -extract SUPublicEDKey raw textclipper/Info.plist)"
if ! ACTUAL_KEY="$("$TOOLS_DIR/bin/generate_keys" -p)"; then
    echo "❌ No update signing key was found in this Mac's Keychain."
    echo "   On the Mac that has it, export it:  $TOOLS_DIR/bin/generate_keys -x key-file"
    echo "   On this Mac, import it:             $TOOLS_DIR/bin/generate_keys -f key-file"
    echo "   Then delete key-file. Never commit it."
    exit 1
fi

if [ "$ACTUAL_KEY" != "$EXPECTED_KEY" ]; then
    echo "❌ The signing key in this Mac's Keychain does not match SUPublicEDKey in Info.plist."
    echo "   Installed copies would reject updates signed with it."
    exit 1
fi

echo "✅ The update signing key matches the app."
