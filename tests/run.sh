#!/usr/bin/env bash
# Fake connector + fake gamescopectl: one reconnect must give exactly "1" then "0".
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd); t=$(mktemp -d); pid=
trap '[ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "${t:?}"' EXIT
mkdir -p "$t/drm/card1-DP-1" "$t/bin" "$t/run"
printf '#!/bin/sh\necho "$GAMESCOPE_WAYLAND_DISPLAY $*" >> "%s/calls"\n' "$t" > "$t/bin/gamescopectl"
chmod +x "$t/bin/gamescopectl"; : > "$t/calls"
status() { echo "$1" > "$t/drm/card1-DP-1/status"; }
start() { PATH="$t/bin:$PATH" SYSFS="$t/drm" XDG_RUNTIME_DIR="$t/run" SKIP_SOCKET_CHECK=1 DELAY=1 OFF_TIME=${1:-0.2} POLL=0.2 COOLDOWN=${2:-0} "$here/bin/gamescope-hotplug-fix" & pid=$!; }
expect() { [ "$(cat "$t/calls")" = "$1" ] || { echo "FAIL $2: got [$(cat "$t/calls")]"; exit 1; }; echo "ok   $2"; }
on=$'gs-0 drm_sleep_external_screen 1\ngs-0 drm_sleep_external_screen 0'

status connected; start; sleep 1.5; expect "" "nothing at start"
status disconnected; sleep 0.6; status connected; sleep 2; expect "" "no gamescope session"
echo GAMESCOPE_WAYLAND_DISPLAY=gs-0 > "$t/run/gamescope-environment"
status disconnected; sleep 0.6; status connected; sleep 2.5; expect "$on" "one cycle per reconnect"
: > "$t/calls"; status disconnected; sleep 0.6; status connected; sleep 0.5; status disconnected; sleep 2; expect "" "gone again during the delay"
kill "$pid"; wait "$pid" || true
start 30; sleep 0.6; status connected; sleep 2.5; kill "$pid"; pkill -P "$pid" sleep || true; wait "$pid" || true; expect "$on" "screen restored when stopped halfway"
: > "$t/calls"; status connected; start 0.2 5; sleep 0.6; status disconnected; sleep 0.6; status connected; sleep 2
status disconnected; sleep 0.6; status connected; sleep 1; expect "$on" "second reconnect waits for the cooldown"
sleep 6; expect "$on"$'\n'"$on" "and is not lost"

# Installer: installs into temp dirs, points the unit at the installed script, and uninstalls cleanly.
i=$(mktemp -d); trap '[ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "${t:?}" "${i:?}"' EXIT
BIN_DIR="$i/bin" UNIT_DIR="$i/units" SKIP_SYSTEMCTL=1 "$here/install.sh" >/dev/null 2>&1
[ -x "$i/bin/gamescope-hotplug-fix" ] && grep -qx "ExecStart=$i/bin/gamescope-hotplug-fix" "$i/units/gamescope-hotplug-fix.service" \
    && echo "ok   install puts the script and a matching unit in place" || { echo "FAIL install"; exit 1; }
BIN_DIR="$i/bin" UNIT_DIR="$i/units" SKIP_SYSTEMCTL=1 "$here/uninstall.sh" >/dev/null 2>&1
[ ! -e "$i/bin/gamescope-hotplug-fix" ] && [ ! -e "$i/units/gamescope-hotplug-fix.service" ] \
    && echo "ok   uninstall removes both files" || { echo "FAIL uninstall"; exit 1; }

# Static checks.
for f in bin/gamescope-hotplug-fix install.sh uninstall.sh tests/run.sh; do bash -n "$here/$f" && echo "ok   bash -n $f" || { echo "FAIL bash -n $f"; exit 1; }; done
grep -q '^ExecStart=' "$here/systemd/gamescope-hotplug-fix.service" && grep -q '^\[Install\]' "$here/systemd/gamescope-hotplug-fix.service" \
    && echo "ok   unit has ExecStart and [Install]" || { echo "FAIL unit"; exit 1; }
