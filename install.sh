#!/usr/bin/env bash
# Install for the current user. No root needed.
set -euo pipefail
cd "$(dirname "$0")"
install -Dm755 gamescope-hotplug-fix "$HOME/.local/bin/gamescope-hotplug-fix"
install -Dm644 gamescope-hotplug-fix.service "$HOME/.config/systemd/user/gamescope-hotplug-fix.service"
systemctl --user daemon-reload
systemctl --user enable gamescope-hotplug-fix.service
systemctl --user restart gamescope-hotplug-fix.service
echo "Installed and running."
