# Test Training Guide

## Current Status
✅ Docker installed (v27.5.1)
✅ Docker Compose installed (v2.32.4)
✅ .env file exists

## Next Steps

### 1. Configure Kaggle Credentials

Edit your `.env` file and add your Kaggle credentials:

```bash
KAGGLE_USERNAME=your_kaggle_username
KAGGLE_KEY=your_kaggle_api_key
```

**How to get Kaggle credentials:**
1. Go to https://www.kaggle.com/account
2. Scroll to "API" section
3. Click "Create New API Token"
4. This downloads `kaggle.json` with your credentials
5. Copy the username and key to `.env`

### 2. Start the Application

```powershell
# Start the container
docker-compose up -d yolo-dev

# Check if it's running
docker-compose ps

# View logs
docker-compose logs -f yolo-dev
```

### 3. Access the Web Interface

Open your browser: **http://localhost:8501**

### 4. Test Training Options

#### Option A: Quick Test (5 minutes)
Train on a small dataset with few epochs:

```powershell
docker-compose run --rm yolo-train `
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd `
  --nc 1 `
  --names Potholes `
  --epochs 5 `
  --imgsz 416 `
  --batch 8
```

#### Option B: Train on Your Own Images

1. **Prepare your dataset** in YOLO format:
```
./data/my_dataset/
├── train/
│   ├── images/
│   │   ├── img1.jpg
│   │   ├── img2.jpg
│   │   └── ...
│   └── labels/
│       ├── img1.txt  (YOLO format: class x_center y_center width height)
│       ├── img2.txt
│       └── ...
└── valid/
    ├── images/
    └── labels/
```

2. **Train on your dataset:**
```powershell
# Using the container
docker-compose exec yolo-dev python scripts/main.py `
  --dataset /app/data/my_dataset `
  --nc 2 `
  --names "class1,class2" `
  --epochs 50 `
  --imgsz 512 `
  --batch 16
```

#### Option C: Use Streamlit UI (Easiest)

1. Start the app: `docker-compose up -d yolo-dev`
2. Open http://localhost:8501
3. Go to "Training" page
4. Fill in the form:
   - Dataset: Kaggle handle or upload ZIP
   - Number of classes
   - Class names (comma-separated)
   - Training parameters
5. Click "Start Training"

### 5. Monitor Training

```powershell
# View logs in real-time
docker-compose logs -f yolo-dev

# Or check training outputs
ls ./runs/train/yolo_train/
```

### 6. Test Inference

After training, test your model:

```powershell
# On an image
docker-compose run --rm yolo-inference `
  --model ./runs/train/yolo_train/weights/best.pt `
  --input ./data/test_image.jpg `
  --output ./runs/result.jpg `
  --no-display

# Check the result
start ./runs/result.jpg
```

## Troubleshooting

### Container won't start
```powershell
# Check logs
docker-compose logs yolo-dev

# Rebuild image
docker-compose build yolo-dev

# Try again
docker-compose up -d yolo-dev
```

### Port 8501 already in use
Edit `docker-compose.yml` and change the port:
```yaml
ports:
  - "8503:8501"  # Use 8503 instead
```

### Can't download Kaggle datasets
```powershell
# Verify credentials in .env
cat .env

# Test inside container
docker-compose exec yolo-dev bash
# Inside container:
echo $KAGGLE_USERNAME
echo $KAGGLE_KEY
```

### Training is slow
- Reduce batch size: `--batch 8`
- Reduce image size: `--imgsz 416`
- Reduce epochs for testing: `--epochs 5`

## Example Datasets to Try

From `example_datasets.md`:

1. **Pothole Detection** (easiest)
   - Handle: `jocelyndumlao/multi-weather-pothole-detection-mwpd`
   - Classes: 1
   - Names: "Potholes"

2. **Traffic Signs**
   - Handle: `valentynsichkar/traffic-signs-dataset-in-yolo-format`
   - Classes: 4
   - Names: "prohibitory,danger,mandatory,other"

3. **License Plates**
   - Handle: `andrewmvd/car-plate-detection`
   - Classes: 1
   - Names: "license_plate"

## Commands Reference

```powershell
# Start app
docker-compose up -d yolo-dev

# Stop app
docker-compose down

# View logs
docker-compose logs -f yolo-dev

# Open shell in container
docker-compose exec yolo-dev bash

# Train model
docker-compose run --rm yolo-train --dataset <handle> --nc <num> --names <names>

# Run inference
docker-compose run --rm yolo-inference --model <path> --input <path>

# Clean up
docker-compose down -v
```

## What to Expect

### Training Output
- Progress bars for each epoch
- Loss metrics
- Validation results
- Model saved to `./runs/train/yolo_train/weights/best.pt`

### Inference Output
- Annotated image/video with bounding boxes
- Confidence scores
- Class labels
- Saved to specified output path

## Next Steps After Testing

Once you've successfully trained and tested:

1. ✅ Experiment with different datasets
2. ✅ Adjust hyperparameters
3. ✅ Try preprocessing: `--preprocess`
4. ✅ Export models: `--export-ncnn`
5. ✅ Set up GitHub Actions for CI/CD
