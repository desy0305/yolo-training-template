# Installation Guide

## Prerequisites

### Required
- Docker (20.10+)
- Docker Compose (2.0+)

### Optional
- NVIDIA GPU + NVIDIA Container Toolkit (for GPU acceleration)
- Make (for convenience commands)

## Installation Steps

### 1. Install Docker

#### Linux
```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
newgrp docker

# Verify
docker --version
docker-compose --version
```

#### macOS
```bash
# Install Docker Desktop
brew install --cask docker

# Or download from https://www.docker.com/products/docker-desktop
```

#### Windows
```powershell
# Install Docker Desktop
# Download from https://www.docker.com/products/docker-desktop

# Or use WSL2 with Docker
wsl --install
# Then install Docker in WSL2
```

### 2. Install NVIDIA Container Toolkit (Optional, for GPU)

```bash
# Ubuntu/Debian
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | \
  sudo tee /etc/apt/sources.list.d/nvidia-docker.list

sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker

# Verify
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi
```

### 3. Clone Repository

```bash
git clone <repository-url>
cd yolo-training-template
```

### 4. Setup Environment

```bash
# Using Make (recommended)
make setup

# Or manually
cp .env.example .env
mkdir -p data runs models ci-reports
```

### 5. Configure Credentials

Edit `.env` file:
```bash
KAGGLE_USERNAME=your_kaggle_username
KAGGLE_KEY=your_kaggle_api_key
```

Get Kaggle API credentials:
1. Go to https://www.kaggle.com/account
2. Scroll to "API" section
3. Click "Create New API Token"
4. Copy credentials to `.env`

### 6. Verify Installation

```bash
# Test Docker setup
bash scripts/test_docker_setup.sh

# Or manually
docker-compose config
docker build --target base -t test:base .
```

## Quick Start

### Development Mode

```bash
# Start development environment
make quickstart

# Or manually
docker-compose up -d yolo-dev

# Access at http://localhost:8501
```

### Production Mode

```bash
# Build and start production
make build-prod
make up-prod

# Access at http://localhost:8502
```

### Training

```bash
# Run training
make train ARGS="--dataset jocelyndumlao/multi-weather-pothole-detection-mwpd \
                 --nc 1 \
                 --names Potholes \
                 --epochs 60"
```

### Inference

```bash
# Run inference
make inference ARGS="--model ./models/best.pt \
                     --input ./data/test.jpg"
```

## Troubleshooting

### Docker not found
```bash
# Verify Docker installation
docker --version

# If not installed, follow Docker installation steps above
```

### Permission denied
```bash
# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker
```

### Port already in use
```bash
# Change port in docker-compose.yml
# Edit ports section: "8503:8501"
```

### GPU not detected
```bash
# Verify NVIDIA driver
nvidia-smi

# Verify NVIDIA Container Toolkit
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi
```

### Build fails
```bash
# Clean Docker cache
docker system prune -af

# Rebuild without cache
docker-compose build --no-cache
```

## Verification

After installation, verify everything works:

```bash
# 1. Check Docker
docker --version
docker-compose --version

# 2. Test setup
bash scripts/test_docker_setup.sh

# 3. Build images
make build-dev

# 4. Start development
make up-dev

# 5. Check logs
make logs-dev

# 6. Access application
# Open http://localhost:8501 in browser
```

## Next Steps

1. ✅ Installation complete
2. Configure `.env` with Kaggle credentials
3. Run `make quickstart`
4. Access Streamlit app at http://localhost:8501
5. Start training models!

## Additional Resources

- [Docker Documentation](docs/DOCKER.md)
- [CI/CD Setup](docs/CI-CD-SETUP.md)
- [Quick Reference](README.Docker.md)
- [Makefile Commands](Makefile)

## Support

If you encounter issues:
1. Check logs: `make logs`
2. Run validation: `bash scripts/test_docker_setup.sh`
3. Review documentation
4. Open GitHub issue with logs
