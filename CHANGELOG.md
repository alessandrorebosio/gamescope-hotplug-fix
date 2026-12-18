# Changelog

## Unreleased

- Move the script to `bin/` and the unit to `systemd/`.
- Installer and uninstaller are testable (`BIN_DIR`, `UNIT_DIR`, `SKIP_SYSTEMCTL`), portable (no `install -D`) and write the real path into the unit's `ExecStart`.
- Add Makefile, CI (ShellCheck + tests), docs, issue templates, contributing guide.
- Tests now cover install/uninstall and static checks.

## Earlier history

- Cycle gamescope's output when the monitor comes back.
- Timeout on `gamescopectl` and a pause between cycles.
- Do not miss a reconnect during the pause between cycles; log a missing socket.
- README: record the first run on real hardware.
