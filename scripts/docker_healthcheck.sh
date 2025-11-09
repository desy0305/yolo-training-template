#!/bin/bash
# Health check script for Docker containers

set -e

# Check if Streamlit is running
if curl -f http://localhost:8501/_stcore/health > /dev/null 2>&1; then
    echo "Streamlit is healthy"
    exit 0
else
    echo "Streamlit is not responding"
    exit 1
fi
