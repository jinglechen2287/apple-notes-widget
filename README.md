# Notes Widget

A floating formatting bar for Apple Notes on macOS. Select text in Notes and a small bar appears above it (below when there is no room) with Bold, Italic, Underline, Strikethrough, a paragraph-style menu (Title / Heading / Subheading / Body / Monostyled), Bulleted / Numbered list, Checklist, and Add Link.

Apple Notes has no plugin API, so this is a separate menu-bar app that watches Notes through the Accessibility API and sends Notes its own commands (keyboard shortcuts, or the Format menu for Strikethrough). The bar never takes focus, so Notes keeps its selection.

Requires macOS 14+.

## Build & run

```sh
make test   # unit tests for the core logic
make app    # build/NotesWidget.app (release, ad-hoc signed)
make run    # build + open it
make stop   # quit a running instance
```

On first launch macOS asks for **Accessibility** access. Grant it in System Settings › Privacy & Security › Accessibility, then relaunch if the bar does not appear. The menu-bar item shows a "Grant Accessibility Access…" entry until access is granted.

The build script signs with the first code-signing identity in your keychain (falls back to ad-hoc). Ad-hoc signatures change on every rebuild, so macOS would ask for Accessibility access again after each `make app`; to pick a specific identity:

```sh
CODESIGN_IDENTITY="Apple Development: you@example.com (TEAMID)" make app
```

## Menu-bar item

- **Enabled** — pause/resume the bar without quitting
- **Launch at Login** — only available when running from `NotesWidget.app`
- **Hide Menu Bar Icon…** — the bar keeps working; open the app again (Finder, Spotlight, or `open build/NotesWidget.app`) to bring the icon back
- **Quit**

## Shortcuts sent to Notes

| Action | Trigger |
| --- | --- |
| Bold / Italic / Underline | ⌘B / ⌘I / ⌘U |
| Strikethrough | Format › Font › Strikethrough (no shortcut in Notes) |
| Title / Heading / Subheading / Body / Monostyled | ⇧⌘T / ⇧⌘H / ⇧⌘J / ⇧⌘B / ⇧⌘M |
| Bulleted / Numbered list | ⇧⌘7 / ⇧⌘9 |
| Checklist | ⇧⌘L |
| Add Link | ⌘K |

## Layout

```
Package.swift
Sources/NotesWidgetCore/   pure logic, unit-tested: actions & shortcuts, bar placement, coordinates, visibility, preferences
Sources/NotesWidget/       AppKit app: AX observer, selection reader, floating panel, command dispatcher, status item
Tests/NotesWidgetCoreTests/
Resources/Info.plist       LSUIElement bundle metadata
scripts/build-app.sh       wraps the binary in an .app and signs it
```

## Known limitations

- The Strikethrough menu walk uses English menu titles.
- Notes must be the frontmost app and the selection must be on screen.
- Add Link opens Notes' link sheet; the bar hides until the selection settles.
