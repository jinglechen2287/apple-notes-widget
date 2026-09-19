.PHONY: test build app run stop clean

test:
	swift test

build:
	swift build

app:
	./scripts/build-app.sh

run: app
	open build/NotesWidget.app

stop:
	-pkill -x NotesWidget

clean:
	rm -rf .build build
