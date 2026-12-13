# gamescope-hotplug-fix

Workaround for a **black screen in gamescope on NVIDIA after the monitor is switched off and on again**. The PC is still running, gamescope sees the monitor and reports it as active, but no picture appears until you reboot.

Tracked upstream in [ValveSoftware/gamescope#2597](https://github.com/ValveSoftware/gamescope/issues/2597).

## What it does

A small user service watches the DRM connectors. When a monitor comes back while a gamescope session is running, it runs:

```bash
gamescopectl drm_sleep_external_screen 1
sleep 2
gamescopectl drm_sleep_external_screen 0
```

The recovery commands come from the report in gamescope#2597.

## Status

Experimental.

- The two commands brought the picture back on CachyOS, RTX 4070 Super, nvidia-open 620.85.02, gamescope 3.17.0, 5120x1440 at 144 Hz with HDR and VRR over DisplayPort, when run 30 seconds after the reconnect (confirmed by eye once). A run at 15 seconds also ended with a working picture, but the black screen before it was not confirmed.
- The service, with its default 2 second delay, has run once on the same PC, about 3 seconds after the reconnect, and the picture was fine afterwards. The monitor had been off for 5 minutes, shorter than in the failures seen there, so this run does not prove that the black screen would have happened without it.

## Install

```bash
git clone https://github.com/alessandrorebosio/gamescope-hotplug-fix.git
cd gamescope-hotplug-fix
./install.sh
```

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

If the picture stays black, try a larger `DELAY`, for example 12.

## Test

`tests/run.sh` needs no GPU: it uses a fake connector and a fake `gamescopectl`.

## License

MIT, see [LICENSE](LICENSE).
