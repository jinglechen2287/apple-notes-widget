#!/usr/bin/env bash
# Builds the release binary and wraps it in build/NotesWidget.app.
# A bundle is required for a stable Accessibility grant and for Launch at Login (SMAppService).
#
# Signing: uses $CODESIGN_IDENTITY if set, otherwise the first valid code-signing identity in the
# keychain, otherwise ad-hoc ("-"). Ad-hoc signatures change on every build, so macOS will ask for
# Accessibility access again after each rebuild; a real identity avoids that.
set -euo pipefail

cd "$(dirname "$0")/.."
APP="build/NotesWidget.app"

IDENTITY="${CODESIGN_IDENTITY:-}"
if [ -z "$IDENTITY" ]; then
  IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null | sed -n 's/^ *1) [0-9A-F]* "\(.*\)"$/\1/p')"
fi
IDENTITY="${IDENTITY:--}"

swift build -c release
BIN="$(swift build -c release --show-bin-path)/NotesWidget"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$BIN" "$APP/Contents/MacOS/NotesWidget"
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign "$IDENTITY" --options runtime --timestamp=none "$APP"

echo "Built $APP (signed: $IDENTITY)"
