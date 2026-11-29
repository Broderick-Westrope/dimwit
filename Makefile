APP := dimwit.app
ICON_BUILD := $(CURDIR)/.build/icon

.PHONY: build icon app install run clean

build:
	swift build -c release

icon:
	mkdir -p $(ICON_BUILD)
	xcrun actool $(CURDIR)/Resources/AppIcon.icon --compile $(ICON_BUILD) --app-icon AppIcon \
		--platform macosx --target-device mac --minimum-deployment-target 13.0 \
		--output-partial-info-plist $(ICON_BUILD)/partial.plist --errors --warnings > /dev/null

app: build icon
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp .build/release/dimwit $(APP)/Contents/MacOS/dimwit
	cp Info.plist $(APP)/Contents/Info.plist
	cp $(ICON_BUILD)/Assets.car $(ICON_BUILD)/AppIcon.icns $(APP)/Contents/Resources/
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
