#!/usr/bin/env bash

step_clean_pip_cache() {
  if [[ ${SKIP_PIP_CACHE:-0} -eq 1 ]]; then
    warn "Pip cache cleanup explicitly disabled with --no-pip-cache."
    return
  fi

  local pip_cache_dir="${HOME}/.cache/pip"
  if [[ ! -d "$pip_cache_dir" ]]; then
    warn "No pip cache directory at $pip_cache_dir, skipping."
    return
  fi

  log "Cleaning pip cache ($pip_cache_dir)..."
  run_cmd du -sh "$pip_cache_dir" || true

  if confirm "Delete pip cache contents?"; then
    if [[ ${DRY_RUN:-0} -eq 1 ]]; then
      run_cmd "rm -rf \"${pip_cache_dir}\"/*"
    else
      rm -rf "${pip_cache_dir:?}/"*
    fi
    ok "Pip cache cleaned."
  else
    warn "Skipped pip cache cleanup."
  fi
}
