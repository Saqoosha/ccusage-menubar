#!/bin/bash

# Generate app icons from SVG

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ICON_SVG="$PROJECT_ROOT/Assets/icon.svg"
ICONSET_DIR="$PROJECT_ROOT/Assets/AppIcon.iconset"

# Check if SVG exists
if [ ! -f "$ICON_SVG" ]; then
    echo "Error: icon.svg not found at $ICON_SVG"
    exit 1
fi

# Create iconset directory
mkdir -p "$ICONSET_DIR"

# Generate PNG files at different sizes
echo "Generating PNG files..."

# macOS icon sizes (iconset format)
sips -s format png -Z 16 "$ICON_SVG" --out "$ICONSET_DIR/icon_16x16.png" 2>/dev/null
sips -s format png -Z 32 "$ICON_SVG" --out "$ICONSET_DIR/icon_16x16@2x.png" 2>/dev/null
sips -s format png -Z 32 "$ICON_SVG" --out "$ICONSET_DIR/icon_32x32.png" 2>/dev/null
sips -s format png -Z 64 "$ICON_SVG" --out "$ICONSET_DIR/icon_32x32@2x.png" 2>/dev/null
sips -s format png -Z 128 "$ICON_SVG" --out "$ICONSET_DIR/icon_128x128.png" 2>/dev/null
sips -s format png -Z 256 "$ICON_SVG" --out "$ICONSET_DIR/icon_128x128@2x.png" 2>/dev/null
sips -s format png -Z 256 "$ICON_SVG" --out "$ICONSET_DIR/icon_256x256.png" 2>/dev/null
sips -s format png -Z 512 "$ICON_SVG" --out "$ICONSET_DIR/icon_256x256@2x.png" 2>/dev/null
sips -s format png -Z 512 "$ICON_SVG" --out "$ICONSET_DIR/icon_512x512.png" 2>/dev/null
sips -s format png -Z 1024 "$ICON_SVG" --out "$ICONSET_DIR/icon_512x512@2x.png" 2>/dev/null

# Generate ICNS file
echo "Generating ICNS file..."
iconutil -c icns "$ICONSET_DIR" -o "$PROJECT_ROOT/Assets/AppIcon.icns"


echo "Icons generated successfully!"
echo "Iconset location: $ICONSET_DIR"