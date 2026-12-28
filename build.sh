#!/bin/sh
set -eu
cd "$(dirname "$0")"
contents="${1:-.}/Metronome.app/Contents"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$contents/MacOS" "$contents/Resources"
for arch in arm64 x86_64; do
    xcrun swiftc -O -swift-version 6 -target "$arch-apple-macosx15.0" \
        Beat.swift Player.swift Metronome.swift -o "$tmp/$arch"
done
lipo -create "$tmp/arm64" "$tmp/x86_64" -output "$contents/MacOS/Metronome"
cp Info.plist "$contents/"
cp Metronome.icns "$contents/Resources/"
# Set SIGN_IDENTITY to a Developer ID Application identity for a notarizable build.
codesign --force --sign "${SIGN_IDENTITY:--}" ${SIGN_IDENTITY:+--options runtime --timestamp} "$contents/.."
