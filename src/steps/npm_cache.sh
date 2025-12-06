#!/usr/bin/env bash

step_clean_npm_cache() {
  if [[ ${SKIP_NPM_CACHE:-0} -eq 1 ]]; then
    warn "npm cache cleanup explicitly disabled with --no-npm-cache."
    return
  fi

  if ! command -v npm >/dev/null 2>&1; then
    warn "npm not found, skipping npm cache cleanup."
    return
  fi

  log "Cleaning npm cache..."
  if confirm "Run 'npm cache clean --force'?"; then
    run_cmd npm cache clean --force
    ok "npm cache cleaned."
  else
    warn "Skipped npm cache cleanup."
  fi
}
