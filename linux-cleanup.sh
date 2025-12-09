#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${SCRIPT_DIR}/src/style.sh"
source "${SCRIPT_DIR}/src/helpers.sh"
source "${SCRIPT_DIR}/src/options.sh"
source "${SCRIPT_DIR}/src/steps/disk_usage.sh"
source "${SCRIPT_DIR}/src/steps/apt.sh"
source "${SCRIPT_DIR}/src/steps/journal.sh"
source "${SCRIPT_DIR}/src/steps/snap.sh"
source "${SCRIPT_DIR}/src/steps/user_cache.sh"
source "${SCRIPT_DIR}/src/steps/thumbnails.sh"
source "${SCRIPT_DIR}/src/steps/trash.sh"
source "${SCRIPT_DIR}/src/steps/pip_cache.sh"
source "${SCRIPT_DIR}/src/steps/npm_cache.sh"
source "${SCRIPT_DIR}/src/steps/docker.sh"

DRY_RUN=0
RUN_ALL=0
JOURNAL_TARGET="200M"
SKIP_SNAP=0
SKIP_CACHE=0
SKIP_THUMBNAILS=0
SKIP_TRASH=0
SKIP_PIP_CACHE=0
SKIP_NPM_CACHE=0
SKIP_DOCKER=0

main() {
  log "${BOLD}Linux Cleanup Wizard${RESET}"
  echo
  warn "This script makes changes to your system. Review each step before confirming."
  echo

  show_disk_usage "/"
  echo

  show_var_home_breakdown
  echo

  step_clean_apt
  echo

  step_clean_journal
  echo

  step_clean_snap
  echo

  step_clean_user_cache
  echo

  step_clean_thumbnails
  echo

  step_clean_trash
  echo

  step_clean_pip_cache
  echo

  step_clean_npm_cache
  echo

  step_clean_docker
  echo

  show_disk_usage "/"
  ok "Cleanup complete. Consider rebooting if many packages/snaps were removed."
}

parse_args "$@"
main
