#!/bin/bash
set -euo pipefail

# ------------------------------
# CONFIGURATION
# ------------------------------
HOME_DIR="$HOME"

# Script name (used for log prefix)
SCRIPT_NAME="tailscale-netcheck"

# Logs directory (assume it already exists)
LOG_DIR="$HOME_DIR/logs"
LOG_FILE="$LOG_DIR/${SCRIPT_NAME}-$(date '+%Y-%m-%d').log"

# Fixed credentials file
CRED_FILE="$HOME_DIR/credentials/${SCRIPT_NAME}.conf"

# Ensure credentials file exists
if [[ ! -f "$CRED_FILE" ]]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Credential file not found: $CRED_FILE" | tee -a "$LOG_FILE"
    exit 1
fi

# Load credentials
source "$CRED_FILE"

# ------------------------------
# CLEANUP OLD LOGS (older than 7 days, script-specific)
# ------------------------------
find "$LOG_DIR" -type f -name "${SCRIPT_NAME}-*.log" -mtime +7 -exec rm -f {} \;

# ------------------------------
# RUN TAILSCALE CHECK
# ------------------------------
{
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Running Tailscale netcheck..."

    output=$(tailscale netcheck --verbose 2>&1)

    if echo "$output" | grep -q "IPv4: yes"; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] IPv4 available, sending ping..."
        curl -fsS "$API_URL"
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Ping sent successfully."
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] IPv4 not available, skipping ping."
    fi
} >> "$LOG_FILE" 2>&1