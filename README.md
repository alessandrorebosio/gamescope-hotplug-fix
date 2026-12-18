# gamescope-hotplug-fix

[![CI](https://github.com/alessandrorebosio/gamescope-hotplug-fix/actions/workflows/ci.yml/badge.svg)](https://github.com/alessandrorebosio/gamescope-hotplug-fix/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Workaround for a **black screen in gamescope on NVIDIA after the monitor is switched off and on again**. The PC is still running, gamescope sees the monitor and reports it as active, but no picture appears until you reboot.

Tracked upstream in [ValveSoftware/gamescope#2597](https://github.com/ValveSoftware/gamescope/issues/2597).

## What it does

A small systemd user service watches the DRM connectors. When a monitor comes back while a gamescope session is running, it runs:

```bash
gamescopectl drm_sleep_external_screen 1
sleep 2
gamescopectl drm_sleep_external_screen 0
```

The recovery commands come from the report in gamescope#2597. Details: [how it works](docs/how-it-works.md).

## Status

**Experimental.**

- The two commands brought the picture back on CachyOS, RTX 4070 Super, nvidia-open 620.85.02, gamescope 3.17.0, 5120x1440 at 144 Hz with HDR and VRR over DisplayPort, when run 30 seconds after the reconnect (confirmed by eye once). A run at 15 seconds also ended with a working picture, but the black screen before it was not confirmed.
- The service, with its default 2 second delay, has run once on the same PC, about 3 seconds after the reconnect, and the picture was fine afterwards. The monitor had been off for 5 minutes, shorter than in the failures seen there, so this run does not prove that the black screen would have happened without it.

## Requirements

- Linux with systemd (user services) and bash
- gamescope with `gamescopectl`
- A gamescope session that writes `$XDG_RUNTIME_DIR/gamescope-environment` (the script reads `GAMESCOPE_WAYLAND_DISPLAY` from it)

## Install

```bash
git clone https://github.com/alessandrorebosio/gamescope-hotplug-fix.git
cd gamescope-hotplug-fix
./install.sh        # or: make install
```

No root needed: it installs to `~/.local/bin` and `~/.config/systemd/user`.

Logs: `journalctl --user -u gamescope-hotplug-fix`

Uninstall: `./uninstall.sh`

## Settings

Environment variables, in seconds, set with `systemctl --user edit gamescope-hotplug-fix`:

| Variable | Default | Meaning |
|---|---|---|
| `DELAY` | 2 | Wait after the monitor is back |
| `OFF_TIME` | 2 | How long the output stays off |
| `POLL` | 1 | How often the connectors are checked |
| `COOLDOWN` | 10 | Minimum whole seconds between two cycles |

If the picture stays black, try a larger `DELAY`, for example 12. More in [troubleshooting](docs/troubleshooting.md).

## Repository layout

```
bin/gamescope-hotplug-fix        the service script
systemd/*.service                user unit
install.sh, uninstall.sh         per-user install / removal
tests/run.sh                     offline test-suite
docs/                            how it works, troubleshooting
.github/                         CI and issue templates
```

## Development

```bash
make test    # no GPU needed: fake connector + fake gamescopectl
make lint    # shellcheck
```

The tests check the script's logic (one cycle per reconnect, cooldown, screen restored when stopped halfway, installer). They do **not** prove the fix on real NVIDIA hardware; see [Status](#status). See [CONTRIBUTING](CONTRIBUTING.md).

## License

MIT, see [LICENSE](LICENSE).
