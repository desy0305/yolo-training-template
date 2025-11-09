# Docker Quick Reference

## Quick Start

```bash
# 1. Setup
cp .env.example .env
# Edit .env with Kaggle credentials

# 2. Start
docker-compose up -d yolo-dev

# 3. Access
# Open http://localhost:8501
```

## Common Commands

### Application
```bash
make start              # Start application
make stop               # Stop application
make logs               # View logs
make shell              # Open shell in container
```

### Training
```bash
# Train with Kaggle dataset
docker-compose run --rm yolo-train \
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd \
  --nc 1 \
  --names Potholes \
  --epochs 50

# Or use make
make train ARGS="--dataset <handle> --nc 1 --names Potholes --epochs 50"
```

### Inference
```bash
# Run inference on image
docker-compose run --rm yolo-inference \
  --model ./runs/train/yolo_train/weights/best.pt \
  --input ./data/test.jpg \
  --output ./runs/result.jpg \
  --no-display

# Or use make
make inference ARGS="--model ./runs/.../best.pt --input ./data/test.jpg"
```

### Cleanup
```bash
make stop               # Stop containers
make clean              # Remove containers and volumes
```

## Directory Structure

```
./data/          # Your datasets
./runs/          # Training outputs
./models/        # Saved models
```

## Troubleshooting

### Port already in use
Edit `docker-compose.yml`:
```yaml
ports:
  - "8503:8501"  # Change 8501 to 8503
```

### Can't access Kaggle
Check `.env` file has correct credentials:
```bash
KAGGLE_USERNAME=your_username
KAGGLE_KEY=your_api_key
```

### Need GPU
Ensure NVIDIA Container Toolkit is installed:
```bash
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi
```

## Full Documentation

See [QUICKSTART.md](QUICKSTART.md) for detailed guide.
