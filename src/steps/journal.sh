#!/usr/bin/env bash

step_clean_journal() {
  if ! command -v journalctl >/dev/null 2>&1; then
    warn "journalctl not found, skipping journal cleanup."
    return
  fi

  log "Cleaning systemd journal (target: ${JOURNAL_TARGET})..."
  require_root_or_sudo

  if confirm "Vacuum systemd journal to ~${JOURNAL_TARGET}?"; then
    run_cmd sudo journalctl --vacuum-size="${JOURNAL_TARGET}"
    ok "Journal cleanup completed."
  else
    warn "Skipped journal cleanup."
  fi
}
