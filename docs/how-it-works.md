# How it works

`bin/gamescope-hotplug-fix` is a single bash script, run as a systemd **user** service. It does one thing: when a monitor reconnects during a gamescope session, it turns gamescope's external screen off and on once.

## Detection

Every `POLL` seconds the script reads `/sys/class/drm/card*-*/status` and builds the list of connectors that report `connected`. A connector that is connected now but was **not** in the previous list is a reconnect.

## Reaction

For each reconnected connector:

1. **Cooldown.** If a cycle ran less than `COOLDOWN` seconds ago, the connector is left out of the "seen" list so it is picked up again on a later poll, not lost.
2. **Delay.** Wait `DELAY` seconds, then check the connector is still connected (it may have gone away again).
3. **Find the session.** Read `GAMESCOPE_WAYLAND_DISPLAY` from `$XDG_RUNTIME_DIR/gamescope-environment`. If there is no value, there is no gamescope session (for example on the desktop) and nothing happens. If the socket `$XDG_RUNTIME_DIR/<display>` does not exist, a line is logged and nothing happens.
4. **Cycle.** Run `gamescopectl drm_sleep_external_screen 1`, wait `OFF_TIME` seconds, run `gamescopectl drm_sleep_external_screen 0`.

## Safety nets

- `gamescopectl` runs under `timeout 10` (when `timeout` exists), so a hung call cannot leave the service stuck.
- Turning the screen back on is retried up to 5 times.
- An `EXIT` trap turns the screen back on if the service is stopped between the "off" and "on" calls, so stopping or restarting it never leaves the display asleep.

## Configuration

| Variable | Default | Meaning |
|---|---|---|
| `DELAY` | 2 | Seconds to wait after the monitor is back |
| `OFF_TIME` | 2 | Seconds the output stays off |
| `POLL` | 1 | How often the connectors are checked |
| `COOLDOWN` | 10 | Minimum whole seconds between two cycles |
| `SYSFS` | `/sys/class/drm` | Where to read connector status (test hook) |
| `SKIP_SOCKET_CHECK` | unset | Skip the socket existence check (test hook) |

Set them with `systemctl --user edit gamescope-hotplug-fix`:

```ini
[Service]
Environment=DELAY=12
```

## Limits

This is a workaround for [ValveSoftware/gamescope#2597](https://github.com/ValveSoftware/gamescope/issues/2597), not a fix. It reacts to `/sys/class/drm` status changes only, and it assumes `gamescopectl` and the `gamescope-environment` file are provided by your gamescope session.
