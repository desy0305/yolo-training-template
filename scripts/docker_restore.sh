#!/bin/bash
# Restore script for Docker bind mounts

set -e

if [ $# -ne 1 ]; then
    echo "Usage: $0 <backup-timestamp>"
    echo "Example: $0 20240109_143022"
    exit 1
fi

TIMESTAMP=$1
BACKUP_DIR="${BACKUP_DIR:-./backups}"

echo "Restoring from backup: $TIMESTAMP"

# Stop containers
echo "Stopping containers..."
docker-compose down

# Restore data directory
if [ -f "$BACKUP_DIR/data-$TIMESTAMP.tar.gz" ]; then
    echo "Restoring data directory..."
    rm -rf ./data
    tar xzf "$BACKUP_DIR/data-$TIMESTAMP.tar.gz"
fi

# Restore runs directory
if [ -f "$BACKUP_DIR/runs-$TIMESTAMP.tar.gz" ]; then
    echo "Restoring runs directory..."
    rm -rf ./runs
    tar xzf "$BACKUP_DIR/runs-$TIMESTAMP.tar.gz"
fi

# Restore models directory
if [ -f "$BACKUP_DIR/models-$TIMESTAMP.tar.gz" ]; then
    echo "Restoring models directory..."
    rm -rf ./models
    tar xzf "$BACKUP_DIR/models-$TIMESTAMP.tar.gz"
fi

echo "Restore completed successfully"
echo "You can now start the containers with: docker-compose up -d"
