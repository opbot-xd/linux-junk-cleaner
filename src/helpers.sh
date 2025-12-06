#!/usr/bin/env bash

# Execution helpers
run_cmd() {
  if [[ ${DRY_RUN:-0} -eq 1 ]]; then
    echo "  ${DIM}$ $*${RESET}"
    return 0
  fi

  echo "  $*"
  eval "$@"
}

confirm() {
  local prompt="$1"
  if [[ ${RUN_ALL:-0} -eq 1 ]]; then
    return 0
  fi

  read -rp "$(echo -e "${YELLOW}?${RESET} ${prompt} [y/N] ")" answer
  case "$answer" in
    y|Y|yes|YES) return 0 ;;
    *)           return 1 ;;
  esac
}

require_root_or_sudo() {
  if [[ $EUID -ne 0 ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
      err "This step needs root or sudo available."
      exit 1
    fi
  fi
}
