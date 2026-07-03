from datetime import datetime, timezone

import requests

import config


class RailsClient:
    def __init__(self):
        self.base_url = config.RAILS_API_URL.rstrip("/")
        self.headers = {
            "X-Detection-Api-Key": config.DETECTION_API_KEY,
            "Content-Type": "application/json",
        }

    def fetch_config(self):
        response = requests.get(
            f"{self.base_url}/api/v1/detection_config",
            headers=self.headers,
            timeout=30,
        )
        response.raise_for_status()
        return response.json()

    def post_detection(self, employee_id, camera_id, desk_id, status, confidence):
        payload = {
            "employee_id": employee_id,
            "camera_id": camera_id,
            "desk_id": desk_id,
            "status": status,
            "confidence": confidence,
            "detected_at": datetime.now(timezone.utc).isoformat(),
        }
        response = requests.post(
            f"{self.base_url}/api/v1/detections",
            json=payload,
            headers=self.headers,
            timeout=30,
        )
        response.raise_for_status()
        return response.json()

    def update_camera_health(self, camera_id, status):
        response = requests.patch(
            f"{self.base_url}/api/v1/cameras/{camera_id}/health",
            json={"status": status},
            headers=self.headers,
            timeout=30,
        )
        response.raise_for_status()
        return response.json()
