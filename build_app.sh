#!/bin/bash
set -euo pipefail

APP="build/VantaRL.app"
BIN=".build/release/VantaRL"
DMG="build/VantaRL-macOS.dmg"
STAGE="build/dmg-staging"

swift build -c release
rm -rf "$APP" "$STAGE" "$DMG"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$STAGE"
cp "$BIN" "$APP/Contents/MacOS/VantaRL"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>VantaRL</string>
  <key>CFBundleIdentifier</key><string>com.vanta.VantaRL</string>
  <key>CFBundleName</key><string>VantaRL</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

# Ad-hoc sign the bundle so macOS can validate its executable structure.
/usr/bin/codesign --force --deep --sign - "$APP"
/usr/bin/codesign --verify --deep --strict "$APP"

# Include both a ZIP and a drag-to-Applications disk image.
ditto -c -k --sequesterRsrc --keepParent "$APP" build/VantaRL-macOS.zip
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "VantaRL" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
