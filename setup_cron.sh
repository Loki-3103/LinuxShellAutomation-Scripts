#!/bin/bash
# ============================================================
# setup_cron.sh
# Author : Logesh T
# Description: Registers system_monitor.sh as a cron job
#              to run every 5 minutes automatically.
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MONITOR_SCRIPT="$SCRIPT_DIR/system_monitor.sh"

# Ensure the script is executable
chmod +x "$MONITOR_SCRIPT"
chmod +x "$SCRIPT_DIR/file_manager.sh"

# Check if cron job already exists
CRON_ENTRY="*/5 * * * * $MONITOR_SCRIPT >> $HOME/logs/cron_monitor.log 2>&1"

if crontab -l 2>/dev/null | grep -qF "$MONITOR_SCRIPT"; then
    echo "[INFO] Cron job already exists for system_monitor.sh"
else
    # Add new cron job
    ( crontab -l 2>/dev/null; echo "$CRON_ENTRY" ) | crontab -
    echo "[INFO] Cron job added: runs every 5 minutes"
    echo "[INFO] Entry: $CRON_ENTRY"
fi

echo ""
echo "Current crontab:"
crontab -l
