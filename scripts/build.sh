#!/bin/bash
# Usage: scripts/build.sh [Tool ...] [--install]
# Builds build/<Tool>.app (universal, ad-hoc signed) and build/<Tool>.zip for each tool.
# With no tool names it builds every directory that has an Info.plist.
# Set VERSION=1.2.3 to stamp that version into each app.
set -euo pipefail
cd "$(dirname "$0")/.."

INSTALL=false
TOOLS=()
for arg in "$@"; do
  case "$arg" in
    --install) INSTALL=true ;;
    *) TOOLS+=("${arg%/}") ;;
  esac
done
if [[ ${#TOOLS[@]} -eq 0 ]]; then
  for plist in */Info.plist; do TOOLS+=("$(dirname "$plist")"); done
fi

mkdir -p build
for TOOL in "${TOOLS[@]}"; do
  MIN_OS=$(/usr/libexec/PlistBuddy -c "Print :LSMinimumSystemVersion" "$TOOL/Info.plist")
  BINS=()
  for arch in arm64 x86_64; do
    triple="$arch-apple-macosx$MIN_OS"
    swift build --package-path "$TOOL" -c release --product "$TOOL" --triple "$triple"
    BINS+=("$(swift build --package-path "$TOOL" -c release --triple "$triple" --show-bin-path)/$TOOL")
  done

  APP="build/$TOOL.app"
  rm -rf "$APP" "build/$TOOL.zip"
  mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
  lipo -create -output "$APP/Contents/MacOS/$TOOL" "${BINS[@]}"
  cp "$TOOL/Info.plist" "$APP/Contents/Info.plist"
  if [[ -n "${VERSION:-}" ]]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP/Contents/Info.plist"
  fi
  codesign --force --sign - "$APP"
  ditto -c -k --keepParent "$APP" "build/$TOOL.zip"
  echo "Built $APP"

  if $INSTALL; then
    pkill -x "$TOOL" || true
    rm -rf "/Applications/$TOOL.app"
    cp -R "$APP" /Applications/
    open "/Applications/$TOOL.app"
    echo "Installed $TOOL to /Applications and launched it"
  fi
done
