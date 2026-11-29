APP := dimwit.app

.PHONY: build app install run clean

build:
	swift build -c release

app: build
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS
	cp .build/release/dimwit $(APP)/Contents/MacOS/dimwit
	cp Info.plist $(APP)/Contents/Info.plist
	codesign --force --sign - $(APP)

install: app
	pkill -x dimwit || true
	rm -rf ~/Applications/$(APP)
	mkdir -p ~/Applications
	cp -R $(APP) ~/Applications/
	open ~/Applications/$(APP)

run: build
	.build/release/dimwit

clean:
	rm -rf .build $(APP)
