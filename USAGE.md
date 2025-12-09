# How to Use It

Basic command:
```bash
./linux-cleanup.sh [options]
```

## Common Ways to Run It
- **Just start:** `./linux-cleanup.sh` – asks before removing anything
- **Preview first:** `./linux-cleanup.sh --dry-run` – shows what it will clean without actually doing it
- **Do it all:** `./linux-cleanup.sh --all` – removes everything without asking
- **Skip some stuff:** `./linux-cleanup.sh --no-trash --no-npm-cache` – skip trash and npm

## Flags You Can Use
- `--all` – remove everything without asking
- `--dry-run` – just show what would be cleaned
- `--no-snap` – skip Snap app cleanup
- `--no-cache` – skip general cache cleanup
- `--no-thumbnails` – skip picture thumbnails
- `--no-trash` – skip trash emptying
- `--no-pip-cache` – skip Python cache
- `--no-npm-cache` – skip Node.js cache
- `--no-docker` – skip Docker cleanup
- `--help` – show all options

## What It Actually Cleans
- **Installer cache** – temporary package files from installs
- **Unused packages** – packages marked for removal
- **System logs** – old log files (keeps recent ones)
- **Old app versions** – from Snap (if you use it)
- **Browser/app cache** – thumbnails and temp files
- **Trash** – emptied permanently
- **Python & Node.js cache** – if you code
- **Docker junk** – unused containers, images, volumes
- **Disk report** – shows space before and after

## Stay Safe
- **Always test first:** use `--dry-run` before running for real
- **Backup important stuff:** just in case
- **Use `--all` only when ready:** don't use it if you're unsure
- **Missing features are skipped:** if you don't have npm or Snap, those steps are skipped automatically
