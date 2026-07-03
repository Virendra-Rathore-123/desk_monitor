# AI Office Seat Monitoring System

A web application for monitoring whether employees are sitting at their assigned desks. Exposes APIs for an external AI detection service (Python/OpenCV/YOLO) to submit detection events.

## Tech Stack

**Backend:** Ruby 3.3, Rails 7.1 (API), PostgreSQL, Redis, Sidekiq, Devise-JWT, Pundit, RSpec

**Frontend:** React 19, TypeScript, Vite, TanStack Query, Tailwind CSS, ActionCable

## Setup

```bash
# Backend
cd backend && bundle install
rails db:create db:migrate db:seed

# Frontend
cd frontend && npm install
```

**Default admin:** `admin@deskmonitor.com` / `password123`

## Running

```bash
# Terminal 1 - Rails API
cd backend && rails server -p 3000

# Terminal 2 - Sidekiq
cd backend && bundle exec sidekiq

# Terminal 3 - React
cd frontend && npm run dev

# Terminal 4 - Attendance checker (every minute via cron)
cd backend && bundle exec rake attendance:check_away
```

## Tests

```bash
cd backend && bundle exec rspec
```

## API Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/api/v1/auth/login` | No | Admin login |
| DELETE | `/api/v1/auth/logout` | JWT | Logout |
| GET | `/api/v1/dashboard` | JWT | Dashboard stats |
| CRUD | `/api/v1/employees` | JWT | Employee management |
| CRUD | `/api/v1/cameras` | JWT | Camera management |
| CRUD | `/api/v1/desks` | JWT | Desk management |
| POST | `/api/v1/desk_assignments` | JWT | Assign employee to desk |
| POST | `/api/v1/detections` | No | AI detection events |

### Detection API (external AI service)

```bash
curl -X POST http://localhost:3000/api/v1/detections \
  -H "Content-Type: application/json" \
  -d '{
    "employee_id": 1,
    "camera_id": 1,
    "desk_id": 1,
    "status": "present",
    "confidence": 0.95,
    "detected_at": "2026-07-03T10:30:00Z"
  }'
```

## Features

- [x] Authentication (JWT)
- [x] Employees CRUD with photo upload
- [x] Cameras CRUD
- [x] Desks CRUD with polygon coordinates
- [x] Desk assignment (one active per employee)
- [x] Detection API
- [x] Attendance tracking (present/away)
- [x] Notifications (away timeout, default 5 min)
- [x] Dashboard with real-time updates (ActionCable + polling)

## Project Structure

```
desk_monitor/
├── backend/
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   ├── models/
│   │   ├── policies/
│   │   ├── services/
│   │   └── jobs/attendance/
│   └── spec/
└── frontend/src/features/
    ├── auth/
    ├── dashboard/
    ├── employees/
    ├── cameras/
    └── desks/
```
