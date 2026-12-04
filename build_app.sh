#!/bin/bash
set -euo pipefail

APP="build/VantaRL.app"
BIN=".build/release/VantaRL"

swift build -c release
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/VantaRL"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>VantaRL</string>
  <key>CFBundleIdentifier</key><string>com.vanta.vantarL</string>
  <key>CFBundleName</key><string>VantaRL</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

ditto -c -k --sequesterRsrc --keepParent "$APP" build/VantaRL-macOS.zip
