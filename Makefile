# macOS build. Windows uses scripts/build-windows.ps1.
#
#   make                       build openfortivpn and the app, install the root
#                              helper, then offer to move the app into
#                              /Applications or ~/Applications
#   make app                   rebuild just the app, then offer to move it
#   make build                 build openfortivpn (if needed) and the app, and
#                              install the root helper, but leave the app in
#                              dist/ (FortiBar can keep running from
#                              Applications; a tunnel that's up keeps its old
#                              helper until it reconnects)
#   make DEST=/Applications    skip the question (or DEST=~/Applications,
#                              DEST=none to leave it in dist/)
#   make uninstall             remove everything setup and the app installed

SHELL := /bin/bash
DEST ?=

.PHONY: all install app build uninstall not-running not-running-from-dist

all: install

install: not-running
	./setup.sh
	scripts/install-app.sh "$(DEST)"

app: not-running
	./setup.sh --app
	scripts/install-app.sh "$(DEST)"

build: not-running-from-dist
	./setup.sh
	@echo "Built dist/FortiBar.app and installed the helper. To try it, quit FortiBar, then: open dist/FortiBar.app"

uninstall:
	./uninstall.sh

# setup.sh deletes and rebuilds the app bundle, and the move replaces the
# installed one, so neither should be running.
not-running:
	@if pgrep -qx FortiBar; then \
		echo "FortiBar is running. Disconnect, quit it, then run make again." >&2; \
		exit 1; \
	fi

# setup.sh deletes and rebuilds dist/FortiBar.app, so it mustn't be the copy
# that's running. One in Applications can stay up: install replaces the
# helper with a new file, so a running helper keeps reading its old copy.
not-running-from-dist:
	@if pgrep -qf '$(CURDIR)/dist/FortiBar.app/'; then \
		echo "FortiBar is running from dist/. Disconnect, quit it, then run make build again." >&2; \
		exit 1; \
	fi
