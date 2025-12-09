#!/usr/bin/env bash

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
  --no-thumbnails   Skip thumbnail cache cleanup
  --no-trash        Skip user trash cleanup
  --no-pip-cache    Skip pip cache cleanup
  --no-npm-cache    Skip npm cache cleanup
  --no-docker       Skip Docker cleanup
  --help            Show this help message

EOF
}

parse_args() {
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
      --no-thumbnails)
        SKIP_THUMBNAILS=1
        shift
        ;;
      --no-trash)
        SKIP_TRASH=1
        shift
        ;;
      --no-pip-cache)
        SKIP_PIP_CACHE=1
        shift
        ;;
      --no-npm-cache)
        SKIP_NPM_CACHE=1
        shift
        ;;
      --no-docker)
        SKIP_DOCKER=1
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
}
