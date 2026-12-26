#!/bin/sh
set -eu
cd "$(dirname "$0")"
app=build/Joy.app
mkdir -p "$app/Contents/MacOS"
cp Info.plist "$app/Contents/"
xcrun --sdk macosx swiftc -swift-version 5 -target "$(uname -m)-apple-macos13.0" \
    Joy.swift NoteStore.swift -framework AppKit -lsqlite3 -o "$app/Contents/MacOS/Joy"
codesign --force --sign - "$app"
printf 'Built %s/%s\n' "$PWD" "$app"
