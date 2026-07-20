"""HTTP server serving camera snapshot JPEGs for the admin UI."""

import json
import logging
import re
from http.server import BaseHTTPRequestHandler, HTTPServer
from threading import Thread
from urllib.parse import parse_qs, urlparse

import cv2

import config
from detector import DeskDetector

logger = logging.getLogger(__name__)


class SnapshotHandler(BaseHTTPRequestHandler):
    detector = None

    def log_message(self, format, *args):
        logger.debug(format, *args)

    def _authorized(self):
        return self.headers.get("X-Detection-Api-Key", "") == config.DETECTION_API_KEY

    def _send_json(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        try:
            self._handle_snapshot()
        except Exception as exc:
            logger.exception("Snapshot error: %s", exc)
            self._send_json(500, {"error": "Snapshot failed"})

    def _handle_snapshot(self):
        if not self._authorized():
            self._send_json(401, {"error": "Unauthorized"})
            return

        parsed = urlparse(self.path)
        if parsed.path != "/snapshot":
            self._send_json(404, {"error": "Not found"})
            return

        rtsp_url = parse_qs(parsed.query).get("rtsp_url", [None])[0]
        if not rtsp_url:
            self._send_json(400, {"error": "rtsp_url is required"})
            return

        frame = self._capture_frame(rtsp_url)
        if frame is None:
            self._send_json(503, {"error": "Cannot read frame"})
            return

        ok, buffer = cv2.imencode(".jpg", frame, [cv2.IMWRITE_JPEG_QUALITY, 85])
        if not ok:
            self._send_json(500, {"error": "Failed to encode frame"})
            return

        data = buffer.tobytes()
        self.send_response(200)
        self.send_header("Content-Type", "image/jpeg")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def _capture_frame(self, rtsp_url):
        if config.MOCK_DETECTION:
            return SnapshotHandler.detector.mock_frame()
        return SnapshotHandler.detector.read_frame(rtsp_url)


def start_snapshot_server(detector):
    SnapshotHandler.detector = detector
    server = HTTPServer((config.SNAPSHOT_HOST, config.SNAPSHOT_PORT), SnapshotHandler)
    thread = Thread(target=server.serve_forever, daemon=True, name="snapshot-server")
    thread.start()
    logger.info(
        "Snapshot server listening on http://%s:%s",
        config.SNAPSHOT_HOST,
        config.SNAPSHOT_PORT,
    )
    return server
