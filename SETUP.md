# Desk Monitor — Setup Guide

Complete setup for admin UI, Rails API, detection service, and notifications.

## Prerequisites

| Tool | Version |
|------|---------|
| Ruby | 3.3+ |
| Node | 20+ |
| PostgreSQL | 15+ |
| Redis | 7+ |
| Python | 3.8+ |

**Ubuntu/Debian one-time install:**

```bash
sudo apt update
sudo apt install -y postgresql redis-server ruby-full build-essential \
  libpq-dev nodejs npm python3-pip python3.8-venv
```

---

## Option A — Docker (easiest)

From project root:

```bash
cd ~/rails_work/desk_monitor
docker compose up --build
```

| Service | URL |
|---------|-----|
| Admin UI | http://localhost:5173 |
| API | http://localhost:3000 |
| Login | `admin@deskmonitor.com` / `password123` |

Detection runs in mock mode inside Docker. For real cameras, run the Python service locally (Option B, step 5).

---

## Option B — Manual (5 terminals)

### Terminal 1 — PostgreSQL & Redis

```bash
sudo service postgresql start
sudo service redis-server start
```

### Terminal 2 — Rails API

```bash
cd ~/rails_work/desk_monitor/backend
bundle install
rails db:create db:migrate db:seed
DETECTION_API_KEY=dev-detection-key bundle exec rails server -p 3000
```

### Terminal 3 — Sidekiq (background jobs)

```bash
cd ~/rails_work/desk_monitor/backend
bundle exec sidekiq
```

### Terminal 4 — Away notifications (run every minute)

```bash
cd ~/rails_work/desk_monitor/backend
# One-shot test:
bundle exec rake attendance:check_away

# Or loop every 60s:
while true; do bundle exec rake attendance:check_away; sleep 60; done
```

### Terminal 5 — React admin UI

```bash
cd ~/rails_work/desk_monitor/frontend
npm install
npm run dev
```

Open http://localhost:5173 — login: `admin@deskmonitor.com` / `password123`

### Terminal 6 — Python detection service

```bash
cd ~/rails_work/desk_monitor/detection_service
./setup.sh          # first time only (~70MB, no PyTorch)
./run.sh            # real detection (needs camera/video)

# OR mock mode (no camera needed):
MOCK_DETECTION=true ./run.sh
```

---

## How desk detection works

```
Camera frame
    ↓
Person detection (HOG or YOLO) — finds people in frame
    ↓
For each assigned desk: is person's center inside desk polygon?
    ↓
YES → status: present    NO → status: away
    ↓
POST /api/v1/detections → updates dashboard in real time
```

**Important:** One employee per desk. The system checks if **any person** is inside that desk's polygon — it does not identify *which* person (no face recognition yet).

### Desk polygon

Each desk has pixel coordinates on the camera image, e.g.:

```json
[
  {"x": 120, "y": 80},
  {"x": 350, "y": 80},
  {"x": 350, "y": 300},
  {"x": 120, "y": 300}
]
```

Draw this around the chair/desk area on a snapshot from your camera.

---

## Real testing (step by step)

### 1. Configure in admin UI

1. **Employees** — add staff
2. **Cameras** — add camera with RTSP URL or local video file:
   - Real camera: `rtsp://user:pass@192.168.1.100:554/stream`
   - Test with video file: `/home/rails/videos/office_test.mp4`
3. **Desks** — create desk, select camera, set polygon JSON (coordinates from a camera snapshot)
4. **Desks → Assign** — link employee to desk

### 2. Start detection (no mock)

```bash
cd ~/rails_work/desk_monitor/detection_service
source venv/bin/activate
# Edit .env: MOCK_DETECTION=false, DETECTOR=hog
python main.py
```

You should see logs like:

```
Desk desk1 — employee Virendra Rathore: present (0.72)
```

### 3. Test leaving desk

Walk away from the desk polygon. After ~5 seconds (poll interval), status changes to `away` on the dashboard.

### 4. Notifications (leave desk only)

Notifications fire **only when someone leaves** and stays away for **5+ minutes** (configurable).

- No notification when someone arrives (present)
- Notification example: *"Virendra Rathore has been away for more than 5 minutes."*

Change threshold:

```bash
AWAY_THRESHOLD_MINUTES=3 bundle exec rails server   # Rails
```

Ensure the away-check loop is running (Terminal 4 above).

---

## Live camera view & polygon drawing

- **Cameras page** — click the eye icon for a live snapshot (refreshes every 3s)
- **Desks page** — click corners on the camera image to draw the desk polygon (no JSON needed)

Requires the detection service running (`./run.sh`). Use `MOCK_DETECTION=true` for demo without a real camera.

Rails proxies snapshots through `GET /api/v1/cameras/:id/snapshot` → Python on port `5050`.

---

## Environment variables

| Variable | Where | Default | Purpose |
|----------|-------|---------|---------|
| `DETECTION_API_KEY` | Rails + Python | `dev-detection-key` | Auth between services |
| `MOCK_DETECTION` | Python | `false` | Skip camera, simulate present |
| `DETECTOR` | Python | `hog` | `hog` or `yolo` |
| `AWAY_THRESHOLD_MINUTES` | Rails | `5` | Minutes away before notification |
| `DETECTION_POLL_INTERVAL` | Python | `5` | Seconds between checks |
| `DETECTION_SNAPSHOT_URL` | Rails | `http://localhost:5050` | Python snapshot server |
| `SNAPSHOT_PORT` | Python | `5050` | Snapshot HTTP port |

---

## Quick health check

```bash
# API up?
curl http://localhost:3000/up

# Detection config?
curl -H "X-Detection-Api-Key: dev-detection-key" http://localhost:3000/api/v1/detection_config

# Backend tests
cd backend && bundle exec rspec
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `cannot read frame` | Bad RTSP URL; test in VLC first, or use video file path |
| Employee always away | Polygon coordinates wrong; redraw on camera snapshot |
| No notifications | Run `rake attendance:check_away` loop; wait 5+ min after leaving |
| Pip timeout on setup | Use `./setup.sh` (no PyTorch); add `--yolo` only if needed |
| Camera preview empty | Start detection service: `MOCK_DETECTION=true ./run.sh` |
