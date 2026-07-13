#!/bin/bash

#Defining Variables
LOG_DIR="/home/$USER/logs"
LOG_FILE="$LOG_DIR/app.log"
BACKUP_DIR="/home/$USER/backups"
BACKUP_FILE="$BACKUP_DIR/app.log.$TIMESTAMP"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S')

# Setting Thresholds
MAX_FILE_SIZE_MB=100
MAX_DISK_USAGE_PCT=80

# Create backup dir
mkdir -p "$BACKUP_DIR"

# Checks
if [! -s "$LOG_FILE"]; then
	echo "[INFO] $(date"):Log file does not exist or is already empty. Skipping."
	exit 0
fi

FILE_SIZE_KB=$(du -k "$LOG_FILE" | cut -f1)
FILE_SIZE_MB=$((FILE_SIZE_KB/1024))

DISK_USAGE_PCT=$(df "$LOG_DIR" | tail -1 | awk '{print $5}' | sed 's/%//')

echo "[INFO] Current log size:${FILE_SIZE_MB}MB (Threshold: ${MAX_FILE_SIZE_MB}MB"
echo "[INFO] Current disk usage: ${DISK_USAGE_PCT}% (Threshold: ${MAX_DISK_USAGE_PCT}%)"

# Decisions
if [ "$FILE_SIZE_MB" -ge "$MAX_FILE_SIZE_MB" ]; then
    echo "[TRIGGER] Log file size exceeds the threshold."
    SHOULD_ROTATE=true
elif [ "$DISK_USAGE_PCT" -ge "$MAX_DISK_USAGE_PCT" ]; then
    echo "[TRIGGER] Server disk usage is too high."
    SHOULD_ROTATE=true
fi

if [ "$SHOULD_ROTATE" = true ]; then
    echo "[ACTION] Starting log rotation..."

    cp "$LOG_FILE" "BACKUP_FILE"

    > "$LOG_FILE"
    echo "[ACTION] Active log file emptied."

# Compress Backup file
gzip "$BACKUP_FILE"
    echo "[ACTION] Backup archived and compressed to: ${BACKUP_FILE}.gz"
   
    echo "[SUCCESS] Log rotation complete."
else
    echo "[INFO] Conditions not met. No rotation needed."
fi

