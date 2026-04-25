#!/bin/bash

#make backups

log() {
    local level="$1"
    local message="$2"
    local timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
    local full_log_message="[$timestamp] [$level] $message"
    if [[ "$level" == "ERROR" ]]; then
        echo "$full_log_message" | tee -a "$LOG_FILE" >&2
    elif [[ "$level" == "INFO" ]]; then
        echo "$full_log_message" | tee -a "$LOG_FILE"
    fi
}

# Add -x to set for debugging
set -euo pipefail

readonly USAGE_MESSAGE="Usage: $0 <backup_directory_source> <backup_directory_destination>"
readonly BACKUP_TIMESTAMP=$(date +%Y-%m-%d_%H-%M)
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_DIR="$SCRIPT_DIR/logs"
readonly LOG_FILE="$LOG_DIR/backup.log"



if [[ "$#" -ne 2 ]]; then
    echo "$USAGE_MESSAGE" >&2
    exit 1
fi

readonly SOURCE_DIR="$1"
readonly DEST_DIR="$2"

mkdir -p "$LOG_DIR"

if [[ ! -d "$SOURCE_DIR" ]]; then
    log "ERROR" "Source folder does not exist: $SOURCE_DIR" 
    exit 1
fi

mkdir -p "$DEST_DIR"

log "INFO" "Backing up $SOURCE_DIR into $DEST_DIR"
readonly BACKUP_FILE="$DEST_DIR/backup_$BACKUP_TIMESTAMP.tar.xz"
tar -cJf "$BACKUP_FILE" "$SOURCE_DIR"

if [[ ! -s "$BACKUP_FILE" ]]; then
    log "ERROR" "The backup file $BACKUP_FILE has not been created"
    exit 1
fi

# Deleting based on last age is better than number of backups overall, since there can be multiple backups in a day and you might need one from the past
# Although, not deleting based on number of backups could cause a big problem storage-related

# Deleting backups older than 7 days
 
deleted_count=$(find "$DEST_DIR" -name "backup_*.tar.xz" -type f -mtime +7 -print -delete 2>/dev/null | wc -l)

log "INFO" "Rotation: deleted $deleted_count old backups"

# Create Crontab to run automatically at 12:00 crontab -l

log "INFO" "Backup complete!"