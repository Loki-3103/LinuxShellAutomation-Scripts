#!/bin/bash
# ============================================================
# file_manager.sh
# Author : Logesh T
# Description: Automates file organization by extension,
#              cleans up empty directories, and logs activity.
# Usage  : bash file_manager.sh [TARGET_DIR]
# ============================================================

set -euo pipefail

# ── Config ──────────────────────────────────────────────────
TARGET_DIR="${1:-$HOME/Downloads}"
LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/file_manager_$(date +%Y%m%d_%H%M%S).log"

# Extension → folder mapping
declare -A EXT_MAP=(
    ["pdf"]="Documents/PDFs"
    ["doc"]="Documents/Word"
    ["docx"]="Documents/Word"
    ["txt"]="Documents/Text"
    ["xlsx"]="Documents/Spreadsheets"
    ["csv"]="Documents/Spreadsheets"
    ["jpg"]="Media/Images"
    ["jpeg"]="Media/Images"
    ["png"]="Media/Images"
    ["gif"]="Media/Images"
    ["mp4"]="Media/Videos"
    ["mkv"]="Media/Videos"
    ["mp3"]="Media/Audio"
    ["wav"]="Media/Audio"
    ["zip"]="Archives"
    ["tar"]="Archives"
    ["gz"]="Archives"
    ["sh"]="Scripts"
    ["py"]="Scripts"
)

# ── Helpers ──────────────────────────────────────────────────
log() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

init() {
    mkdir -p "$LOG_DIR"
    if [ ! -d "$TARGET_DIR" ]; then
        log "ERROR" "Target directory '$TARGET_DIR' does not exist."
        exit 1
    fi
    log "INFO" "Starting file manager on: $TARGET_DIR"
}

# ── Move files by extension ──────────────────────────────────
organize_files() {
    local moved=0
    local skipped=0

    while IFS= read -r -d '' file; do
        # Skip directories and hidden files
        [ -f "$file" ] || continue
        filename=$(basename "$file")
        [[ "$filename" == .* ]] && continue

        ext="${filename##*.}"
        ext=$(echo "$ext" | tr '[:upper:]' '[:lower:]')

        if [[ -n "${EXT_MAP[$ext]+_}" ]]; then
            dest_dir="$TARGET_DIR/${EXT_MAP[$ext]}"
            mkdir -p "$dest_dir"

            dest_file="$dest_dir/$filename"
            # Handle name collision
            if [ -f "$dest_file" ]; then
                dest_file="$dest_dir/$(date +%s)_$filename"
            fi

            mv "$file" "$dest_file"
            log "INFO" "Moved: $filename → ${EXT_MAP[$ext]}/"
            ((moved++))
        else
            log "WARN" "Skipped (unknown extension): $filename"
            ((skipped++))
        fi
    done < <(find "$TARGET_DIR" -maxdepth 1 -print0)

    log "INFO" "Organize complete — Moved: $moved | Skipped: $skipped"
}

# ── Remove empty subdirectories ──────────────────────────────
cleanup_empty_dirs() {
    local removed=0
    while IFS= read -r -d '' dir; do
        if [ -d "$dir" ] && [ -z "$(ls -A "$dir")" ]; then
            rmdir "$dir"
            log "INFO" "Removed empty dir: $dir"
            ((removed++))
        fi
    done < <(find "$TARGET_DIR" -mindepth 1 -maxdepth 3 -type d -print0)
    log "INFO" "Cleanup complete — Empty dirs removed: $removed"
}

# ── Disk usage summary ───────────────────────────────────────
disk_summary() {
    log "INFO" "Disk usage summary for $TARGET_DIR:"
    du -sh "$TARGET_DIR"/*/  2>/dev/null | while read -r line; do
        log "INFO" "  $line"
    done
}

# ── Main ─────────────────────────────────────────────────────
main() {
    init
    organize_files
    cleanup_empty_dirs
    disk_summary
    log "INFO" "All done. Log saved to: $LOG_FILE"
}

main
