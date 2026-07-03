import logging

import cv2
import numpy as np

import config

logger = logging.getLogger(__name__)

PERSON_CLASS_ID = 0


def point_in_polygon(x, y, polygon):
    """Ray-casting algorithm. polygon: list of {x, y} dicts."""
    n = len(polygon)
    inside = False
    j = n - 1
    for i in range(n):
        xi, yi = polygon[i]["x"], polygon[i]["y"]
        xj, yj = polygon[j]["x"], polygon[j]["y"]
        if ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi):
            inside = not inside
        j = i
    return inside


def bbox_center(bbox):
    x1, y1, x2, y2 = bbox
    return ((x1 + x2) / 2, (y1 + y2) / 2)


class DeskDetector:
    def __init__(self):
        self.model = None
        if not config.MOCK_DETECTION:
            from ultralytics import YOLO

            self.model = YOLO(config.YOLO_MODEL)
            logger.info("Loaded YOLO model: %s", config.YOLO_MODEL)

    def read_frame(self, rtsp_url):
        cap = cv2.VideoCapture(rtsp_url)
        if not cap.isOpened():
            cap.release()
            return None
        success, frame = cap.read()
        cap.release()
        return frame if success else None

    def detect_persons(self, frame):
        if config.MOCK_DETECTION:
            h, w = frame.shape[:2]
            return [{"bbox": [w * 0.4, h * 0.4, w * 0.6, h * 0.6], "confidence": 0.9}]

        results = self.model(frame, verbose=False)[0]
        persons = []
        for box in results.boxes:
            if int(box.cls[0]) != PERSON_CLASS_ID:
                continue
            conf = float(box.conf[0])
            if conf < config.CONFIDENCE_THRESHOLD:
                continue
            x1, y1, x2, y2 = box.xyxy[0].tolist()
            persons.append({"bbox": [x1, y1, x2, y2], "confidence": conf})
        return persons

    def check_desk(self, frame, desk):
        polygon = desk["polygon_coordinates"]
        employee = desk.get("employee")
        if not employee or not polygon:
            return None

        persons = self.detect_persons(frame)
        for person in persons:
            center = bbox_center(person["bbox"])
            if point_in_polygon(center[0], center[1], polygon):
                return {
                    "employee_id": employee["id"],
                    "desk_id": desk["id"],
                    "status": "present",
                    "confidence": person["confidence"],
                }

        return {
            "employee_id": employee["id"],
            "desk_id": desk["id"],
            "status": "away",
            "confidence": 1.0,
        }
