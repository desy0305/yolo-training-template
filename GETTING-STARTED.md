# Getting Started - 5 Minutes to Training

## Step 1: Setup (1 minute)

```bash
# Copy environment template
cp .env.example .env

# Edit .env and add your Kaggle credentials
# Get them from: https://www.kaggle.com/account
nano .env
```

Your `.env` should look like:
```bash
KAGGLE_USERNAME=your_username
KAGGLE_KEY=your_api_key_here
```

## Step 2: Start Application (1 minute)

```bash
# Start the Streamlit app
docker-compose up -d yolo-dev

# Check logs (optional)
docker-compose logs -f yolo-dev
```

Open your browser: **http://localhost:8501**

## Step 3: Train Your First Model (3 minutes)

### Using the Web UI (Easiest):

1. Open http://localhost:8501
2. Click "Training" in the sidebar
3. Fill in:
   - **Dataset**: `jocelyndumlao/multi-weather-pothole-detection-mwpd`
   - **Number of Classes**: `1`
   - **Class Names**: `Potholes`
   - **Epochs**: `10` (quick test)
4. Click "Start Training"

Watch the training progress in real-time!

### Using Command Line:

```bash
docker-compose run --rm yolo-train \
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd \
  --nc 1 \
  --names Potholes \
  --epochs 10
```

Your trained model will be saved in: `./runs/train/yolo_train/weights/best.pt`

## Step 4: Test Your Model

### On an Image:

```bash
# Put a test image in ./data/
# Then run inference:
docker-compose run --rm yolo-inference \
  --model ./runs/train/yolo_train/weights/best.pt \
  --input ./data/your_image.jpg \
  --output ./runs/result.jpg \
  --no-display
```

Check the result in `./runs/result.jpg`

### Using the Web UI:

1. Go to "Inference" page
2. Upload your trained model
3. Upload an image
4. Click "Run Inference"
5. See the results!

## That's It!

You now have:
- ✅ A running YOLO training environment
- ✅ A trained model
- ✅ Inference results

## Next Steps

### Train on Your Own Images

1. Organize your images in YOLO format:
```
./data/my_dataset/
├── train/
│   ├── images/
│   └── labels/
└── valid/
    ├── images/
    └── labels/
```

2. Train:
```bash
docker-compose exec yolo-dev python scripts/main.py \
  --dataset /app/data/my_dataset \
  --nc 2 \
  --names "class1,class2" \
  --epochs 50
```

### Try Different Datasets

Check [example_datasets.md](example_datasets.md) for more datasets to try!

### Improve Your Model

- Increase epochs: `--epochs 100`
- Add preprocessing: `--preprocess`
- Adjust image size: `--imgsz 640`
- Change batch size: `--batch 32`

## Common Commands

```bash
# Start app
docker-compose up -d yolo-dev

# Stop app
docker-compose down

# View logs
docker-compose logs -f yolo-dev

# Open shell
docker-compose exec yolo-dev bash

# Clean up
docker-compose down -v
```

## Troubleshooting

**Port 8501 already in use?**
```bash
# Edit docker-compose.yml, change port to 8503
ports:
  - "8503:8501"
```

**Can't download Kaggle datasets?**
```bash
# Check your .env file
cat .env
# Make sure credentials are correct
```

**Training is slow?**
```bash
# Reduce batch size
--batch 8

# Or reduce image size
--imgsz 416
```

## Need Help?

- Full guide: [QUICKSTART.md](QUICKSTART.md)
- Docker details: [README.Docker.md](README.Docker.md)
- Check logs: `docker-compose logs -f yolo-dev`
