#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WORK_DIR="$(mktemp -d)"
APP_DIR="$WORK_DIR/Payload/MilTrollProbe.app"
OUTPUT_DIR="$ROOT_DIR/dist"
OUTPUT_IPA="$OUTPUT_DIR/MilTroll27-DeviceProbe.ipa"

cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

SDK_PATH="$(xcrun --sdk iphoneos --show-sdk-path)"
mkdir -p "$APP_DIR" "$OUTPUT_DIR"

echo "Using iOS SDK: $SDK_PATH"
xcrun swiftc \
    -target arm64-apple-ios16.0 \
    -sdk "$SDK_PATH" \
    -parse-as-library \
    -O \
    -module-name MilTrollProbe \
    -framework SwiftUI \
    -framework UIKit \
    -framework Foundation \
    "$ROOT_DIR/DeviceProbe/MilTrollProbeApp.swift" \
    -o "$APP_DIR/MilTrollProbe"

cp "$ROOT_DIR/DeviceProbe/Info.plist" "$APP_DIR/Info.plist"

# Ad-hoc signature for packaging only. Import with a normal sideloading tool
# that signs the app with the device owner's Apple development identity.
codesign --force --sign - --timestamp=none "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

rm -f "$OUTPUT_IPA"
(
    cd "$WORK_DIR"
    /usr/bin/zip -qry "$OUTPUT_IPA" Payload
)

test -s "$OUTPUT_IPA"
echo "Created: $OUTPUT_IPA"
shasum -a 256 "$OUTPUT_IPA"
