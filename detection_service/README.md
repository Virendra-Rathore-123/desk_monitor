# AI Desk Detection Service

Python service that monitors camera streams, detects people at assigned desks using YOLO, and reports presence to the Rails API.

## How it works

1. Fetches cameras, desk polygons, and employee assignments from `GET /api/v1/detection_config`
2. Reads one frame per camera from each RTSP URL
3. Runs YOLOv8 person detection
4. Checks if a person's center point falls inside the desk polygon
5. Posts `present` or `away` to `POST /api/v1/detections`
6. Updates camera online/offline status via `PATCH /api/v1/cameras/:id/health`

## Setup

```bash
cd detection_service
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

## Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `RAILS_API_URL` | `http://localhost:3000` | Rails API base URL |
| `DETECTION_API_KEY` | `dev-detection-key` | Must match Rails `DETECTION_API_KEY` |
| `DETECTION_POLL_INTERVAL` | `5` | Seconds between detection cycles |
| `DETECTION_CONFIDENCE_THRESHOLD` | `0.5` | Minimum YOLO confidence |
| `YOLO_MODEL` | `yolov8n.pt` | YOLO model (auto-downloads) |
| `MOCK_DETECTION` | `false` | Skip YOLO, simulate person in frame |

## Run

```bash
# Ensure Rails is running with employees, cameras, desks, and assignments configured
python main.py
```

## Testing without a real camera

Use a video file as the RTSP URL in the admin UI:

```
rtsp_url: /path/to/test_video.mp4
```

OpenCV `VideoCapture` accepts local file paths.

Or set `MOCK_DETECTION=true` to simulate detections without YOLO.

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
