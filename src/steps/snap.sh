#!/usr/bin/env bash

step_clean_snap() {
  if [[ ${SKIP_SNAP:-0} -eq 1 ]]; then
    warn "Snap cleanup explicitly disabled with --no-snap."
    return
  fi

  if ! command -v snap >/dev/null 2>&1; then
    warn "snap not installed, skipping Snap cleanup."
    return
  fi

  log "Cleaning old/disabled Snap revisions..."
  require_root_or_sudo

  local disabled
  disabled="$(snap list --all | awk '/disabled/{print $1, $2}')"

  if [[ -z "$disabled" ]]; then
    ok "No disabled Snap revisions found."
    return
  fi

  echo "$disabled" | while read -r snapname revision; do
    if confirm "Remove disabled revision ${snapname} (rev ${revision})?"; then
      run_cmd sudo snap remove "$snapname" --revision="$revision"
    else
      warn "Skipped Snap ${snapname} rev ${revision}."
    fi
  done

  ok "Snap cleanup step finished."
}
