.PHONY: test build app run stop install clean

APP = build/Notes Widget.app
INSTALLED = /Applications/Notes Widget.app

test:
	swift test

build:
	swift build

app:
	./scripts/build-app.sh

run: app
	open "$(APP)"

stop:
	-pkill -x NotesWidget

install: app
	swift scripts/install-app.swift "$(APP)" "$(INSTALLED)"
	$(MAKE) stop
	open -n "$(INSTALLED)"

clean:
	rm -rf .build build
