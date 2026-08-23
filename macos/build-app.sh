#!/bin/sh
# Build the proper Polaris.app bundle (docs/SPIKE-macos-open-file.md): the iced
# binary + a compiled launcher that forwards the opened file to it.
#
# Usage:  sh macos/build-app.sh [output.app]
#   POLARIS_SIGN_ID="Developer ID Application: NAME (TEAMID)"  → sign for release
#   (unset → ad-hoc signed so it runs locally; not distributable/notarizable)
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
APP="${1:-$HERE/Polaris.app}"
BUILD="$HERE/.build"
VERSION="$(sed -n 's/^version = "\(.*\)"/\1/p' "$ROOT/Cargo.toml" | head -1)"

echo "1/4  Building the iced binary (release)..."
( cd "$ROOT" && cargo build --release -p polaris )
BIN="$ROOT/target/release/polaris"

echo "2/4  Compiling the launcher..."
mkdir -p "$BUILD"
LAUNCH="$BUILD/Polaris"
if swiftc -O -target arm64-apple-macos11 -framework AppKit \
      -o "$BUILD/Polaris-arm64" "$HERE/PolarisLauncher.swift" 2>/dev/null \
   && swiftc -O -target x86_64-apple-macos11 -framework AppKit \
      -o "$BUILD/Polaris-x86_64" "$HERE/PolarisLauncher.swift" 2>/dev/null; then
	lipo -create -output "$LAUNCH" "$BUILD/Polaris-arm64" "$BUILD/Polaris-x86_64"
	echo "     launcher: universal (arm64 + x86_64)"
else
	swiftc -O -framework AppKit -o "$LAUNCH" "$HERE/PolarisLauncher.swift"
	echo "     launcher: host arch only (universal cross-compile unavailable)"
fi

echo "3/4  Assembling $APP..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$LAUNCH" "$APP/Contents/MacOS/Polaris"
cp "$BIN" "$APP/Contents/MacOS/polaris-bin"
ICON_KEY=""
if [ -f "$HERE/AppIcon.icns" ]; then
	cp "$HERE/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
	ICON_KEY="
	<key>CFBundleIconFile</key>
	<string>AppIcon</string>"
fi

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key>
	<string>Polaris</string>
	<key>CFBundleDisplayName</key>
	<string>Polaris</string>
	<key>CFBundleIdentifier</key>
	<string>com.modern.polaris</string>
	<key>CFBundleExecutable</key>
	<string>Polaris</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>$VERSION</string>
	<key>CFBundleVersion</key>
	<string>$VERSION</string>$ICON_KEY
	<key>LSMinimumSystemVersion</key>
	<string>11.0</string>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.productivity</string>
	<key>CFBundleDocumentTypes</key>
	<array>
		<dict>
			<key>CFBundleTypeName</key>
			<string>Markdown</string>
			<key>CFBundleTypeRole</key>
			<string>Editor</string>
			<key>LSHandlerRank</key>
			<string>Alternate</string>
			<key>CFBundleTypeExtensions</key>
			<array>
				<string>md</string>
				<string>markdown</string>
			</array>
			<key>LSItemContentTypes</key>
			<array>
				<string>net.daringfireball.markdown</string>
				<string>public.markdown</string>
			</array>
		</dict>
	</array>
</dict>
</plist>
PLIST

echo "4/4  Signing..."
if [ -n "${POLARIS_SIGN_ID:-}" ]; then
	# Real distribution: hardened runtime + timestamp; inner binary first.
	codesign --force --options runtime --timestamp --sign "$POLARIS_SIGN_ID" \
		"$APP/Contents/MacOS/polaris-bin"
	codesign --force --options runtime --timestamp --sign "$POLARIS_SIGN_ID" "$APP"
	echo "     signed: $POLARIS_SIGN_ID (ready to notarize)"
else
	# Ad-hoc so it launches locally on Apple Silicon; NOT distributable.
	codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
	echo "     signed: ad-hoc (dev only — set POLARIS_SIGN_ID for a release build)"
fi

echo "✓ Built $APP  (Polaris $VERSION)"
