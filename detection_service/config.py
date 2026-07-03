import os
from dotenv import load_dotenv

load_dotenv()

RAILS_API_URL = os.getenv("RAILS_API_URL", "http://localhost:3000")
DETECTION_API_KEY = os.getenv("DETECTION_API_KEY", "dev-detection-key")
POLL_INTERVAL = int(os.getenv("DETECTION_POLL_INTERVAL", "5"))
CONFIDENCE_THRESHOLD = float(os.getenv("DETECTION_CONFIDENCE_THRESHOLD", "0.5"))
YOLO_MODEL = os.getenv("YOLO_MODEL", "yolov8n.pt")
MOCK_DETECTION = os.getenv("MOCK_DETECTION", "false").lower() == "true"
