#!/usr/bin/env bash
# Packages dist/Glide.app into a Gumroad-ready zip together with the
# buyer-facing docs from gumroad/delivery/ and the sample config.
#
# Output: dist/Glide-<version>-macOS-universal.zip
#   Glide-<version>/
#     Glide.app
#     READ-ME-FIRST.txt
#     config.sample.json
#     LICENSE.txt
#     PRIVACY.txt
#
# Must run on macOS (uses ditto so bundle permissions, symlinks and metadata
# survive). Run `bash Scripts/build-app.sh` first.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/dist/Glide.app"
DOCS="$ROOT/gumroad/delivery"
SAMPLE="$ROOT/Examples/config.sample.json"

if [[ ! -d "$APP" ]]; then
    echo "error: $APP not found; run 'bash Scripts/build-app.sh' first" >&2
    exit 1
fi

for f in READ-ME-FIRST.txt LICENSE.txt PRIVACY.txt; do
    if [[ ! -f "$DOCS/$f" ]]; then
        echo "error: missing $DOCS/$f" >&2
        exit 1
    fi
done

if [[ ! -f "$SAMPLE" ]]; then
    echo "error: missing $SAMPLE" >&2
    exit 1
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
OUT="$ROOT/dist/Glide-${VERSION}-macOS-universal.zip"
STAGE_ROOT="$(mktemp -d)"
STAGE="$STAGE_ROOT/Glide-${VERSION}"
trap 'rm -rf "$STAGE_ROOT"' EXIT

mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/Glide.app"
cp "$DOCS/READ-ME-FIRST.txt" "$STAGE/READ-ME-FIRST.txt"
cp "$DOCS/LICENSE.txt" "$STAGE/LICENSE.txt"
cp "$DOCS/PRIVACY.txt" "$STAGE/PRIVACY.txt"
cp "$SAMPLE" "$STAGE/config.sample.json"

rm -f "$OUT"
ditto -c -k --keepParent "$STAGE" "$OUT"

echo "==> Created $OUT"
unzip -l "$OUT"
