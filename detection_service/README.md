# AI Desk Detection Service

Python service that monitors camera streams, detects people at assigned desks, and reports presence to the Rails API.

## How it works

1. Fetches cameras, desk polygons, and employee assignments from `GET /api/v1/detection_config`
2. Reads one frame per camera from each RTSP URL
3. Detects people (OpenCV HOG by default, or optional YOLOv8)
4. Checks if a person's center point falls inside the desk polygon
5. Posts `present` or `away` to `POST /api/v1/detections`
6. Updates camera online/offline status via `PATCH /api/v1/cameras/:id/health`

## Prerequisites (Ubuntu/Debian)

Python 3.8+ with `pip` and `venv`. If you see `Command 'pip' not found`:

```bash
sudo apt update
sudo apt install python3-pip python3.8-venv
```

On other Python versions, use e.g. `python3.10-venv` instead of `python3.8-venv`.

> **Do not use system `pip` directly.** Always use a virtual environment (see below).

## Setup

Default install uses **OpenCV HOG** (~50MB, no PyTorch). For YOLO (~800MB):

```bash
cd detection_service
chmod +x setup.sh run.sh
./setup.sh          # lightweight (recommended)
./setup.sh --yolo   # optional: adds YOLO/PyTorch
```

## Run

```bash
source venv/bin/activate
python main.py

# or
./run.sh
```

## Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `RAILS_API_URL` | `http://localhost:3000` | Rails API base URL |
| `DETECTION_API_KEY` | `dev-detection-key` | Must match Rails `DETECTION_API_KEY` |
| `DETECTION_POLL_INTERVAL` | `5` | Seconds between detection cycles |
| `DETECTION_CONFIDENCE_THRESHOLD` | `0.5` | Minimum detection confidence |
| `DETECTOR` | `hog` | `hog` (default), `yolo`, or use `MOCK_DETECTION=true` |
| `YOLO_MODEL` | `yolov8n.pt` | YOLO model when `DETECTOR=yolo` |
| `MOCK_DETECTION` | `false` | Simulate person in frame (no camera/YOLO needed) |

## Run

```bash
# Ensure Rails is running with employees, cameras, desks, and assignments configured
./run.sh
```

## Testing without a real camera

Use a video file as the RTSP URL in the admin UI:

```
rtsp_url: /path/to/test_video.mp4
```

OpenCV `VideoCapture` accepts local file paths.

Or set `MOCK_DETECTION=true` to simulate detections without a camera or ML model.

## Desk polygon format

Define desk regions in the admin UI as JSON coordinates (pixel values relative to camera frame):

```json
[
  {"x": 100, "y": 150},
  {"x": 400, "y": 150},
  {"x": 400, "y": 400},
  {"x": 100, "y": 400}
]
```

Draw polygons on a snapshot from your camera to get accurate coordinates.
