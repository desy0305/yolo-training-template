#!/bin/bash
# Docker entrypoint script for YOLO Training Template

set -e

# Function to log messages
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1"
}

# Check if Kaggle credentials are set
check_kaggle_credentials() {
    if [ -z "$KAGGLE_USERNAME" ] || [ -z "$KAGGLE_KEY" ]; then
        log "WARNING: Kaggle credentials not set. Training with Kaggle datasets will fail."
        log "Set KAGGLE_USERNAME and KAGGLE_KEY environment variables."
    else
        log "Kaggle credentials found."
        # Create kaggle.json if it doesn't exist
        mkdir -p /app/.kaggle
        echo "{\"username\":\"$KAGGLE_USERNAME\",\"key\":\"$KAGGLE_KEY\"}" > /app/.kaggle/kaggle.json
        chmod 600 /app/.kaggle/kaggle.json
    fi
}

# Create necessary directories
create_directories() {
    log "Creating necessary directories..."
    mkdir -p /app/data /app/runs /app/models
}

# Initialize application
initialize() {
    log "Initializing YOLO Training Template..."
    check_kaggle_credentials
    create_directories
    log "Initialization complete."
}

# Main execution
main() {
    initialize
    
    # Execute the command passed to the container
    if [ $# -eq 0 ]; then
        log "No command specified. Starting Streamlit app..."
        exec streamlit run streamlit_app.py --server.address 0.0.0.0
    else
        log "Executing command: $@"
        exec "$@"
    fi
}

main "$@"
