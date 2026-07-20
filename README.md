# AI Office Seat Monitoring System

End-to-end desk presence monitoring: admin UI, Rails API, Python YOLO detection service, and real-time dashboard.

## Architecture

```
┌─────────────┐     RTSP      ┌──────────────────┐     REST API    ┌─────────────┐
│   Cameras   │──────────────▶│ detection_service │──────────────▶│ Rails API   │
└─────────────┘               │ (Python/YOLO)     │               └──────┬──────┘
                              └──────────────────┘                      │
┌─────────────┐                                                         │
│ React Admin │◀────────────────────────────────────────────────────────┘
└─────────────┘              JWT + ActionCable
```

## Quick start (Docker)

```bash
docker compose up --build
```

- Admin UI: http://localhost:5173
- API: http://localhost:3000
- Login: `admin@deskmonitor.com` / `password123`

## Manual setup

### 1. Backend

```bash
cd backend && bundle install
rails db:create db:migrate db:seed
DETECTION_API_KEY=dev-detection-key rails server -p 3000
```

### 2. Sidekiq + attendance checker

```bash
bundle exec sidekiq
# Schedule every minute:
bundle exec rake attendance:check_away
```

### 3. Frontend

```bash
cd frontend && npm install && npm run dev
```

### 4. Python detection service

**First time on Ubuntu/Debian** — install pip and venv:

```bash
sudo apt update
sudo apt install python3-pip python3-venv
```

Then:

```bash
cd detection_service
./setup.sh      # creates venv, installs deps
./run.sh        # starts detection loop
```

Or without the helper scripts:

```bash
cd detection_service
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python main.py
```

> **Alternative:** `docker compose up detection` — no local Python setup needed.

See [detection_service/README.md](detection_service/README.md) for details.

## A-to-Z workflow

### Step 1 — Configure in admin UI

1. **Employees** — add staff with photos
2. **Cameras** — add name, location, RTSP URL (`rtsp://...` or local video path for testing)
3. **Desks** — draw polygon coordinates for each desk region on the camera frame
4. **Assign** — link each employee to their desk (Desks page)

### Step 2 — Start detection service

```bash
cd detection_service && python main.py
```

The service will:
- Fetch config from `GET /api/v1/detection_config`
- Read camera frames
- Run YOLOv8 person detection
- Check if person center is inside desk polygon
- Post `present` or `away` to Rails
- Mark cameras online/offline

### Step 3 — Monitor dashboard

- **Present / Away** counts update in real time
- **Notifications** when someone is away > 5 minutes
- **Camera offline** alerts when stream fails

## Environment variables

| Variable | Where | Default |
|----------|-------|---------|
| `DETECTION_API_KEY` | Rails + Python | `dev-detection-key` |
| `AWAY_THRESHOLD_MINUTES` | Rails | `5` |
| `DETECTION_POLL_INTERVAL` | Python | `5` |
| `DETECTION_CONFIDENCE_THRESHOLD` | Python | `0.5` |
| `MOCK_DETECTION` | Python | `false` |

## API endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/api/v1/auth/login` | — | Admin login |
| GET | `/api/v1/dashboard` | JWT | Dashboard stats |
| CRUD | `/api/v1/employees` | JWT | Employees |
| CRUD | `/api/v1/cameras` | JWT | Cameras |
| CRUD | `/api/v1/desks` | JWT | Desks |
| POST | `/api/v1/desk_assignments` | JWT | Assign desk |
| GET | `/api/v1/detection_config` | API Key | Config for Python service |
| POST | `/api/v1/detections` | API Key | Submit detection |
| PATCH | `/api/v1/cameras/:id/health` | API Key | Camera online/offline |

Detection API key header: `X-Detection-Api-Key: dev-detection-key`

## Tests

```bash
cd backend && bundle exec rspec   # 74 examples
```

## Project structure

```
desk_monitor/
├── backend/           # Rails API
├── frontend/          # React admin UI
├── detection_service/ # Python YOLO detection
└── docker-compose.yml
```
