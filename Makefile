# Makefile for YOLO Training Template Docker operations

.PHONY: help build build-dev build-prod build-all up up-dev up-prod down clean train inference test ci-build ci-test ci-train ci-inference logs shell

# Default target
help:
	@echo "YOLO Training Template - Docker Commands"
	@echo "========================================"
	@echo "Quick Start:"
	@echo "  make start          - Start application (http://localhost:8501)"
	@echo "  make stop           - Stop application"
	@echo "  make logs           - View logs"
	@echo ""
	@echo "Training & Inference:"
	@echo "  make train ARGS='--dataset ... --nc ... --names ...' - Run training"
	@echo "  make inference ARGS='--model ... --input ...'        - Run inference"
	@echo ""
	@echo "Development:"
	@echo "  make shell          - Open shell in container"
	@echo "  make build          - Build Docker image"
	@echo ""
	@echo "Utilities:"
	@echo "  make clean          - Remove containers and volumes"
	@echo "  make backup         - Backup volumes"
	@echo "  make restore        - Restore volumes"

# Quick start commands
start:
	@echo "Starting YOLO Training application..."
	docker-compose up -d yolo-dev
	@echo "✓ Application started at http://localhost:8501"

stop:
	docker-compose down
	@echo "✓ Application stopped"

restart: stop start

# Build targets
build:
	docker-compose build yolo-dev
	@echo "✓ Development image built"

build-all:
	docker-compose build
	@echo "✓ All images built"

# Training with bind mounts
train:
	docker-compose run --rm yolo-train $(ARGS)

# Inference with bind mounts
inference:
	docker-compose run --rm yolo-inference $(ARGS)

# Utility targets
logs:
	docker-compose logs -f yolo-dev

shell:
	docker-compose exec yolo-dev /bin/bash

clean:
	docker-compose down -v
	@echo "✓ Cleaned containers and volumes"

clean-all: clean
	docker rmi yolo-training:dev 2>/dev/null || true
	@echo "✓ Cleaned all images"

# Setup
setup:
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "✓ Created .env file. Please add your Kaggle credentials."; \
	else \
		echo "✓ .env file already exists"; \
	fi
	@mkdir -p data runs models
	@echo "✓ Created directories"
	@echo ""
	@echo "Next steps:"
	@echo "1. Edit .env with your Kaggle credentials"
	@echo "2. Run: make start"
	@echo "3. Open: http://localhost:8501"


# Backup and restore
backup:
	@bash scripts/docker_backup.sh

restore:
	@if [ -z "$(TIMESTAMP)" ]; then \
		echo "Error: TIMESTAMP not provided"; \
		echo "Usage: make restore TIMESTAMP=20240109_143022"; \
		exit 1; \
	fi
	@bash scripts/docker_restore.sh $(TIMESTAMP)
