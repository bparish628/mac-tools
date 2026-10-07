#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP=build/WindowSnap.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/WindowSnap "$APP/Contents/MacOS/"
cp Info.plist "$APP/Contents/"
codesign --force --sign - "$APP"

echo "Built $APP"
echo "Note: the ad-hoc signature changes every build. If Accessibility stops working,"
echo "run: tccutil reset Accessibility com.bparish.windowsnap  then re-grant on next launch."
