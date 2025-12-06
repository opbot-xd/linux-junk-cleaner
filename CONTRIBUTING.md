# Contributing

Thanks for considering a contribution! This project is a small Bash utility, so changes stay simple and readable.

## How to contribute
1. Fork the repo and create a feature branch (`git checkout -b feature/your-idea`).
2. Make changes with clear commit messages.
3. Keep scripts POSIX/Bash portable and readable; add small comments only when code is non-obvious.
4. Run a quick smoke test: `./linux-cleanup.sh --dry-run` to ensure nothing crashes.
5. Open a PR describing the change, risk, and test steps.

## Style guidelines
- Prefer small, focused functions under `src/steps/`.
- Avoid hard-coding distro specifics beyond APT/systemd/Snap checks.
- Keep output concise and human-friendly.
- Default to safe behavior; anything destructive should be gated by confirmation or flags.

## Adding a new cleanup step
1. Create `src/steps/<name>.sh` with a `step_<name>()` function.
2. Source it from `linux-cleanup.sh`.
3. Wire it into the main flow where it makes sense.
4. Document the new step in `README` and `USAGE.md`.

## Reporting issues
- Include distro info, `bash --version`, and the command you ran.
- If possible, include the `--dry-run` output for clarity.
