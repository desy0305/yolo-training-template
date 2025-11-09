# Quick Test - 5 Minutes to Your First Model

## ✅ Prerequisites
- GUI is working at http://localhost:8501
- Docker container is running

## Test 1: Train a Model (3 minutes)

### Option A: Using GUI (Easiest)

1. Open http://localhost:8501
2. Click **"Training"** in sidebar
3. Fill in:
   - **Dataset**: `jocelyndumlao/multi-weather-pothole-detection-mwpd`
   - **Number of Classes**: `1`
   - **Class Names**: `Potholes`
   - **Epochs**: `5`
   - **Image Size**: `416`
   - **Batch Size**: `8`
4. Click **"Start Training"**
5. Watch progress!

### Option B: Command Line (Faster)

```powershell
docker-compose run --rm yolo-train `
  --dataset jocelyndumlao/multi-weather-pothole-detection-mwpd `
  --nc 1 `
  --names Potholes `
  --epochs 5 `
  --imgsz 416 `
  --batch 8
```

**What happens:**
- Downloads dataset (~100MB)
- Trains for 5 epochs (~3-5 minutes)
- Saves model to `./runs/train/yolo_train/weights/best.pt`

## Test 2: Run Inference (30 seconds)

### Find a Test Image

Download any road image from Google Images or use your own, save it as `./data/test_road.jpg`

### Run Detection

**Via GUI:**
1. Go to **"Inference"** page
2. Upload model: `./runs/train/yolo_train/weights/best.pt`
3. Upload image: `./data/test_road.jpg`
4. Set confidence: `0.5`
5. Click **"Run Inference"**
6. See detected potholes!

**Via Command Line:**
```powershell
docker-compose run --rm yolo-inference `
  --model ./runs/train/yolo_train/weights/best.pt `
  --input ./data/test_road.jpg `
  --output ./runs/result.jpg `
  --no-display

# View result
start ./runs/result.jpg
```

## Test 3: Train on Your Own Images

### Step 1: Prepare Dataset

Create folder structure:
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

### Step 2: Create Labels

Each `.txt` file (YOLO format):
```
class_id x_center y_center width height
```

**Example** `img1.txt` (2 objects):
```
0 0.5 0.5 0.3 0.4
1 0.2 0.3 0.1 0.2
```

Values are normalized (0.0 to 1.0):
- `class_id`: 0, 1, 2... (your class number)
- `x_center, y_center`: center of box (relative to image size)
- `width, height`: box size (relative to image size)

### Step 3: Train

```powershell
docker-compose exec yolo-dev python scripts/main.py `
  --dataset /app/data/my_dataset `
  --nc 2 `
  --names "class1,class2" `
  --epochs 50 `
  --imgsz 640 `
  --batch 16
```

## Vision Capabilities

YOLO can detect:
- ✅ Multiple objects in one image
- ✅ Multiple classes (person, car, dog, etc.)
- ✅ Objects in images (JPG, PNG)
- ✅ Objects in videos (MP4, AVI, MOV)
- ✅ Real-time webcam detection

**Example Use Cases:**
- Detect potholes in roads
- Count people in crowds
- Find license plates
- Identify traffic signs
- Detect defects in products
- Track objects in videos

## More Test Datasets

Try these from `example_datasets.md`:

### Traffic Signs
```powershell
docker-compose run --rm yolo-train `
  --dataset valentynsichkar/traffic-signs-dataset-in-yolo-format `
  --nc 4 `
  --names "prohibitory,danger,mandatory,other" `
  --epochs 10
```

### License Plates
```powershell
docker-compose run --rm yolo-train `
  --dataset andrewmvd/car-plate-detection `
  --nc 1 `
  --names "license_plate" `
  --epochs 10
```

## Check Your Results

### Training Outputs
```powershell
# View training folder
ls ./runs/train/yolo_train/

# Best model
ls ./runs/train/yolo_train/weights/best.pt

# Training plots
start ./runs/train/yolo_train/results.png
```

### Inference Outputs
```powershell
# View results
ls ./runs/

# Open result image
start ./runs/result.jpg
```

## Troubleshooting

### Training is slow
```powershell
# Reduce batch size
--batch 4

# Reduce image size
--imgsz 416
```

### Out of memory
```powershell
# Use smaller batch
--batch 4

# Use CPU instead of GPU
--device cpu
```

### Poor detection results
```powershell
# Train longer
--epochs 50

# Use larger images
--imgsz 640

# Add preprocessing
--preprocess
```

## Next Steps

1. ✅ Trained your first model
2. ✅ Ran inference
3. 🔜 Train on your own images
4. 🔜 Adjust parameters for better results
5. 🔜 Export model: `--export-ncnn`
6. 🔜 Deploy to production

## Labeling Tools

Need to label your images? Use:

1. **LabelImg** (Free, Desktop)
   - Download: https://github.com/heartexlabs/labelImg
   - Easy to use
   - Exports YOLO format

2. **Roboflow** (Online, Free tier)
   - https://roboflow.com
   - Auto-labeling features
   - Dataset management

3. **CVAT** (Advanced, Free)
   - https://www.cvat.ai
   - Team collaboration
   - Video annotation

4. **Auto-labeling** (In GUI)
   - Go to "Auto-labeling" page
   - Uses GroundingDINO
   - Text-prompt based detection

## Summary

You now know how to:
- ✅ Train models via GUI or command line
- ✅ Run inference on images/videos
- ✅ Prepare your own datasets
- ✅ Use different datasets
- ✅ Check training results
- ✅ Troubleshoot issues

**Ready to build your own computer vision application!** 🚀
