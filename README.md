# AI Office Seat Monitoring System

A web application for monitoring whether employees are sitting at their assigned desks. The system exposes APIs for an external AI detection service (Python/OpenCV/YOLO) to submit detection events.

## Tech Stack

### Backend
- Ruby 3.3 / Rails 7.1 (API mode)
- PostgreSQL
- Redis + Sidekiq
- Devise + devise-jwt (authentication)
- Pundit (authorization)
- RSpec + FactoryBot (testing)

### Frontend
- React 19 + TypeScript
- Vite
- React Router
- TanStack Query
- Tailwind CSS + shadcn-style UI components
- Axios + React Hook Form

## Prerequisites

- Ruby 3.3+
- Node.js 20+
- PostgreSQL 12+
- Redis 6+

## Setup

### 1. Clone and install dependencies

```bash
cd backend && bundle install
cd ../frontend && npm install
```

### 2. Database setup

```bash
cd backend
rails db:create db:migrate db:seed
```

Default admin credentials (from seeds):
- Email: `admin@deskmonitor.com`
- Password: `password123`

### 3. Environment variables

```bash
# backend/.env (optional)
REDIS_URL=redis://localhost:6379/0
DEVISE_JWT_SECRET_KEY=your-secret-key
CORS_ORIGINS=http://localhost:5173

# frontend/.env (optional)
VITE_API_URL=http://localhost:3000
```

## Running the Application

### Rails API server

```bash
cd backend
rails server -p 3000
```

### React frontend

```bash
cd frontend
npm run dev
```

Visit http://localhost:5173

### Sidekiq

```bash
cd backend
bundle exec sidekiq
```

## Running Tests

```bash
cd backend
bundle exec rspec
```

## Project Structure

```
desk_monitor/
├── backend/                 # Rails API
│   ├── app/
│   │   ├── controllers/
│   │   │   └── api/v1/      # Versioned API controllers
│   │   ├── models/
│   │   ├── policies/        # Pundit authorization
│   │   ├── services/        # Business logic (service objects)
│   │   └── jobs/            # Sidekiq background jobs
│   └── spec/                # RSpec tests
├── frontend/                # React SPA
│   └── src/
│       ├── components/ui/   # Reusable UI components
│       └── features/        # Feature-based modules
│           ├── auth/
│           └── dashboard/
└── docs/
    └── superpowers/plans/   # Implementation plans
```

## API Authentication

```
POST   /api/v1/auth/login    # { admin: { email, password } }
DELETE /api/v1/auth/logout   # Authorization: Bearer <token>
GET    /api/v1/auth/me       # Authorization: Bearer <token>
```

## Features (Implementation Status)

- [x] Authentication (admin login, logout, protected dashboard)
- [ ] Employees CRUD
- [ ] Cameras CRUD
- [ ] Desks CRUD
- [ ] Desk Assignment
- [ ] Detection API
- [ ] Attendance Logic
- [ ] Notifications
- [ ] Dashboard (real-time updates)
