# Troubleshooting

## Is the service running?

```bash
systemctl --user status gamescope-hotplug-fix
journalctl --user -u gamescope-hotplug-fix -f
```

On a reconnect you should see `<connector> is back, cycling the output`.

## Nothing happens on reconnect

| Log / symptom | Cause | What to check |
|---|---|---|
| No log line at all | The connector never reports `disconnected` -> `connected` | `watch -n1 'cat /sys/class/drm/card*-*/status'` while switching the monitor off and on |
| `... is back, but there is no socket at ...` | gamescope's socket is missing or the display name is stale | `cat $XDG_RUNTIME_DIR/gamescope-environment` and `ls $XDG_RUNTIME_DIR` |
| Silent, even though the monitor came back | No `GAMESCOPE_WAYLAND_DISPLAY` in `gamescope-environment`: no gamescope session | Expected on a desktop session |
| `could not turn the screen off` / `could not turn the screen back on` | `gamescopectl` failed or timed out | Run `gamescopectl drm_sleep_external_screen 0` by hand to bring the screen back |

## The picture is still black after the cycle

Increase `DELAY` (for example `Environment=DELAY=12`; see [how it works](how-it-works.md#configuration)). In the one real-hardware report in the README, the manual commands worked 15 and 30 seconds after the reconnect.

## Recover by hand

```bash
gamescopectl drm_sleep_external_screen 1
sleep 2
gamescopectl drm_sleep_external_screen 0
```

If the screen stays dark after stopping the service, the last command above turns it back on.
