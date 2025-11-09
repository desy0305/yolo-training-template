#!/bin/bash
# Backup script for Docker bind mounts

set -e

BACKUP_DIR="${BACKUP_DIR:-./backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo "Starting backup at $TIMESTAMP"

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Backup data directory
if [ -d "./data" ]; then
    echo "Backing up data directory..."
    tar czf "$BACKUP_DIR/data-$TIMESTAMP.tar.gz" ./data
fi

# Backup runs directory
if [ -d "./runs" ]; then
    echo "Backing up runs directory..."
    tar czf "$BACKUP_DIR/runs-$TIMESTAMP.tar.gz" ./runs
fi

# Backup models directory
if [ -d "./models" ]; then
    echo "Backing up models directory..."
    tar czf "$BACKUP_DIR/models-$TIMESTAMP.tar.gz" ./models
fi

echo "Backup completed successfully"
echo "Backup files:"
ls -lh "$BACKUP_DIR"/*-$TIMESTAMP.tar.gz 2>/dev/null || echo "No backups created"
