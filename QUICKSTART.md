# Quick Start - Local Docker Training

## Prerequisites
- Docker installed
- Docker Compose installed
- Kaggle API credentials

## 1. Setup (2 minutes)

```bash
# Clone and enter directory
cd yolo-training-template

# Copy environment template
cp .env.example .env

# Edit .env and add your Kaggle credentials
# KAGGLE_USERNAME=your_username
# KAGGLE_KEY=your_api_key
```

## 2. Start Application (1 minute)

```bash
# Start the Streamlit app in Docker
docker-compose up -d yolo-dev

# Check it's running
docker-compose logs -f yolo-dev
```

Access at: **http://localhost:8501**

## 3. Train on Your Images

### Option A: Using Streamlit UI (Easiest)

1. Open http://localhost:8501
2. Go to "Training" page
3. Enter dataset details:
   - Dataset: `jocelyndumlao/multi-weather-pothole-detection-mwpd`
   - Number of Classes: `1`
   - Class Names: `Potholes`
   - Epochs: `10` (for testing)
4. Click "Start Training"

### Option B: Using Command Line

```bash
# Train with a Kaggle dataset
docker-compose run --rm yolo-train \
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd \
  --nc 1 \
  --names Potholes \
  --epochs 10 \
  --imgsz 512 \
  --batch 16

# Results will be in ./runs/train/yolo_train/
```

### Option C: Train on Your Own Images

1. Prepare your dataset in YOLO format:
```
./data/my_dataset/
├── train/
│   ├── images/
│   │   ├── img1.jpg
│   │   └── img2.jpg
│   └── labels/
│       ├── img1.txt
│       └── img2.txt
└── valid/
    ├── images/
    └── labels/
```

2. Create a data.yaml file:
```yaml
path: /app/data/my_dataset
train: train/images
val: valid/images
nc: 2  # number of classes
names: ['class1', 'class2']
```

3. Train using the Streamlit UI or command line:
```bash
docker-compose exec yolo-dev python scripts/main.py \
  --dataset /app/data/my_dataset \
  --nc 2 \
  --names "class1,class2" \
  --epochs 50
```

## 4. Run Inference

### On an Image
```bash
docker-compose run --rm yolo-inference \
  --model ./runs/train/yolo_train/weights/best.pt \
  --input ./data/test_image.jpg \
  --output ./runs/result.jpg \
  --no-display
```

### On a Video
```bash
docker-compose run --rm yolo-inference \
  --model ./runs/train/yolo_train/weights/best.pt \
  --input ./data/test_video.mp4 \
  --output ./runs/result.mp4 \
  --no-display
```

## Common Commands

```bash
# Start app
docker-compose up -d yolo-dev

# Stop app
docker-compose down

# View logs
docker-compose logs -f yolo-dev

# Open shell in container
docker-compose exec yolo-dev bash

# Train model
docker-compose run --rm yolo-train --dataset <dataset> --nc <num> --names <names>

# Run inference
docker-compose run --rm yolo-inference --model <path> --input <path>

# Clean up
docker-compose down -v
```

## Directory Structure

```
./data/          # Your datasets go here
./runs/          # Training outputs (models, logs, plots)
./models/        # Saved models
```

## Troubleshooting

### Port 8501 already in use
```bash
# Edit docker-compose.yml and change port
ports:
  - "8503:8501"  # Use 8503 instead
```

### Can't access Kaggle datasets
```bash
# Check your credentials in .env
cat .env

# Test credentials
docker-compose run --rm yolo-dev bash
# Inside container:
kagglehub dataset_download jocelyndumlao/multi-weather-pothole-detection-mwpd
```

### Training is slow
```bash
# Check if GPU is available
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi

# If no GPU, reduce batch size
--batch 8  # instead of 32
```

## Next Steps

- Try different datasets from [example_datasets.md](example_datasets.md)
- Adjust training parameters (epochs, batch size, image size)
- Use preprocessing: add `--preprocess` flag
- Export models: add `--export-ncnn` flag

## Need Help?

- Check logs: `docker-compose logs -f yolo-dev`
- Open shell: `docker-compose exec yolo-dev bash`
- Review [docs/DOCKER.md](docs/DOCKER.md) for details
