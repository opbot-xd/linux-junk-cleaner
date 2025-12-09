#!/usr/bin/env bash

step_clean_docker() {
  if [[ ${SKIP_DOCKER:-0} -eq 1 ]]; then
    warn "Docker cleanup explicitly disabled with --no-docker."
    return
  fi

  if ! command -v docker >/dev/null 2>&1; then
    warn "docker not installed, skipping Docker cleanup."
    return
  fi

  log "Cleaning Docker junk..."
  require_root_or_sudo

  if confirm "Remove unused Docker containers, images, volumes, and networks?"; then
    run_cmd sudo docker system prune -a --volumes -f
    ok "Docker cleanup completed."
  else
    warn "Skipped Docker cleanup."
  fi
}
