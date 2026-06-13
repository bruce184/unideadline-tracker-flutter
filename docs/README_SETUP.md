# README SETUP - UniDeadline Tracker Flutter

## 1. Purpose

This file explains how to set up, run, verify, and demo the personal Flutter version of UniDeadline Tracker locally.

Use this file when:

- Setting up the project on a new machine.
- Preparing a local demo.
- Checking Supabase, backend, and Flutter app configuration.
- Giving an AI Agent setup context.

---

## 2. Project Summary

UniDeadline Tracker is a responsive Flutter app for students to manage courses, deadlines, submission status, weekly dashboard, reminders, and submission links.

This repository keeps the original UniDeadline Tracker backend/data direction, but replaces the original React/Vite frontend with Flutter.

MVP modules:

```text
Auth / User Account
Course Management
Deadline Management
Submission Status Tracking
Weekly Dashboard
Reminder & Priority
Search & Filter
Responsive Web App
Android demo target
Basic In-app Reminder
Submission Link Storage
```

MVP link decision:

- Store document/submission URL in `deadlines.submission_link`.
- Do not create a separate `deadline_links` table/API in MVP.

---

## 3. Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter |
| Flutter packages | go_router, flutter_riverpod, dio, supabase_flutter, intl, url_launcher |
| Backend | Node.js + Express.js |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth |
| Version control | Git + GitHub |
| Package managers | npm, Flutter pub |

Local URLs:

```text
Flutter Web: dynamic localhost port from flutter run
Backend:     http://localhost:3001/api/v1
Health:      http://localhost:3001/api/v1/health
```

Android emulator API URL:

```text
http://10.0.2.2:3001/api/v1
```

---

## 4. Prerequisites

Install:

- Node.js 18 or newer
- npm
- Git
- Flutter SDK
- Android Studio for Android demo
- Supabase account

Check versions:

```bash
node -v
npm -v
git --version
flutter --version
```

Do not run `flutter doctor` unless you specifically need to debug the local Flutter installation.

---

## 5. Clone and Branch Setup

Clone repository:

```bash
git clone git@github.com:bruce184/unideadline-tracker-flutter.git
cd unideadline-tracker-flutter
```

Use `main` as the stable/demo branch:

```bash
git checkout main
git pull origin main
```

For personal work, create a small branch per scope:

```bash
git checkout -b personal/<scope>
```

Examples:

```bash
git checkout -b personal/flutter-auth
git checkout -b personal/deadline-ui
git checkout -b personal/docs-update
```

---

## 6. Repository Structure

```text
unideadline-tracker-flutter/
+-- app/                 # Flutter app: Web, Android, iOS source
+-- server/              # Node.js + Express backend
+-- docs/                # project documents adapted from the original repo
+-- docs/agent-context/  # Short context files for AI Agents
+-- docs/implementation/ # Scope-lock rules, task template, handoff notes
+-- database/            # SQL schema and seed data notes
+-- scripts/             # Helper scripts, including Flutter run helper
+-- README.md            # project overview
+-- package.json         # Root scripts
```

Docs:

| File | Purpose |
|---|---|
| `docs/README_SETUP.md` | Local setup and demo guide |
| `docs/API_CONTRACT.md` | API source of truth |
| `docs/DATABASE_SCHEMA.md` | Supabase schema/RLS source of truth |
| `docs/CODING_GUIDELINES.md` | Code, Git, security, and docs sync rules |
| `docs/DEV_WORKFLOW.md` | Personal task workflow and AI Agent usage |
| `docs/implementation/02_task_template.md` | Task prompt template for personal/Agent work |

---

## 7. Install Dependencies

Install backend dependencies:

```bash
npm install --prefix server
```

Install Flutter dependencies:

```bash
flutter pub get --directory app
```

Do not commit `node_modules/`, `.dart_tool/`, `build/`, or local environment files.

---

## 8. Environment Setup

Create:

```text
app/.env
server/.env
```

Do not commit real `.env` files.

Flutter `app/.env`:

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_supabase_anon_key
API_BASE_URL_WEB=http://localhost:3001/api/v1
API_BASE_URL_ANDROID=http://10.0.2.2:3001/api/v1
```

Backend `server/.env`:

```env
PORT=3001
NODE_ENV=development
CLIENT_ORIGIN=*
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key
```

Security:

- `SUPABASE_SERVICE_ROLE_KEY` stays server-side only.
- Never put service role key in `app/.env`.
- Flutter uses only `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and API base URLs.

---

## 9. Supabase Setup

