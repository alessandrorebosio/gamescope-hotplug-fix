#!/usr/bin/env bash
# Remove the service and the script for the current user.
#
# Test hooks (used by tests/run.sh): BIN_DIR, UNIT_DIR, SKIP_SYSTEMCTL=1.
set -euo pipefail

BIN_DIR=${BIN_DIR:-$HOME/.local/bin}
UNIT_DIR=${UNIT_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user}

if [ "${SKIP_SYSTEMCTL:-0}" != 1 ]; then
    systemctl --user disable --now gamescope-hotplug-fix.service || true
fi
rm -f "$BIN_DIR/gamescope-hotplug-fix" "$UNIT_DIR/gamescope-hotplug-fix.service"
if [ "${SKIP_SYSTEMCTL:-0}" != 1 ]; then
    systemctl --user daemon-reload
    echo "Removed."
else
    echo "Removed (systemctl skipped)."
fi
