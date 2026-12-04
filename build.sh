#!/bin/sh
# Builds a universal MusicBlock.app (arm64 + x86_64) and ad-hoc signs it.
set -e
cd "$(dirname "$0")"
APP=build/MusicBlock.app
rm -rf build && mkdir -p "$APP/Contents/MacOS"
for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos13.0" main.swift -o "build/MusicBlock-$arch"
done
lipo -create build/MusicBlock-arm64 build/MusicBlock-x86_64 -output "$APP/Contents/MacOS/MusicBlock"
rm build/MusicBlock-arm64 build/MusicBlock-x86_64
cp Info.plist "$APP/Contents/Info.plist"

# App icon: render 1024px PNG, downscale into an iconset, pack as .icns.
mkdir -p "$APP/Contents/Resources" build/AppIcon.iconset
swiftc -O icon.swift -o build/icon && build/icon build/icon-1024.png
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon-1024.png --out "build/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z $d $d build/icon-1024.png --out "build/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf build/AppIcon.iconset build/icon build/icon-1024.png
codesign --force --sign - "$APP"
echo "built $APP"
