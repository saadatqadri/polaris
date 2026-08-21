#!/bin/sh
# Build the interim Polaris.app wrapper: an AppleScript applet that declares it
# handles markdown and forwards opened files to ~/.local/bin/polaris.
#
# Usage:  sh macos/build-wrapper.sh [output.app]
# Then drag the produced Polaris.app to /Applications (or run with --install).
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/PolarisOpener.applescript"
OUT="${1:-$HERE/Polaris.app}"
PB=/usr/libexec/PlistBuddy

# Guard: the wrapper is useless without the CLI it forwards to.
if [ ! -x "$HOME/.local/bin/polaris" ]; then
	echo "warning: ~/.local/bin/polaris not found — install Polaris first" >&2
fi

echo "Compiling $SRC → $OUT"
rm -rf "$OUT"
osacompile -o "$OUT" "$SRC"

PLIST="$OUT/Contents/Info.plist"
echo "Declaring markdown document types in Info.plist"
"$PB" -c "Add :CFBundleName string Polaris" "$PLIST" 2>/dev/null || \
	"$PB" -c "Set :CFBundleName Polaris" "$PLIST"
"$PB" -c "Add :CFBundleIdentifier string com.modern.polaris.opener" "$PLIST" 2>/dev/null || \
	"$PB" -c "Set :CFBundleIdentifier com.modern.polaris.opener" "$PLIST"

# One document type: markdown, as an editor, matched by extension and UTI.
"$PB" -c "Delete :CFBundleDocumentTypes" "$PLIST" 2>/dev/null || true
"$PB" -c "Add :CFBundleDocumentTypes array" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0 dict" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeName string Markdown" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeRole string Editor" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSHandlerRank string Alternate" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions array" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions:0 string md" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions:1 string markdown" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes array" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes:0 string net.daringfireball.markdown" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes:1 string public.markdown" "$PLIST"

if [ "${2:-}" = "--install" ] || [ "${1:-}" = "--install" ]; then
	DEST="/Applications/Polaris.app"
	echo "Installing to $DEST"
	rm -rf "$DEST"
	cp -R "$OUT" "$DEST"
	/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/LaunchServices.framework/Versions/A/Support/lsregister -f "$DEST" || true
	echo "Installed. Registered with Launch Services."
fi

echo "✓ Built $OUT"
