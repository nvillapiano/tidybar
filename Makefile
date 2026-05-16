PROJECT   = TidyBar.xcodeproj
SCHEME    = TidyBar
APP       = TidyBar.app
BUILD_DIR = .build
RELEASE   = $(BUILD_DIR)/Build/Products/Release

.PHONY: all generate build install uninstall run clean

all: build

generate:
	xcodegen generate

build: generate
	xcodebuild \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration Release \
		-derivedDataPath $(BUILD_DIR) \
		CODE_SIGN_STYLE=Manual \
		CODE_SIGN_IDENTITY="-" \
		-quiet

install: build
	cp -Rf $(RELEASE)/$(APP) /Applications/$(APP)
	@echo "Installed — launch TidyBar from /Applications or Spotlight."

uninstall:
	rm -rf /Applications/$(APP)
	@echo "Uninstalled."

run: build
	open $(RELEASE)/$(APP)

clean:
	rm -rf $(BUILD_DIR)
