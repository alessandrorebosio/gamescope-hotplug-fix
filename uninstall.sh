#!/usr/bin/env bash
set -euo pipefail
systemctl --user disable --now gamescope-hotplug-fix.service || true
rm -f "$HOME/.local/bin/gamescope-hotplug-fix" "$HOME/.config/systemd/user/gamescope-hotplug-fix.service"
systemctl --user daemon-reload
echo "Removed."