Create Supabase project.

Recommended security options:

```text
[x] Enable Data API
[ ] Automatically expose new tables
[x] Enable automatic RLS
```

Collect:

```text
Project URL
Anon public key
Service role key
```

Use public values in `app/.env` and server-only values in `server/.env`.

---

## 10. Database Setup

Run:

```text
database/schema.sql
```

in the Supabase SQL Editor.

MVP tables:

```text
profiles
courses
deadlines
reminders
```

Do not create in MVP:

```text
deadline_links
file_uploads
projects
project_members
group_tasks
```

---

## 11. Seed Data

Recommended demo data:

| Data | Minimum |
|---|---:|
| Demo account | 1 |
| Courses | 5 |
| Deadlines | 20 |
| Pending reminders | 6 |
| Deadlines with `submission_link` | 8 |

Seed data should include:

- Due today
- Due this week
- Due next week
- Overdue
- Submitted
- High, Medium, Low Priority
- With and without `submission_link`

Use fake demo data only.

---

## 12. Run project Locally

Terminal 1, run backend:

```bash
npm run dev:server
```

Terminal 2, run Flutter Web:

```bash
npm run flutter:web
```

Run Android emulator:

```bash
npm run flutter:android
```

Build Flutter Web:

```bash
flutter build web --directory app
```

Analyze Flutter:

```bash
cd app
flutter analyze
```

---

## 13. Verify Local Setup

Backend health:

```text
http://localhost:3001/api/v1/health
```

Expected:

```json
{
  "ok": true,
  "data": {
    "service": "server",
    "status": "running",
    "timestamp": "2026-06-10T08:00:00.000Z"
  },
  "message": "UniDeadline Tracker API is running"
}
```

Flutter:

- App loads without blank screen.
- Browser console has no blocking runtime error.
- API calls use `API_BASE_URL_WEB` for Web.
- Android emulator calls use `API_BASE_URL_ANDROID`.

Supabase:

- Auth project exists.
- Required tables exist.
- RLS is enabled.
- Demo account/data exists when seed is prepared.

---

## 14. Local Demo Checklist

```text
[ ] Backend runs at http://localhost:3001
[ ] Health endpoint works
[ ] Flutter Web runs
[ ] Android emulator run works when needed
[ ] Supabase Auth works
[ ] Demo account can log in
[ ] Courses are visible
[ ] Deadlines are visible
[ ] Weekly dashboard has useful data
[ ] Status update works
[ ] Search/filter works
[ ] Reminder UI/data is visible
[ ] Deadline submission link is visible/clickable when present
[ ] Mobile width is usable
```

Recommended demo flow:

```text
1. Login with demo account
2. View weekly dashboard
3. Create course
4. Create deadline
5. Add or edit submission_link
6. Update status
7. Filter/search deadlines
8. Show reminder data
9. Open submission link
10. Show responsive layout
```

---

## 15. Common problems

### Flutter dependencies fail

Check:

```bash
flutter --version
flutter pub get --directory app
```

### Backend port already in use

Change `PORT` in `server/.env` or stop the process using port `3001`.

If backend port changes, update:

```text
app/.env
```

### Flutter Web cannot call backend

Check:

- Backend is running.
- `API_BASE_URL_WEB` is correct.
- `CLIENT_ORIGIN=*` is set for local dev or the current Flutter Web origin is allowed.
- Backend route matches `docs/API_CONTRACT.md`.

### Android emulator cannot call backend

Use:

```env
API_BASE_URL_ANDROID=http://10.0.2.2:3001/api/v1
```

### Supabase auth fails

Check:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- Auth provider settings
- Email confirmation settings for demo accounts

### Database request returns no data

Check:

- Tables exist.
- Seed data exists.
- RLS policies allow current user.
- Rows belong to logged-in user.

---

## 16. Personal Baseline Checklist

```text
[ ] Root package scripts work
[ ] app/ runs with Flutter Web
[ ] app/ runs on Android emulator when needed
[ ] server/ runs with Express
[ ] app/.env.example and server/.env.example have required placeholders
[ ] app/.env and server/.env are documented but not committed
[ ] docs/ contains required project docs
[ ] database/schema.sql matches DATABASE_SCHEMA.md
[ ] Backend health endpoint matches API_CONTRACT.md
[ ] main branch is ready
```

---

## 17. Security Rules

Never commit:

- `.env`
- API keys
- Supabase service role key
- Passwords
- Personal tokens
- Real user data
- private credentials

Before commit:

```bash
git status
git diff --cached
```
