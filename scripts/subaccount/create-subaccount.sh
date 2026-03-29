#!/bin/bash
set -euo pipefail

source "$(dirname "$0")/../utils/logger.sh"

# ── Configuration ──────────────────────────────────────────────────
DRY_RUN="${DRY_RUN:-false}"
GLOBAL_ACCOUNT="${BTP_GLOBAL_ACCOUNT:-}"
CONFIG_FILE="${1:-configs/dev-config.json}"

# ── Validate inputs ────────────────────────────────────────────────
check_command "btp"
check_command "jq"

if [ -z "$GLOBAL_ACCOUNT" ]; then
  log_error "BTP_GLOBAL_ACCOUNT env variable is required"
  log_info  "Copy .env.example to .env and fill in your values"
  exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
  log_error "Config file not found: $CONFIG_FILE"
  exit 1
fi

check_btp_login

# ── Read config ────────────────────────────────────────────────────
SUBACCOUNTS=$(jq -c '.subaccounts[]' "$CONFIG_FILE")

log_info "Starting subaccount setup from: $CONFIG_FILE"
log_info "Global Account: $GLOBAL_ACCOUNT"
[ "$DRY_RUN" = "true" ] && log_warn "DRY-RUN MODE — no changes will be made"

# ── Process each subaccount ────────────────────────────────────────
echo "$SUBACCOUNTS" | while IFS= read -r sa; do
  NAME=$(echo "$sa" | jq -r '.name')
  DISPLAY_NAME=$(echo "$sa" | jq -r '.displayName')
  SUBDOMAIN=$(echo "$sa" | jq -r '.subdomain')
  REGION=$(echo "$sa" | jq -r '.region')
  DESCRIPTION=$(echo "$sa" | jq -r '.description')

  log_info "Processing subaccount: $DISPLAY_NAME ($NAME)"

  # Check if subaccount already exists
  EXISTING=$(btp list accounts/subaccount \
    --global-account "$GLOBAL_ACCOUNT" \
    --output json 2>/dev/null | jq -r --arg name "$NAME" '.value[]? | select(.displayName==$name) | .guid' || true)

  if [ -n "$EXISTING" ]; then
    log_warn "Subaccount '$DISPLAY_NAME' already exists (guid: $EXISTING). Skipping."
    continue
  fi

  CMD="btp create accounts/subaccount \
    --global-account $GLOBAL_ACCOUNT \
    --display-name \"$DISPLAY_NAME\" \
    --subdomain $SUBDOMAIN \
    --region $REGION \
    --description \"$DESCRIPTION\""

  if [ "$DRY_RUN" = "true" ]; then
    log_dry "$CMD"
  else
    log_info "Creating subaccount: $DISPLAY_NAME"
    eval "$CMD"
    log_success "Created: $DISPLAY_NAME"
  fi
done

log_success "Subaccount setup complete"