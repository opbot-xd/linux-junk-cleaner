#!/usr/bin/env bash

show_disk_usage() {
  local target="${1:-/}"
  log "Disk usage for ${target}:"
  run_cmd df -h "${target}"
}

show_var_home_breakdown() {
  log "Quick breakdown of /var, /usr, and /home (max depth 1)..."
  for path in /var /usr /home; do
    if [[ -d "$path" ]]; then
      echo -e "${DIM}=== $path ===${RESET}"
      run_cmd du -h --max-depth=1 "$path" 2>/dev/null || true
      echo
    fi
  done
}
