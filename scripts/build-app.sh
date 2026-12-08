#!/usr/bin/env bash
# Builds the release binary and wraps it in "build/Notes Widget.app".
# A bundle is required for a stable Accessibility grant and for Launch at Login (SMAppService).
#
# Signing: uses $CODESIGN_IDENTITY if set, otherwise the first valid code-signing identity in the
# keychain, otherwise ad-hoc ("-"). Ad-hoc signatures change on every build, so macOS will ask for
# Accessibility access again after each rebuild; a real identity avoids that.
set -euo pipefail

cd "$(dirname "$0")/.."
APP="build/Notes Widget.app"
ICON="build/AppIcon.icns"

IDENTITY="${CODESIGN_IDENTITY:-}"
if [ -z "$IDENTITY" ]; then
  # Skip entries with a trust error after the name. Use the hash because names can repeat.
  IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null |
    awk '!found && /^[[:space:]]*[0-9]+\) [[:xdigit:]]+ ".*"$/ { print $2; found = 1 }')"
fi
IDENTITY="${IDENTITY:--}"

swift build -c release
BIN="$(swift build -c release --show-bin-path)/NotesWidget"

if [ ! -f "$ICON" ] || [ scripts/make-icon.swift -nt "$ICON" ]; then
  swift scripts/make-icon.swift "$ICON"
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/NotesWidget"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp "$ICON" "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign "$IDENTITY" --options runtime --timestamp=none "$APP"
codesign --verify --strict "$APP"

echo "Built $APP (signed: $IDENTITY)"
