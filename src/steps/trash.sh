#!/usr/bin/env bash

step_clean_trash() {
  if [[ ${SKIP_TRASH:-0} -eq 1 ]]; then
    warn "Trash cleanup explicitly disabled with --no-trash."
    return
  fi

  local trash_dir="${HOME}/.local/share/Trash/files"
  if [[ ! -d "$trash_dir" ]]; then
    warn "No trash directory at $trash_dir, skipping."
    return
  fi

  log "Cleaning user trash ($trash_dir)..."
  run_cmd du -sh "$trash_dir" || true

  if confirm "Empty the trash for user '$USER'?"; then
    if [[ ${DRY_RUN:-0} -eq 1 ]]; then
      run_cmd "rm -rf \"${trash_dir}\"/*"
    else
      rm -rf "${trash_dir:?}/"*
    fi
    ok "Trash emptied."
  else
    warn "Skipped trash cleanup."
  fi
}
