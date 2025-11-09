#!/bin/bash
# CI validation script

set -e

echo "=== CI Validation Script ==="
echo "Validating YOLO Training Template..."

# Check Python syntax
echo "Checking Python syntax..."
python -m py_compile scripts/*.py
python -m py_compile streamlit_app.py
echo "✓ Python syntax check passed"

# Check for required files
echo "Checking required files..."
required_files=(
    "requirements.txt"
    "Dockerfile"
    "docker-compose.yml"
    "preprocessing_config.yaml"
    "scripts/main.py"
    "scripts/inference.py"
    "scripts/preprocessing.py"
    "streamlit_app.py"
)

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo "✗ Missing required file: $file"
        exit 1
    fi
done
echo "✓ All required files present"

# Validate Docker files
echo "Checking Docker configuration..."
docker-compose config > /dev/null 2>&1
echo "✓ Docker Compose configuration valid"

# Check for secrets in code
echo "Checking for exposed secrets..."
if grep -r "KAGGLE_KEY\s*=\s*['\"]" scripts/ streamlit_app.py 2>/dev/null; then
    echo "✗ Found hardcoded Kaggle credentials!"
    exit 1
fi
echo "✓ No exposed secrets found"

echo ""
echo "=== Validation Complete ==="
echo "All checks passed successfully!"
