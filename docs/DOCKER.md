# Docker Setup for YOLO Training Template

## Overview

This project includes comprehensive Docker support for development, production, and CI/CD pipelines with both bind mounts and isolated environments.

## Architecture

### Multi-Stage Dockerfile
- **base**: Common dependencies
- **development**: Live code editing with bind mounts
- **production**: Isolated, secure environment
- **training**: Training-only container
- **inference**: Inference-only container

### Environments

#### 1. Development (Bind Mounts)
- Live code reloading
- Direct access to local files
- Port: 8501
- GPU support enabled

#### 2. Production (Isolated)
- Immutable container
- Named volumes for data persistence
- Non-root user for security
- Health checks enabled
- Port: 8502

#### 3. CI/CD Pipeline
- Automated testing
- Training jobs
- Inference validation
- Artifact management

## Quick Start

### Prerequisites
```bash
# Install Docker and Docker Compose
# For GPU support, install NVIDIA Container Toolkit
```

### Setup

```bash
# 1. Clone repository
git clone <repository-url>
cd yolo-training-template

# 2. Setup environment
make setup

# 3. Configure credentials
# Edit .env file with your Kaggle credentials
nano .env

# 4. Quick start development
make quickstart
```

## Usage

### Development Environment

```bash
# Build development image
make build-dev

# Start development server
make up-dev

# Access at http://localhost:8501

# View logs
make logs-dev

# Open shell in container
make shell
```

### Production Environment

```bash
# Build production image
make build-prod

# Start production server
make up-prod

# Access at http://localhost:8502
```

### Training with Bind Mounts

```bash
# Run training job
make train ARGS="--dataset jocelyndumlao/multi-weather-pothole-detection-mwpd \
                 --nc 1 \
                 --names Potholes \
                 --epochs 60 \
                 --imgsz 512 \
                 --batch 32"

# Results saved to ./runs/
```

### Inference with Bind Mounts

```bash
# Run inference
make inference ARGS="--model ./models/best.pt \
                     --input ./data/test.jpg \
                     --conf 0.5 \
                     --output ./runs/result.jpg"
```

## CI/CD Pipeline

### Local CI Testing

```bash
# Run full CI pipeline
make ci-pipeline

# Or run individual steps
make ci-build
make ci-test
make ci-train
make ci-inference
```

### GitHub Actions

The pipeline automatically:
1. Runs syntax checks
2. Builds all Docker images
3. Runs training job (on main branch)
4. Deploys to container registry

### Required Secrets

Add to GitHub repository secrets:
- `KAGGLE_USERNAME`
- `KAGGLE_KEY`

## Directory Structure

```
.
├── data/           # Training data (bind mount)
├── runs/           # Training outputs (bind mount)
├── models/         # Saved models (bind mount)
├── ci-reports/     # CI test results
└── .kaggle/        # Kaggle credentials
```

## Docker Compose Services

### Development Stack
```bash
docker-compose up yolo-dev
```

### Production Stack
```bash
docker-compose up yolo-prod
```

### Training Job
```bash
docker-compose run --rm yolo-train [ARGS]
```

### Inference Job
```bash
docker-compose run --rm yolo-inference [ARGS]
```

## Volume Management

### Bind Mounts (Development)
- Direct access to host filesystem
- Changes reflect immediately
- Useful for development

### Named Volumes (Production)
- Isolated from host
- Managed by Docker
- Better performance

```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect yolo-training-template_yolo-data

# Backup volume
docker run --rm -v yolo-training-template_yolo-data:/data \
  -v $(pwd):/backup alpine tar czf /backup/data-backup.tar.gz /data
```

## GPU Support

### NVIDIA GPU Setup
```bash
# Install NVIDIA Container Toolkit
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | \
  sudo tee /etc/apt/sources.list.d/nvidia-docker.list

sudo apt-get update && sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker
```

### Verify GPU Access
```bash
docker run --rm --gpus all yolo-training:dev nvidia-smi
```

## Troubleshooting

### Port Already in Use
```bash
# Change port in docker-compose.yml
ports:
  - "8503:8501"  # Use different host port
```

### Permission Issues
```bash
# Fix ownership
sudo chown -R $USER:$USER data/ runs/ models/
```

### GPU Not Detected
```bash
# Check NVIDIA runtime
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi
```

### Container Won't Start
```bash
# Check logs
docker-compose logs yolo-dev

# Rebuild without cache
docker-compose build --no-cache
```

## Best Practices

### Development
- Use bind mounts for code
- Keep data in mounted volumes
- Use `.dockerignore` to exclude unnecessary files

### Production
- Use named volumes
- Enable health checks
- Run as non-root user
- Set resource limits

### CI/CD
- Cache Docker layers
- Use multi-stage builds
- Tag images with commit SHA
- Clean up old images

## Advanced Usage

### Custom Dockerfile Target
```bash
docker build --target training -t my-training:latest .
```

### Override Docker Compose
```bash
# Create docker-compose.override.yml
version: '3.8'
services:
  yolo-dev:
    environment:
      - DEBUG=true
```

### Multi-Container Training
```bash
# Scale training workers
docker-compose up --scale yolo-train=3
```

## Cleanup

```bash
# Stop and remove containers
make down

# Remove volumes
make clean

# Remove all images
make clean-all
```

## Security Considerations

1. **Never commit credentials** - Use `.env` file
2. **Use non-root user** in production
3. **Scan images** for vulnerabilities
4. **Limit resources** with deploy constraints
5. **Use read-only mounts** where possible

## Performance Optimization

1. **Layer caching** - Order Dockerfile commands by change frequency
2. **Multi-stage builds** - Reduce final image size
3. **BuildKit** - Enable for faster builds
4. **Volume drivers** - Use appropriate driver for workload

## Support

For issues or questions:
- Check logs: `make logs`
- Review documentation
- Open GitHub issue
