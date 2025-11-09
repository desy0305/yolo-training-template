#!/bin/bash
# Test Docker setup

set -e

echo "=========================================="
echo "Testing Docker Setup for YOLO Training"
echo "=========================================="
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Test function
test_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1 exists"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} $1 missing"
        ((TESTS_FAILED++))
    fi
}

test_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1 directory exists"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} $1 directory missing"
        ((TESTS_FAILED++))
    fi
}

# Test Docker files
echo "Testing Docker files..."
test_file "Dockerfile"
test_file "docker-compose.yml"
test_file "docker-compose.ci.yml"
test_file ".dockerignore"
test_file ".env.example"
test_file "docker-compose.override.example.yml"
echo ""

# Test CI/CD files
echo "Testing CI/CD configurations..."
test_file ".github/workflows/docker-ci.yml"
test_file ".gitlab-ci.yml"
test_file "Jenkinsfile"
test_file ".circleci/config.yml"
test_file ".azure-pipelines.yml"
echo ""

# Test scripts
echo "Testing utility scripts..."
test_file "scripts/docker_entrypoint.sh"
test_file "scripts/docker_backup.sh"
test_file "scripts/docker_restore.sh"
test_file "scripts/docker_healthcheck.sh"
test_file "scripts/ci_validate.sh"
test_file "Makefile"
echo ""

# Test documentation
echo "Testing documentation..."
test_file "README.Docker.md"
test_file "docs/DOCKER.md"
test_file "docs/CI-CD-SETUP.md"
test_file "DOCKER-SETUP-SUMMARY.md"
echo ""

# Test Docker Compose syntax
echo "Testing Docker Compose syntax..."
if docker-compose config > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} docker-compose.yml syntax valid"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗${NC} docker-compose.yml syntax invalid"
    ((TESTS_FAILED++))
fi

if docker-compose -f docker-compose.ci.yml config > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} docker-compose.ci.yml syntax valid"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗${NC} docker-compose.ci.yml syntax invalid"
    ((TESTS_FAILED++))
fi
echo ""

# Test Dockerfile syntax
echo "Testing Dockerfile syntax..."
if docker build --target base -t test:base . > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Dockerfile base stage builds"
    ((TESTS_PASSED++))
    docker rmi test:base > /dev/null 2>&1 || true
else
    echo -e "${RED}✗${NC} Dockerfile base stage fails"
    ((TESTS_FAILED++))
fi
echo ""

# Test Makefile
echo "Testing Makefile..."
if make help > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Makefile syntax valid"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗${NC} Makefile syntax invalid"
    ((TESTS_FAILED++))
fi
echo ""

# Summary
echo "=========================================="
echo "Test Summary"
echo "=========================================="
echo -e "Tests Passed: ${GREEN}${TESTS_PASSED}${NC}"
echo -e "Tests Failed: ${RED}${TESTS_FAILED}${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}All tests passed!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Copy .env.example to .env and configure"
    echo "2. Run 'make quickstart' to start development"
    echo "3. Access at http://localhost:8501"
    exit 0
else
    echo -e "${RED}Some tests failed. Please check the output above.${NC}"
    exit 1
fi
