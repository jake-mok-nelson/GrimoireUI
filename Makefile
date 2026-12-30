ADDON   := GrimoireUI
VERSION := $(shell awk '/^## Version:/ {print $$3}' $(ADDON)/$(ADDON).toc)
DIST    := dist
ZIP     := $(DIST)/$(ADDON)-$(VERSION).zip
PYTHON  ?= python3

.DEFAULT_GOAL := help
.PHONY: help test install build clean

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*##"}; {printf "  %-10s %s\n", $$1, $$2}'

test: ## Run off-client static checks (plus luacheck if installed)
	$(PYTHON) scripts/verify_addon.py
	@if command -v luacheck >/dev/null 2>&1; then luacheck $(ADDON); else echo "NOTE: luacheck not installed (skipping Lua lint)"; fi

install: test ## Verify and sync addon to WoW Forever AddOns directory
	./scripts/install.sh $(if $(DEST),"$(DEST)",)

build: test ## Package clean release ZIP under dist/
	mkdir -p $(DIST)
	rm -f $(ZIP)
	zip -r $(ZIP) $(ADDON)
	unzip -l $(ZIP)

clean: ## Remove build artifacts and Python cache
	rm -rf $(DIST) scripts/__pycache__
