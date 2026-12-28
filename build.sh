#!/bin/sh
set -eu
cd "$(dirname "$0")"
contents="${1:-.}/Metronome.app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"
xcrun swiftc -O -swift-version 6 -target "$(uname -m)-apple-macosx15.0" \
    Beat.swift Player.swift Metronome.swift -o "$contents/MacOS/Metronome"
cp Info.plist "$contents/"
cp Metronome.icns "$contents/Resources/"
codesign --force --sign - "$contents/.."
