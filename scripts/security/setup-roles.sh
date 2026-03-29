#!/bin/bash
set -euo pipefail

source "$(dirname "$0")/../utils/logger.sh"

DRY_RUN="${DRY_RUN:-false}"
GLOBAL_ACCOUNT="${BTP_GLOBAL_ACCOUNT:-}"
CONFIG_FILE="${1:-configs/dev-config.json}"

check_command "btp"
check_command "jq"
check_btp_login

[ "$DRY_RUN" = "true" ] && log_warn "DRY-RUN MODE"

ROLE_COLLECTIONS=$(jq -c '.roleCollections[]' "$CONFIG_FILE")

echo "$ROLE_COLLECTIONS" | while IFS= read -r rc; do
  RC_NAME=$(echo "$rc" | jq -r '.name')
  RC_DESC=$(echo "$rc" | jq -r '.description')

  log_info "Processing role collection: $RC_NAME"

  EXISTING=$(btp list security/role-collection \
    --global-account "$GLOBAL_ACCOUNT" \
    --output json 2>/dev/null | jq -r --arg name "$RC_NAME" '.value[]? | select(.name==$name) | .name' || true)

  if [ -n "$EXISTING" ]; then
    log_warn "Role collection '$RC_NAME' already exists. Skipping creation."
  else
    CMD="btp create security/role-collection \"$RC_NAME\" \
      --global-account $GLOBAL_ACCOUNT \
      --description \"$RC_DESC\""

    if [ "$DRY_RUN" = "true" ]; then
      log_dry "$CMD"
    else
      eval "$CMD"
      log_success "Created role collection: $RC_NAME"
    fi
  fi
done

log_success "Role setup complete"