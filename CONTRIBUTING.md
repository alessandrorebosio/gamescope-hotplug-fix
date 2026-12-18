# Contributing

Reports from other hardware are the most useful contribution: GPU, driver, gamescope version, monitor and connection, what you tried, and whether the picture came back. Use the **Hardware report** issue template.

For code changes:

1. `make test` and `make lint` must pass.
2. Keep the script's behaviour covered by `tests/run.sh` (it uses a fake connector and a fake `gamescopectl`).
3. Do not claim the fix works on hardware you did not test; the README's Status section is deliberately conservative.
