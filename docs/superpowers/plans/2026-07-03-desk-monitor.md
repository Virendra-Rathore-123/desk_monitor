# AI Office Seat Monitoring — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a desk monitoring web app with Rails API + React frontend using strict TDD.

**Architecture:** Rails API backend with service objects, Pundit policies, and Sidekiq jobs. React SPA with feature-based folders, TanStack Query, and JWT auth. External AI service posts detections to `/api/v1/detections`.

**Tech Stack:** Rails 7.1, PostgreSQL, Redis, Sidekiq, Devise-JWT, Pundit, RSpec; React 19, Vite, TypeScript, Tailwind, shadcn/ui.

---

## Feature 1: Authentication ✅

- Admin model with Devise + JWT
- API endpoints: login, logout, me
- React login page + protected dashboard
- RSpec: model + request specs

## Feature 2: Employees CRUD

- Model: name, employee_id, email, department, photo (Active Storage)
- CRUD API + Pundit policy
- React list/create/edit/delete UI

## Feature 3: Cameras CRUD

- Model: name, location, rtsp_url, status
- CRUD API + frontend

## Feature 4: Desks CRUD

- Model: desk_name, camera_id, polygon_coordinates (jsonb), status
- CRUD API + frontend

## Feature 5: Desk Assignment

- One active assignment per employee
- Service object for assignment logic

## Feature 6: Detection API

- POST /api/v1/detections (no auth — external AI service)
- Store detection, update employee status, last_seen_at

## Feature 7: Attendance + Notifications

- Present/Away tracking
- Sidekiq job for away timeout (default 5 min)
- Notification model + creation service

## Feature 8: Dashboard

- Stats: total/present/away employees, cameras
- Recent notifications
- ActionCable or polling for real-time updates
