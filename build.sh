#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="WarmMyLap"
DISPLAY_NAME="Warm My Lap"
BUNDLE_ID="com.warmmylap.app"
APP_DIR="${DISPLAY_NAME}.app"
ICONSET="AppIcon.iconset"

echo "==> Building release binary"
swift build -c release

echo "==> Generating icon"
rm -rf "$ICONSET" AppIcon.icns
mkdir -p "$ICONSET"

swift - <<'EOF'
import AppKit

let size = 1024
let image = NSImage(size: NSSize(width: size, height: size))
image.lockFocus()
NSColor.clear.set()
NSRect(x: 0, y: 0, width: size, height: size).fill()

let text = "🔥" as NSString
let font = NSFont.systemFont(ofSize: CGFloat(size) * 0.72)
let attrs: [NSAttributedString.Key: Any] = [.font: font]
let textSize = text.size(withAttributes: attrs)
let point = NSPoint(x: (CGFloat(size) - textSize.width) / 2,
                     y: (CGFloat(size) - textSize.height) / 2 - CGFloat(size) * 0.03)
text.draw(at: point, withAttributes: attrs)
image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("failed to render icon")
}
try png.write(to: URL(fileURLWithPath: "AppIcon.iconset/icon_1024x1024.png"))
EOF

cd "$ICONSET"
sips -z 16 16     icon_1024x1024.png --out icon_16x16.png      >/dev/null
sips -z 32 32     icon_1024x1024.png --out icon_16x16@2x.png   >/dev/null
sips -z 32 32     icon_1024x1024.png --out icon_32x32.png      >/dev/null
sips -z 64 64     icon_1024x1024.png --out icon_32x32@2x.png   >/dev/null
sips -z 128 128   icon_1024x1024.png --out icon_128x128.png    >/dev/null
sips -z 256 256   icon_1024x1024.png --out icon_128x128@2x.png >/dev/null
sips -z 256 256   icon_1024x1024.png --out icon_256x256.png    >/dev/null
sips -z 512 512   icon_1024x1024.png --out icon_256x256@2x.png >/dev/null
sips -z 512 512   icon_1024x1024.png --out icon_512x512.png    >/dev/null
cp icon_1024x1024.png icon_512x512@2x.png
cd ..

iconutil -c icns "$ICONSET" -o AppIcon.icns
rm -rf "$ICONSET"

echo "==> Assembling app bundle"
rm -rf "$APP_DIR" "${APP_NAME}.app"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>${DISPLAY_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${DISPLAY_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleExecutable</key>
    <string>${DISPLAY_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
</dict>
</plist>
PLIST

cp ".build/release/${APP_NAME}" "$APP_DIR/Contents/MacOS/${DISPLAY_NAME}"
cp AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"

echo "==> Ad-hoc signing"
codesign --force --deep -s - "$APP_DIR"

echo "==> Done: $(pwd)/$APP_DIR"
