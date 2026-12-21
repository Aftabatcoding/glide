#!/usr/bin/env bash
# Builds a universal (arm64 + x86_64) Glide.app into dist/.
#
# Runs unchanged on a macOS CI runner; that is the whole point.
#
# Optional env vars:
#   SIGN_IDENTITY   "Developer ID Application: Your Name (TEAMID)" — enables signing
#   NOTARY_PROFILE  keychain profile name created with `xcrun notarytool store-credentials`
#                   — enables notarization + stapling, and DMG creation
set -euo pipefail

APP_NAME="Glide"
BUNDLE_ID="com.glide.app"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP="$ROOT/dist/${APP_NAME}.app"
DMG="$ROOT/dist/${APP_NAME}.dmg"

echo "==> Building universal release binary"
swift build -c release --arch arm64 --arch x86_64
BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"

echo "==> Assembling bundle"
rm -rf "$APP" "$DMG"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/${APP_NAME}" "$APP/Contents/MacOS/${APP_NAME}"
chmod +x "$APP/Contents/MacOS/${APP_NAME}"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

if [[ -f "$ROOT/Resources/AppIcon.icns" ]]; then
    cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
fi

echo "==> Verifying architectures"
lipo -info "$APP/Contents/MacOS/${APP_NAME}"

if [[ -n "${SIGN_IDENTITY:-}" ]]; then
    echo "==> Signing with hardened runtime"
    codesign --force --deep --options runtime --timestamp \
        --entitlements "$ROOT/Resources/Glide.entitlements" \
        --sign "$SIGN_IDENTITY" \
        "$APP"
    codesign --verify --strict --verbose=2 "$APP"

    if [[ -n "${NOTARY_PROFILE:-}" ]]; then
        echo "==> Creating DMG"
        STAGING="$(mktemp -d)"
        cp -R "$APP" "$STAGING/"
        ln -s /Applications "$STAGING/Applications"
        hdiutil create -volname "$APP_NAME" -srcfolder "$STAGING" -ov -format UDZO "$DMG"
        rm -rf "$STAGING"

        echo "==> Signing DMG"
        codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"

        echo "==> Notarizing"
        xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait

        echo "==> Stapling"
        xcrun stapler staple "$DMG"
        xcrun stapler validate "$DMG"
        spctl --assess --type open --context context:primary-signature -v "$DMG" || true
    fi
else
    echo "==> SIGN_IDENTITY not set — skipping signing (local smoke build only)"
fi

echo "==> Done: $APP"
