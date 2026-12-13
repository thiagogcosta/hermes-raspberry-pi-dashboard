.PHONY: help build install uninstall open logs icon install_bump2version bump_major bump_minor bump_patch

APP_NAME := Hermes Dashboard.app
BUILD_APP := build/$(APP_NAME)
INSTALL_APP := /Applications/$(APP_NAME)

help:
	@echo "Alvos disponíveis:"
	@echo "  make build        gera build/Hermes Dashboard.app"
	@echo "  make install      gera e copia o app para /Applications"
	@echo "  make uninstall    remove o app de /Applications"
	@echo "  make open         abre o app instalado"
	@echo "  make logs         mostra o registro da última execução"
	@echo "  make icon         regera assets/icon.png e assets/Hermes.icns"
	@echo "  make bump_patch   ex.: 1.0.0 -> 1.0.1"
	@echo "  make bump_minor   ex.: 1.0.0 -> 1.1.0"
	@echo "  make bump_major   ex.: 1.0.0 -> 2.0.0"

# Target to build the app into ./build
build:
	@echo "Building the app..."
	@scripts/build.sh

# Target to build and copy the app to /Applications
install: build
	@echo "Installing to /Applications..."
	@rm -rf "$(INSTALL_APP)"
	@cp -R "$(BUILD_APP)" /Applications/
	@touch "$(INSTALL_APP)"
	@echo "Installed: $(INSTALL_APP)"

# Target to remove the app from /Applications (settings in ~/.config are kept)
uninstall:
	@echo "Removing $(INSTALL_APP)..."
	@rm -rf "$(INSTALL_APP)"

# Target to open the installed app
open:
	@open "$(INSTALL_APP)"

# Target to show the log of the last run (ticket redacted)
logs:
	@cat ~/Library/Logs/hermes-dashboard.log 2>/dev/null || echo "Nenhum registro ainda."

# Target to redraw the icon (PNG + ICNS)
icon:
	@echo "Drawing the icon..."
	@swift assets/icon.swift assets/icon.png
	@rm -rf build/Hermes.iconset && mkdir -p build/Hermes.iconset
	@for s in 16 32 128 256 512; do \
		sips -z $$s $$s assets/icon.png --out build/Hermes.iconset/icon_$${s}x$${s}.png >/dev/null; \
		sips -z $$((s*2)) $$((s*2)) assets/icon.png --out build/Hermes.iconset/icon_$${s}x$${s}@2x.png >/dev/null; \
	done
	@iconutil -c icns build/Hermes.iconset -o assets/Hermes.icns
	@echo "Updated: assets/icon.png, assets/Hermes.icns"

install_bump2version:
	@python3 -m pip install -q bump2version

# Bump major version
bump_major: install_bump2version
	@echo "Bumping major version..."
	@bump2version major

# Bump minor version
bump_minor: install_bump2version
	@echo "Bumping minor version..."
	@bump2version minor

# Bump patch version
bump_patch: install_bump2version
	@echo "Bumping patch version..."
	@bump2version patch
