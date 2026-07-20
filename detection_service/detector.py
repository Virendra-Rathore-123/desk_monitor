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
        self.mode = "mock" if config.MOCK_DETECTION else config.DETECTOR
        self.yolo_model = None
        self.hog = None
        self.captures = {}

        if self.mode == "yolo":
            from ultralytics import YOLO

            self.yolo_model = YOLO(config.YOLO_MODEL)
            logger.info("Detector: YOLO (%s)", config.YOLO_MODEL)
        elif self.mode == "hog":
            self.hog = cv2.HOGDescriptor()
            self.hog.setSVMDetector(cv2.HOGDescriptor_getDefaultPeopleDetector())
            logger.info("Detector: OpenCV HOG (lightweight, no PyTorch)")
        else:
            logger.info("Detector: mock")

    def mock_frame(self):
        return np.zeros((480, 640, 3), dtype=np.uint8)

    def read_frame(self, rtsp_url):
        is_file = not rtsp_url.startswith(('rtsp://', 'http://', 'https://'))

        if is_file:
            cap = self.captures.get(rtsp_url)
            if cap is None:
                cap = cv2.VideoCapture(rtsp_url)
                self.captures[rtsp_url] = cap

            if cap.isOpened():
                success, frame = cap.read()
                if not success:
                    # Loop video: release and re-open to guarantee reset on all decoders/codecs
                    cap.release()
                    cap = cv2.VideoCapture(rtsp_url)
                    self.captures[rtsp_url] = cap
                    success, frame = cap.read()
                if success:
                    return frame
            return None
        else:
            cap = cv2.VideoCapture(rtsp_url)
            if not cap.isOpened():
                cap.release()
                return None
            success, frame = cap.read()
            cap.release()
            return frame if success else None

    def detect_persons(self, frame):
        if self.mode == "mock":
            h, w = frame.shape[:2]
            return [{"bbox": [w * 0.4, h * 0.4, w * 0.6, h * 0.6], "confidence": 0.9}]

        if self.mode == "hog":
            return self._detect_hog(frame)

        return self._detect_yolo(frame)

    def _detect_hog(self, frame):
        boxes, weights = self.hog.detectMultiScale(
            frame, winStride=(8, 8), padding=(8, 8), scale=1.05
        )
        persons = []
        for i, (x, y, w, h) in enumerate(boxes):
            conf = float(weights[i]) if len(weights) > i else 0.5
            if conf < config.CONFIDENCE_THRESHOLD:
                continue
            persons.append({"bbox": [x, y, x + w, y + h], "confidence": conf})
        return persons

    def _detect_yolo(self, frame):
        results = self.yolo_model(frame, verbose=False)[0]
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
        employee = desk.get("employee")
        if not employee:
            return None

        if self.mode == "mock":
            return {
                "employee_id": employee["id"],
                "desk_id": desk["id"],
                "status": "present",
                "confidence": 0.95,
            }

        polygon = desk["polygon_coordinates"]
        if not polygon:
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
