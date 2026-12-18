SHELLCHECK ?= shellcheck

.PHONY: help test lint install uninstall

help:
	@echo "make test       run the offline test-suite (no GPU, no gamescope needed)"
	@echo "make lint       shellcheck every script"
	@echo "make install    install for the current user (same as ./install.sh)"
	@echo "make uninstall  remove it again"

test:
	bash tests/run.sh

lint:
	$(SHELLCHECK) -x -S warning bin/gamescope-hotplug-fix install.sh uninstall.sh tests/run.sh

install:
	./install.sh

uninstall:
	./uninstall.sh
