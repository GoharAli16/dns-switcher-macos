#!/bin/zsh
set -eu
cd "${0:A:h}/.."
APP="$PWD/dist/DNS Switcher.app"
ARCHS=${ARCHS:-$(uname -m)}
mkdir -p "$APP/Contents/MacOS" dist/bin
inputs=()
for arch in $=ARCHS; do
  swiftc -O -parse-as-library -swift-version 5 -target "$arch-apple-macos14.0" Sources/DNSSwitcher.swift -o "dist/bin/DNSSwitcher-$arch"
  inputs+=("dist/bin/DNSSwitcher-$arch")
done
lipo -create "${inputs[@]}" -output "$APP/Contents/MacOS/DNSSwitcher"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>DNS Switcher</string>
<key>CFBundleDisplayName</key><string>DNS Switcher</string>
<key>CFBundleIdentifier</key><string>io.github.goharali16.dns-switcher</string>
<key>CFBundleExecutable</key><string>DNSSwitcher</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"
echo "Built: $APP"
