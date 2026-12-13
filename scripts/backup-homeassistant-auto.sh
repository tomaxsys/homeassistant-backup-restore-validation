#!/usr/bin/env bash

#
# Home Assistant Automated Backup
#
# Features:
# - Stops Docker container
# - Creates compressed backup
# - Restarts Home Assistant
# - Verifies container startup
# - Retention policy:
#     * Last 10 backups
#     * Latest monthly backup
#     * Latest yearly backup
# - Optional webhook notifications
#

set -u

# --------------------------------------------------------------------
# CONFIGURATION
# --------------------------------------------------------------------

BACKUP_DIR="/mnt/sda2/_Backups-homeassistant"
HOMEASSISTANT_DIR="/mnt/sda1/homeassistant"
CONTAINER_NAME="homeassistant2"

LOG_DIR="$BACKUP_DIR/logs"
LOG="$LOG_DIR/backup-homeassistant.log"

DATESTAMP=$(date +"%Y-%m-%d_%H-%M")

# --------------------------------------------------------------------
# FUNCTIONS
# --------------------------------------------------------------------

log() {
    echo "[$(date '+%F %T')] $1" >> "$LOG"
}

# --------------------------------------------------------------------
# PREPARATION
# --------------------------------------------------------------------

mkdir -p "$LOG_DIR"

# Mantener solo las últimas 500 líneas de log
if [ -f "$LOG" ]; then
    tail -500 "$LOG" > "$LOG.tmp"
    mv "$LOG.tmp" "$LOG"
fi

log "=== START BACKUP ==="

# --------------------------------------------------------------------
# VERIFY CONTAINER
# --------------------------------------------------------------------

if ! docker inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    log "ERROR: Container '$CONTAINER_NAME' not found"
    exit 1
fi

# --------------------------------------------------------------------
# OPTIONAL START WEBHOOK
# --------------------------------------------------------------------

# curl -s -X POST "WEBHOOK_URL" >/dev/null 2>&1

# --------------------------------------------------------------------
# STOP HOME ASSISTANT
# --------------------------------------------------------------------

log "Stopping Home Assistant"

docker stop "$CONTAINER_NAME" >> "$LOG" 2>&1

# --------------------------------------------------------------------
# CREATE BACKUP
# --------------------------------------------------------------------

BACKUP_FILE="$BACKUP_DIR/homeassistant-$DATESTAMP.tar.gz"

log "Creating backup: $BACKUP_FILE"

tar \
  --exclude='.cache' \
  --exclude='home' \
  --exclude='mnt' \
  --exclude='deps' \
  --exclude='backups' \
  --exclude='esphome/.esphome' \
  --exclude='config/www/*.mp3' \
  --exclude='config/www/*.mp4' \
  --exclude='home-assistant.log' \
  --exclude='home-assistant.log.1' \
  --exclude='homeassistant2' \
  --exclude='BackupPreupdateHA2.tar.gz' \
  --exclude='.ha_run.lock' \
  -czf "$BACKUP_FILE" \
  -C /mnt/sda1 \
  homeassistant >> "$LOG" 2>&1

TAR_RESULT=$?

# --------------------------------------------------------------------
# START HOME ASSISTANT
# --------------------------------------------------------------------

log "Starting Home Assistant"

docker start "$CONTAINER_NAME" >> "$LOG" 2>&1

if [ "$TAR_RESULT" -ne 0 ]; then
    log "ERROR: Backup creation failed"
    exit 1
fi

# --------------------------------------------------------------------
# VERIFY STARTUP
# --------------------------------------------------------------------

sleep 15

if docker ps --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
    log "Home Assistant started successfully"
else
    log "ERROR: Home Assistant failed to start"
fi

log "Backup completed: $BACKUP_FILE"

# --------------------------------------------------------------------
# RETENTION POLICY
# --------------------------------------------------------------------

log "Applying retention policy"

LAST_BACKUPS=$(
    ls -1t "$BACKUP_DIR"/homeassistant-*.tar.gz 2>/dev/null |
    head -n 10
)

MONTHLY_BACKUPS=$(
    ls -1t "$BACKUP_DIR"/homeassistant-*.tar.gz 2>/dev/null |
    awk -F'homeassistant-|_|-' '{print $2"-"$3}' |
    uniq |
    while read -r ym; do
        ls -1t "$BACKUP_DIR"/homeassistant-"$ym"*.tar.gz 2>/dev/null |
        head -n 1
    done
)

YEARLY_BACKUPS=$(
    ls -1t "$BACKUP_DIR"/homeassistant-*.tar.gz 2>/dev/null |
    awk -F'homeassistant-|_' '{print $2}' |
    cut -d'-' -f1 |
    uniq |
    while read -r year; do
        ls -1t "$BACKUP_DIR"/homeassistant-"$year"*.tar.gz 2>/dev/null |
        head -n 1
    done
)

KEEP_LIST=$(
    printf "%s\n%s\n%s\n" \
        "$LAST_BACKUPS" \
        "$MONTHLY_BACKUPS" \
        "$YEARLY_BACKUPS" |
    sort -u
)

for file in "$BACKUP_DIR"/homeassistant-*.tar.gz; do
    echo "$KEEP_LIST" | grep -qx "$file" || rm -f "$file"
done

log "Retention applied: last 10 + monthly + yearly"

# --------------------------------------------------------------------
# OPTIONAL END WEBHOOK
# --------------------------------------------------------------------

# curl -s -X POST "WEBHOOK_URL" >/dev/null 2>&1

# --------------------------------------------------------------------
# FINISH
# --------------------------------------------------------------------

log "=== END BACKUP ==="
log ""
