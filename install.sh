#!/usr/bin/env bash
# Install for the current user. No root needed.
#
# Test hooks (used by tests/run.sh): BIN_DIR, UNIT_DIR, SKIP_SYSTEMCTL=1.
set -euo pipefail
cd "$(dirname "$0")"

BIN_DIR=${BIN_DIR:-$HOME/.local/bin}
UNIT_DIR=${UNIT_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user}

command -v gamescopectl >/dev/null || echo "warning: gamescopectl not found in PATH; the service needs it at run time" >&2

mkdir -p "$BIN_DIR" "$UNIT_DIR"
install -m755 bin/gamescope-hotplug-fix "$BIN_DIR/gamescope-hotplug-fix"
install -m644 systemd/gamescope-hotplug-fix.service "$UNIT_DIR/gamescope-hotplug-fix.service"
# Point the unit at wherever the script was installed.
sed -i.bak "s|^ExecStart=.*|ExecStart=$BIN_DIR/gamescope-hotplug-fix|" "$UNIT_DIR/gamescope-hotplug-fix.service"
rm -f "$UNIT_DIR/gamescope-hotplug-fix.service.bak"

if [ "${SKIP_SYSTEMCTL:-0}" != 1 ]; then
    systemctl --user daemon-reload
    systemctl --user enable gamescope-hotplug-fix.service
    systemctl --user restart gamescope-hotplug-fix.service
    echo "Installed and running."
else
    echo "Installed (systemctl skipped)."
fi
