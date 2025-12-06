#!/usr/bin/env bash

# Styling and logging helpers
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
