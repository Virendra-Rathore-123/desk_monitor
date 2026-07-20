#!/usr/bin/env python3
"""AI Desk Detection Service — reads camera streams, detects people at desks, reports to Rails."""

import logging
import sys
import time

import config
from api_client import RailsClient
from detector import DeskDetector

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[logging.StreamHandler(sys.stdout)],
)
logger = logging.getLogger(__name__)


def group_desks_by_camera(desks):
    grouped = {}
    for desk in desks:
        if not desk.get("employee"):
            continue
        grouped.setdefault(desk["camera_id"], []).append(desk)
    return grouped


def process_camera(client, detector, camera, desks):
    camera_id = camera["id"]

    if config.MOCK_DETECTION:
        frame = detector.mock_frame()
        client.update_camera_health(camera_id, "online")
        logger.debug("Camera %s (%s): mock mode — skipping RTSP", camera_id, camera["name"])
    else:
        frame = detector.read_frame(camera["rtsp_url"])
        if frame is None:
            logger.warning("Camera %s (%s): cannot read frame", camera_id, camera["name"])
            client.update_camera_health(camera_id, "offline")
            return
        client.update_camera_health(camera_id, "online")

    for desk in desks:
        result = detector.check_desk(frame, desk)
        if not result:
            continue

        client.post_detection(
            employee_id=result["employee_id"],
            camera_id=camera_id,
            desk_id=result["desk_id"],
            status=result["status"],
            confidence=result["confidence"],
        )
        logger.info(
            "Desk %s — employee %s: %s (%.2f)",
            desk["desk_name"],
            desk["employee"]["name"],
            result["status"],
            result["confidence"],
        )


def run_loop():
    client = RailsClient()
    detector = DeskDetector()

    from snapshot_server import start_snapshot_server

    start_snapshot_server(detector)

    logger.info("Detection service started (poll every %ss)", config.POLL_INTERVAL)
    logger.info("Rails API: %s", config.RAILS_API_URL)

    while True:
        try:
            data = client.fetch_config()
            cameras = {c["id"]: c for c in data["cameras"]}
            desks_by_camera = group_desks_by_camera(data["desks"])

            for camera_id, desks in desks_by_camera.items():
                camera = cameras.get(camera_id)
                if not camera:
                    continue
                process_camera(client, detector, camera, desks)

        except Exception as e:
            logger.error("Loop error: %s", e)

        time.sleep(config.POLL_INTERVAL)


if __name__ == "__main__":
    run_loop()
