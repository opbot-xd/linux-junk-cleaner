#!/usr/bin/env bash

step_clean_user_cache() {
  if [[ ${SKIP_CACHE:-0} -eq 1 ]]; then
    warn "User cache cleanup explicitly disabled with --no-cache."
    return
  fi

  local cache_dir="${HOME}/.cache"

  if [[ ! -d "$cache_dir" ]]; then
    warn "No ~/.cache directory found, skipping."
    return
  fi

  log "Cleaning user cache (~/.cache)..."
  echo "Current size of ~/.cache:"
  run_cmd du -sh "$cache_dir" || true

  if confirm "Delete contents of ~/.cache for user '$USER'?"; then
    if [[ ${DRY_RUN:-0} -eq 1 ]]; then
      run_cmd "rm -rf \"${cache_dir}\"/*"
    else
      rm -rf "${cache_dir:?}/"*
    fi
    ok "~/.cache cleaned."
  else
    warn "Skipped user cache cleanup."
  fi
}
