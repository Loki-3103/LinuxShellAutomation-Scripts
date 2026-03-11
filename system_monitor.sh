#!/bin/bash
# ============================================================
# system_monitor.sh
# Author : Logesh T
# Description: Monitors CPU, memory, disk, and running
#              processes. Logs alerts when thresholds exceeded.
# Usage  : bash system_monitor.sh
#          Or schedule with cron:
#          */5 * * * * /path/to/system_monitor.sh
# ============================================================

set -euo pipefail

# ── Thresholds ───────────────────────────────────────────────
CPU_THRESHOLD=80      # Alert if CPU% > 80
MEM_THRESHOLD=85      # Alert if Memory% > 85
DISK_THRESHOLD=90     # Alert if Disk% > 90
TOP_N_PROCS=5         # Number of top processes to show

# ── Log setup ────────────────────────────────────────────────
LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/system_monitor_$(date +%Y%m%d).log"
mkdir -p "$LOG_DIR"

# ── Helpers ──────────────────────────────────────────────────
log() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

separator() {
    log "INFO" "$(printf '─%.0s' {1..50})"
}

# ── CPU Usage ────────────────────────────────────────────────
check_cpu() {
    # Get idle% from top, calculate usage%
    local idle
    idle=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | tr -d '%,')
    local usage
    usage=$(echo "100 - $idle" | bc)
    usage=${usage%.*}  # trim decimals

    log "INFO" "CPU Usage: ${usage}%"

    if [ "$usage" -gt "$CPU_THRESHOLD" ]; then
        log "ALERT" "CPU usage is HIGH: ${usage}% (threshold: ${CPU_THRESHOLD}%)"
    fi
}

# ── Memory Usage ─────────────────────────────────────────────
check_memory() {
    local mem_info
    mem_info=$(free -m | awk 'NR==2{printf "Used: %sMB / Total: %sMB (%.1f%%)", $3, $2, $3*100/$2}')
    log "INFO" "Memory — $mem_info"

    local usage_pct
    usage_pct=$(free | awk 'NR==2{printf "%.0f", $3*100/$2}')

    if [ "$usage_pct" -gt "$MEM_THRESHOLD" ]; then
        log "ALERT" "Memory usage is HIGH: ${usage_pct}% (threshold: ${MEM_THRESHOLD}%)"
    fi
}

# ── Disk Usage ───────────────────────────────────────────────
check_disk() {
    log "INFO" "Disk Usage:"
    df -h --output=source,size,used,avail,pcent,target | tail -n +2 | while read -r line; do
        pct=$(echo "$line" | awk '{print $5}' | tr -d '%')
        log "INFO" "  $line"
        if [ "$pct" -gt "$DISK_THRESHOLD" ] 2>/dev/null; then
            local mount
            mount=$(echo "$line" | awk '{print $6}')
            log "ALERT" "Disk usage HIGH on $mount: ${pct}% (threshold: ${DISK_THRESHOLD}%)"
        fi
    done
}

# ── Top Processes ─────────────────────────────────────────────
check_top_processes() {
    log "INFO" "Top $TOP_N_PROCS processes by CPU:"
    ps aux --sort=-%cpu | awk 'NR==1 || NR<='"$((TOP_N_PROCS+1))"'' | \
        awk '{printf "  %-10s %-6s %-6s %s\n", $1, $2, $3, $11}' | \
        while IFS= read -r line; do
            log "INFO" "$line"
        done

    log "INFO" "Top $TOP_N_PROCS processes by Memory:"
    ps aux --sort=-%mem | awk 'NR==1 || NR<='"$((TOP_N_PROCS+1))"'' | \
        awk '{printf "  %-10s %-6s %-6s %s\n", $1, $2, $4, $11}' | \
        while IFS= read -r line; do
            log "INFO" "$line"
        done
}

# ── Uptime ───────────────────────────────────────────────────
check_uptime() {
    local uptime_info
    uptime_info=$(uptime -p)
    log "INFO" "System Uptime: $uptime_info"
}

# ── Main ─────────────────────────────────────────────────────
main() {
    separator
    log "INFO" "System Monitor Report — $(hostname)"
    separator
    check_uptime
    check_cpu
    check_memory
    check_disk
    check_top_processes
    separator
    log "INFO" "Report complete. Log: $LOG_FILE"
}

main
