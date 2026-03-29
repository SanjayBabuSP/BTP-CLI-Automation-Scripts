#!/bin/bash

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info()    { echo -e "${BLUE}[INFO]${NC}  $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1" >&2; }
log_dry()     { echo -e "${YELLOW}[DRY-RUN]${NC} Would execute: $1"; }

check_btp_login() {
  if ! btp --info &>/dev/null; then
    log_error "Not logged in to BTP CLI. Run: btp login"
    exit 1
  fi
  log_success "BTP CLI authenticated"
}

check_command() {
  if ! command -v "$1" &>/dev/null; then
    log_error "Required command not found: $1"
    exit 1
  fi
}