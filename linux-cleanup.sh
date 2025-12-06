#!/usr/bin/env bash
#
# linux-cleanup.sh
# Opinionated disk cleanup for Debian/Ubuntu-like systems.
#
# Actions:
#   - apt clean + autoremove
#   - trim systemd journal size
#   - remove old/disabled Snap revisions
#   - clean user cache (~/.cache)
#   - show disk usage before/after
#
# Usage:
#   ./linux-cleanup.sh          # interactive default
#   ./linux-cleanup.sh --all    # non-interactive, run everything
#   ./linux-cleanup.sh --dry-run
#   ./linux-cleanup.sh --help
#

set -euo pipefail

### Styling helpers ###########################################################

if [[ -t 1 ]]; then
  BOLD="$(tput bold 2>/dev/null || echo '')"
  DIM="$(tput dim 2>/dev/null || echo '')"
  RED="$(tput setaf 1 2>/dev/null || echo '')"
  GREEN="$(tput setaf 2 2>/dev/null || echo '')"
  YELLOW="$(tput setaf 3 2>/dev/null || echo '')"
  BLUE="$(tput setaf 4 2>/dev/null || echo '')"
  RESET="$(tput sgr0 2>/dev/null || echo '')"
else
  BOLD=""; DIM=""; RED=""; GREEN=""; YELLOW=""; BLUE=""; RESET=""
fi

log()   { echo -e "${BLUE}[*]${RESET} $*"; }
ok()    { echo -e "${GREEN}[✓]${RESET} $*"; }
warn()  { echo -e "${YELLOW}[!]${RESET} $*"; }
err()   { echo -e "${RED}[x]${RESET} $*" >&2; }

DRY_RUN=0
RUN_ALL=0
JOURNAL_TARGET="200M"

usage() {
  cat <<EOF
${BOLD}linux-cleanup.sh${RESET} - opinionated disk cleanup tool

${BOLD}Usage:${RESET}
  $0 [options]

${BOLD}Options:${RESET}
  --all             Run all cleanup steps non-interactively
  --dry-run         Show what would be done, but don't execute
  --journal-size N  Target size for systemd journal (default: ${JOURNAL_TARGET})
                    Example: 100M, 1G
  --no-snap         Skip Snap cleanup
  --no-cache        Skip ~/.cache cleanup
  --help            Show this help message

EOF
}

SKIP_SNAP=0
SKIP_CACHE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --all)
      RUN_ALL=1
      shift
      ;;
    --journal-size)
      JOURNAL_TARGET="${2:-$JOURNAL_TARGET}"
      shift 2
      ;;
    --no-snap)
      SKIP_SNAP=1
      shift
      ;;
    --no-cache)
      SKIP_CACHE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      err "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

run_cmd() {
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "  ${DIM}\$ $*${RESET}"
  else
    echo "  \$ $*"
    eval "$@"
  fi
}

confirm() {
  local prompt="$1"
  if [[ $RUN_ALL -eq 1 ]]; then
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
      err "This script needs root or sudo for some actions."
      exit 1
    fi
  fi
}

### Cleanup steps #############################################################

show_disk_usage() {
  log "Disk usage for root filesystem:"
  run_cmd df -h /
}

clean_apt() {
  log "Cleaning APT caches and unused packages..."
  require_root_or_sudo

  if confirm "Run 'apt clean' to clear package cache?"; then
    run_cmd sudo apt clean
    ok "apt clean completed."
  else
    warn "Skipped apt clean."
  fi

  if confirm "Run 'apt autoremove --purge' to remove unused packages?"; then
    run_cmd sudo apt autoremove --purge -y
    ok "apt autoremove completed."
  else
    warn "Skipped apt autoremove."
  fi
}

clean_journal() {
  if ! command -v journalctl >/dev/null 2>&1; then
    warn "journalctl not found, skipping journal cleanup."
    return
  fi

  log "Cleaning systemd journal (target: ${JOURNAL_TARGET})..."
  require_root_or_sudo

  if confirm "Vacuum systemd journal to ~${JOURNAL_TARGET}?"; then
    run_cmd sudo journalctl --vacuum-size="${JOURNAL_TARGET}"
    ok "Journal cleanup completed."
  else
    warn "Skipped journal cleanup."
  fi
}

clean_snap() {
  if [[ $SKIP_SNAP -eq 1 ]]; then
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

clean_user_cache() {
  if [[ $SKIP_CACHE -eq 1 ]]; then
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
    if [[ $DRY_RUN -eq 1 ]]; then
      run_cmd "rm -rf \"${cache_dir}\"/*"
    else
      rm -rf "${cache_dir:?}/"*
    fi
    ok "~/.cache cleaned."
  else
    warn "Skipped user cache cleanup."
  fi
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

### Main ######################################################################

log "${BOLD}Linux Cleanup Wizard${RESET}"
echo
warn "This script makes changes to your system. Review each step before confirming."
echo

show_disk_usage
echo

show_var_home_breakdown
echo

clean_apt
echo

clean_journal
echo

clean_snap
echo

clean_user_cache
echo

show_disk_usage
ok "Cleanup complete. Consider rebooting if many packages/snaps were removed."
