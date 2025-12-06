#!/usr/bin/env bash

step_clean_thumbnails() {
  if [[ ${SKIP_THUMBNAILS:-0} -eq 1 ]]; then
    warn "Thumbnail cache cleanup explicitly disabled with --no-thumbnails."
    return
  fi

  local thumb_dir="${HOME}/.cache/thumbnails"
  if [[ ! -d "$thumb_dir" ]]; then
    warn "No thumbnail cache found at $thumb_dir, skipping."
    return
  fi

  log "Cleaning thumbnail cache ($thumb_dir)..."
  run_cmd du -sh "$thumb_dir" || true

  if confirm "Delete contents of the thumbnail cache?"; then
    if [[ ${DRY_RUN:-0} -eq 1 ]]; then
      run_cmd "rm -rf \"${thumb_dir}\"/*"
    else
      rm -rf "${thumb_dir:?}/"*
    fi
    ok "Thumbnail cache cleaned."
  else
    warn "Skipped thumbnail cache cleanup."
  fi
}
