# Gentle Warning

This tool changes system state (cleans caches, trims logs, removes old packages/snaps). It is designed to be cautious and interactive, but you should:

- Run `--dry-run` first to see commands before they execute.
- Review prompts; use `--all` only when you are comfortable running every step.
- Understand that skipping sudo/root will limit some steps.

If a feature is unavailable (no `snap`, no `journalctl`), that step is skipped automatically.
