#!/usr/bin/env bash

step_clean_apt() {
  log "Cleaning APT caches and unused packages..."
  require_root_or_sudo

  if confirm "Run 'apt clean' to clear package cache?"; then
    run_cmd sudo apt clean
    ok "apt clean completed."
  else
    warn "Skipped apt clean."
  fi

  if confirm "Run 'apt autoremove --purge' to remove unused packages?"; then
    run_cmd sudo apt autoremove --purge -y
    ok "apt autoremove completed."
  else
    warn "Skipped apt autoremove."
  fi
}
