# Training Examples - Ready to Use

## Example 1: Quick Test (5 minutes)

Test the setup with a small training run:

```powershell
docker-compose run --rm yolo-train `
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd `
  --nc 1 `
  --names Potholes `
  --epochs 5 `
  --imgsz 416 `
  --batch 8 `
  --device cpu
```

**Expected output:**
- Downloads dataset (~100MB)
- Trains for 5 epochs (~2-3 minutes on CPU)
- Saves model to `./runs/train/yolo_train/weights/best.pt`

## Example 2: Train on Your Own Images

### Step 1: Prepare Your Dataset

Create this structure in `./data/`:

```
./data/my_custom_dataset/
├── train/
│   ├── images/
│   │   ├── image1.jpg
│   │   ├── image2.jpg
│   │   └── ...
│   └── labels/
│       ├── image1.txt
│       ├── image2.txt
│       └── ...
└── valid/
    ├── images/
    │   ├── val1.jpg
    │   └── ...
    └── labels/
        ├── val1.txt
        └── ...
```

### Step 2: Label Format (YOLO)

Each `.txt` file contains one line per object:
```
class_id x_center y_center width height
```

Example `image1.txt`:
```
0 0.5 0.5 0.3 0.4
1 0.2 0.3 0.1 0.2
```

Where:
- `class_id`: 0, 1, 2, ... (integer)
- `x_center, y_center`: center of box (0.0 to 1.0, normalized by image width/height)
- `width, height`: box dimensions (0.0 to 1.0, normalized)

### Step 3: Train

```powershell
docker-compose exec yolo-dev python scripts/main.py `
  --dataset /app/data/my_custom_dataset `
  --nc 2 `
  --names "person,car" `
  --epochs 50 `
  --imgsz 640 `
  --batch 16
```

## Example 3: Traffic Sign Detection

```powershell
docker-compose run --rm yolo-train `
  --dataset valentynsichkar/traffic-signs-dataset-in-yolo-format `
  --nc 4 `
  --names "prohibitory,danger,mandatory,other" `
  --epochs 30 `
  --imgsz 512 `
  --batch 16
```

## Example 4: License Plate Detection

```powershell
docker-compose run --rm yolo-train `
  --dataset andrewmvd/car-plate-detection `
  --nc 1 `
  --names "license_plate" `
  --epochs 40 `
  --imgsz 640 `
  --batch 16
```

## Example 5: With Preprocessing

Add data augmentation and cleaning:

```powershell
docker-compose run --rm yolo-train `
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd `
  --nc 1 `
  --names Potholes `
  --epochs 50 `
  --preprocess `
  --imgsz 512 `
  --batch 16
```

## Example 6: Resume Training

If training was interrupted:

```powershell
docker-compose run --rm yolo-train `
  --resume `
  --project /app/runs/train `
  --name yolo_train
```

## Example 7: Continue Training (More Epochs)

Train an existing model for more epochs:

```powershell
docker-compose run --rm yolo-train `
  --weights /app/runs/train/yolo_train/weights/best.pt `
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd `
  --nc 1 `
  --names Potholes `
  --epochs 100 `
  --imgsz 512 `
  --batch 16
```

## Inference Examples

### On a Single Image

```powershell
docker-compose run --rm yolo-inference `
  --model ./runs/train/yolo_train/weights/best.pt `
  --input ./data/test_image.jpg `
  --output ./runs/result.jpg `
  --conf 0.5 `
  --no-display

# View result
start ./runs/result.jpg
```

### On a Video

```powershell
docker-compose run --rm yolo-inference `
  --model ./runs/train/yolo_train/weights/best.pt `
  --input ./data/test_video.mp4 `
  --output ./runs/result.mp4 `
  --conf 0.5 `
  --no-display

# View result
start ./runs/result.mp4
```

### On Multiple Images

```powershell
# Process all images in a folder
Get-ChildItem ./data/test_images/*.jpg | ForEach-Object {
    $name = $_.BaseName
    docker-compose run --rm yolo-inference `
      --model ./runs/train/yolo_train/weights/best.pt `
      --input "./data/test_images/$($_.Name)" `
      --output "./runs/results/$name-result.jpg" `
      --no-display
}
```

## Parameter Guide

### Training Parameters

- `--dataset`: Kaggle dataset handle or local path
- `--nc`: Number of classes (integer)
- `--names`: Class names (comma-separated, no spaces)
- `--epochs`: Training epochs (more = better, but slower)
- `--imgsz`: Input image size (416, 512, 640, etc.)
- `--batch`: Batch size (higher = faster, but needs more RAM)
- `--device`: `0` for GPU, `cpu` for CPU
- `--preprocess`: Enable data cleaning and augmentation
- `--resume`: Resume from last checkpoint
- `--weights`: Path to pretrained weights
- `--export-ncnn`: Export to NCNN format after training

### Inference Parameters

- `--model`: Path to trained model (.pt file)
- `--input`: Input image/video path or `webcam`
- `--output`: Output path for results
- `--conf`: Confidence threshold (0.0 to 1.0)
- `--no-display`: Don't show results (for headless mode)

## Tips for Better Results

### 1. Start Small
```powershell
# Test with few epochs first
--epochs 5
```

### 2. Adjust Batch Size
```powershell
# If out of memory, reduce batch size
--batch 8

# If training is slow, increase batch size
--batch 32
```

### 3. Use Preprocessing
```powershell
# Improves model robustness
--preprocess
```

### 4. Increase Image Size
```powershell
# Better accuracy, but slower
--imgsz 640

# Faster training
--imgsz 416
```

### 5. More Epochs
```powershell
# Better results
--epochs 100
```

## Monitoring Training

### View Logs
```powershell
docker-compose logs -f yolo-dev
```

### Check Training Progress
```powershell
# Training outputs are in:
ls ./runs/train/yolo_train/

# View training plots
start ./runs/train/yolo_train/results.png
```

### Check Model Performance
```powershell
# Best model
ls ./runs/train/yolo_train/weights/best.pt

# Last checkpoint
ls ./runs/train/yolo_train/weights/last.pt
```

## Troubleshooting

### Out of Memory
```powershell
# Reduce batch size
--batch 4

# Reduce image size
--imgsz 416
```

### Training Too Slow
```powershell
# Use GPU if available
--device 0

# Reduce image size
--imgsz 416

# Increase batch size
--batch 32
```

### Poor Results
```powershell
# Train longer
--epochs 100

# Use preprocessing
--preprocess

# Increase image size
--imgsz 640

# Check your dataset quality
```

## Next Steps

After successful training:

1. ✅ Test inference on new images
2. ✅ Adjust confidence threshold
3. ✅ Export model: `--export-ncnn`
4. ✅ Try different datasets
5. ✅ Experiment with hyperparameters
