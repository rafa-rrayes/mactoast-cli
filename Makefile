PREFIX ?= /usr/local
APP_NAME = mactoast
BUILD_DIR = build
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
INSTALL_DIR = $(PREFIX)/share/$(APP_NAME)
BIN_DIR = $(PREFIX)/bin
SOURCES = $(wildcard Sources/*.swift)
SOUNDS = $(wildcard sounds/*)

.PHONY: build install uninstall clean

build: $(APP_BUNDLE)

$(APP_BUNDLE): $(SOURCES) Info.plist $(SOUNDS)
	@echo "Building $(APP_NAME)..."
	@mkdir -p $(APP_BUNDLE)/Contents/MacOS
	@mkdir -p $(APP_BUNDLE)/Contents/Resources
	@swiftc -o $(APP_BUNDLE)/Contents/MacOS/$(APP_NAME) \
		$(SOURCES) \
		-framework AppKit \
		-framework SwiftUI \
		-framework AVFoundation \
		-target arm64-apple-macos13 \
		-O
	@cp Info.plist $(APP_BUNDLE)/Contents/Info.plist
	@cp sounds/* $(APP_BUNDLE)/Contents/Resources/ 2>/dev/null || true
	@codesign --force --sign - $(APP_BUNDLE)
	@echo "Built $(APP_BUNDLE)"

install: build
	@echo "Installing $(APP_NAME)..."
	@mkdir -p $(INSTALL_DIR)
	@mkdir -p $(BIN_DIR)
	@cp -R $(APP_BUNDLE) $(INSTALL_DIR)/
	@ln -sf $(INSTALL_DIR)/$(APP_NAME).app/Contents/MacOS/$(APP_NAME) $(BIN_DIR)/$(APP_NAME)
	@echo "Installed: $(BIN_DIR)/$(APP_NAME)"

uninstall:
	@echo "Uninstalling $(APP_NAME)..."
	@rm -f $(BIN_DIR)/$(APP_NAME)
	@rm -rf $(INSTALL_DIR)
	@echo "Uninstalled $(APP_NAME)"

clean:
	@rm -rf $(BUILD_DIR)
	@echo "Cleaned build directory"
