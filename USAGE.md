# Usage Guide

Detailed usage for `linux-cleanup.sh`.

## Invocation
```bash
./linux-cleanup.sh [options]
```

## Common flows
- Interactive default: `./linux-cleanup.sh`
- Run everything without prompts: `./linux-cleanup.sh --all`
- Dry-run (print commands only): `./linux-cleanup.sh --dry-run`
- Tune journal size and skip snap: `./linux-cleanup.sh --journal-size 100M --no-snap`
- Skip user cache: `./linux-cleanup.sh --no-cache`
- Skip user junk (trash + thumbnails): `./linux-cleanup.sh --no-trash --no-thumbnails`

## Options
- `--all` — run all cleanup steps non-interactively
- `--dry-run` — print commands instead of executing
- `--journal-size <N>` — target size for systemd journal (default `200M`, e.g., `100M`, `1G`)
- `--no-snap` — skip Snap cleanup
- `--no-cache` — skip `~/.cache` cleanup
- `--no-thumbnails` — skip thumbnail cache cleanup
- `--no-trash` — skip user trash cleanup
- `--no-pip-cache` — skip pip cache cleanup
- `--no-npm-cache` — skip npm cache cleanup
- `-h | --help` — show help text

## What each step does
- Disk usage snapshot: `df -h /`
- APT cleanup: `apt clean` then `apt autoremove --purge -y`
- Journal trim: `journalctl --vacuum-size=<target>` if available
- Snap cleanup: remove disabled revisions only
- User cache: delete contents of `~/.cache` for the current user
- Thumbnails: delete contents of `~/.cache/thumbnails`
- Trash: empty `~/.local/share/Trash/files` (**permanent delete of items in trash**)
- Pip cache: delete contents of `~/.cache/pip`
- npm cache: run `npm cache clean --force` when npm is available
- Size breakdown: `du -h --max-depth=1 /var /usr /home`

## Safety tips
- Prefer `--dry-run` first to see what would happen.
- Keep backups of important data.
- Run under sudo-capable user (or root) when you want privileged steps.
- On minimal systems without `snap` or `journalctl`, those steps are skipped automatically.
