# UniDeadline Tracker

Personal deadline tracker for university coursework.

This repository is the Flutter version of the project:

- `app/` - Flutter app for Web, Android, and iOS source.
- `server/` - Node.js + Express API.
- `database/` - Supabase PostgreSQL schema.
- `docs/` - Personal project technical docs.

## Tech Stack

| Layer | Choice |
|---|---|
| Frontend | Flutter |
| Routing/state/API | `go_router`, `flutter_riverpod`, `dio` |
| Auth | Supabase Auth in Flutter |
| Backend | Node.js + Express |
| Database | Supabase PostgreSQL |
| Main demo targets | Web and Android |
| iOS | Source is supported by Flutter; real iOS builds need macOS + Xcode |

## Security Boundary

Flutter only receives:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `API_BASE_URL`

`SUPABASE_SERVICE_ROLE_KEY` must stay only in `server/.env`.

## Local Setup

1. Copy env files:

```bash
cp app/.env.example app/.env
cp server/.env.example server/.env
```

2. Fill `app/.env` with public Supabase values and API base URL.

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-public-anon-key
API_BASE_URL_WEB=http://localhost:3001/api/v1
API_BASE_URL_ANDROID=http://10.0.2.2:3001/api/v1
```

3. Fill `server/.env` with server values, including `SUPABASE_SERVICE_ROLE_KEY`.

4. Install backend dependencies:

```bash
npm install --prefix server
```

5. Start backend:

```bash
npm run dev:server
```

6. Run Flutter with the local env helper:

```bash
npm run flutter:web
```

For Android emulator, run:

```bash
npm run flutter:android
```

The Flutter helper selects `API_BASE_URL_WEB` for Web and `API_BASE_URL_ANDROID` for Android.

## Flutter Native Scaffold Note

The Flutter CLI scaffold command timed out in this Codex session. If `app/android`, `app/ios`, or `app/web` are missing locally, run this yourself:

```bash
cd app
flutter create --platforms=android,ios,web --project-name uni_deadline_tracker --no-pub .
```

After that, keep the existing `lib/`, `pubspec.yaml`, and `.env.example` files from this repo.

## MVP Scope

- Login/Register
- Weekly dashboard
- Course management
- Deadline management
- Deadline status and priority
- Search/filter
- Basic in-app reminders
- Submission link
- Profile/logout

Out of scope: group collaboration, file upload, real email reminders, AI scheduling, admin analytics.
