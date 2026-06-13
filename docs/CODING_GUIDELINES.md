# CODING GUIDELINES - UniDeadline Tracker Flutter

## 1. Purpose

This document defines coding, Git, security, and AI-assisted development rules for the personal Flutter version of UniDeadline Tracker.

Use it together with:

- `docs/README_SETUP.md`
- `docs/API_CONTRACT.md`
- `docs/DATABASE_SCHEMA.md`
- `docs/DEV_WORKFLOW.md`
- `docs/agent-context/00-index.md`

---

## 2. Project Principles

| Principle | Rule |
|---|---|
| MVP first | Implement MVP tasks only |
| Original repo continuity | Keep backend/data/docs direction aligned with the original repo unless a Flutter migration requires change |
| Flutter frontend | Put app UI/source under `app/` |
| Contract first | API behavior follows `docs/API_CONTRACT.md` |
| Schema first | Database work follows `docs/DATABASE_SCHEMA.md` |
| Local demo first | Keep backend + Flutter Web demo runnable locally |
| Secure by default | Do not expose `.env`, keys, passwords, or service role key |
| Scope lock | Do not fix unrelated issues silently |

---

## 3. Branch Strategy

The project uses a simple personal branch model:

| Branch pattern | Purpose |
|---|---|
| `main` | Stable/demo branch |
| `personal/<scope>` | Personal feature/fix branch |
| `fix/<bug-name>` | Bug fix branch |
| `docs/<topic>` | Documentation branch |
| `chore/<topic>` | Setup/config/maintenance branch |

Recommended flow:

```bash
git checkout main
git pull origin main
git checkout -b personal/<scope>
```

Examples:

```bash
git checkout -b personal/flutter-auth
git checkout -b personal/deadline-ui
git checkout -b docs/flutterize-baseline
```

---

## 4. Commit Rules

Use Conventional Commit format:

```text
<type>(<scope>): <short description>
```

Examples:

```bash
git commit -m "feat(auth): add login page"
git commit -m "feat(deadline): add deadline CRUD API"
git commit -m "fix(course): validate missing course name"
git commit -m "docs(setup): update Flutter run instructions"
```

Allowed types:

```text
feat
fix
docs
style
refactor
test
chore
```

Common scopes:

```text
setup
auth
course
deadline
status
dashboard
reminder
search
api
db
app
server
ui
docs
demo
```

---

## 5. Before Push Checklist

Before pushing:

1. Run the part you changed locally.
2. Confirm `.env` and secrets are not staged.
3. Confirm API changes are reflected in `docs/API_CONTRACT.md`.
4. Confirm schema changes are reflected in `docs/DATABASE_SCHEMA.md`.
5. Confirm setup changes are reflected in `docs/README_SETUP.md`.
6. Record out-of-scope issues instead of fixing them silently.

Useful commands:

```bash
git status
npm run dev:server
npm run flutter:web
flutter build web --directory app
cd app && flutter analyze
```

---

## 6. Flutter Style

Project frontend language:

```text
Dart / Flutter
```

Rules:

1. Use small widgets with focused responsibility.
2. Keep app source under `app/lib/`.
3. Use `go_router` for navigation.
4. Use `flutter_riverpod` providers for shared clients/state.
5. Use `dio` service methods for backend API calls.
6. Use `supabase_flutter` for auth session handling.
7. Show loading, empty, error, and success states.
8. Validate required fields before submit.
9. Disable submit buttons while requests are running.
10. Keep UI responsive for Web and Android demo.

Naming:

| Item | Convention | Example |
|---|---|---|
| Flutter widget | PascalCase | `DeadlineList` |
| provider | camelCase ending with provider | `apiProvider` |
| Service class | PascalCase | `UniApi` |
| Utility function | camelCase | `formatDueDate()` |
| Constant | lowerCamelCase or UPPER_SNAKE_CASE for env-style names | `defaultPageSize` |
| Database field | snake_case | `submission_link` |

Expected Flutter structure:

```text
app/lib/
+-- core/
+-- features/
+-- main.dart
```

---

## 7. Backend Guidelines

Backend stack:

- Node.js
- Express.js
- Supabase

Expected structure when needed:

```text
server/src/
+-- config/
+-- routes/
+-- controllers/
+-- services/
+-- middleware/
+-- utils/
+-- index.js
```

Rules:

1. protect private endpoints with auth middleware.
2. Validate request body and query params.
3. Never trust `user_id` from request body.
4. Set `user_id` from authenticated Supabase user.
5. Enforce ownership for courses, deadlines, reminders.
6. Return response shapes from `docs/API_CONTRACT.md`.
7. Use stable error codes from `docs/API_CONTRACT.md`.
8. Do not add separate link/upload endpoints in MVP.

---

## 8. Database and Supabase Rules

Database source of truth:

```text
docs/DATABASE_SCHEMA.md
```

Rules:

1. Use Supabase PostgreSQL.
2. Use Supabase Auth.
3. Core MVP tables: `profiles`, `courses`, `deadlines`, `reminders`.
4. Store document/submission URL in `deadlines.submission_link`.
5. Use RLS for app tables.
6. Do not commit Supabase service role key.
7. Do not use real private student data in seed/demo data.

---

## 9. Environment and Security Rules

Never commit:

- `.env`
- API keys
- Supabase service role key
- Passwords
- Personal tokens
- Real user data
- private credentials

Allowed to commit:

- `.env.example`
- Fake placeholder values
- Public setup instructions
- Fake demo seed data

Flutter may use:

```text
SUPABASE_URL
SUPABASE_ANON_KEY
API_BASE_URL_WEB
API_BASE_URL_ANDROID
```

Server may use:

```text
SUPABASE_URL
SUPABASE_ANON_KEY
SUPABASE_SERVICE_ROLE_KEY
```

`SUPABASE_SERVICE_ROLE_KEY` must never appear in `app/`.

---

## 10. Local Verification

Install dependencies:

```bash
npm install --prefix server
flutter pub get --directory app
```

Run backend:

```bash
npm run dev:server
```

Run Flutter Web:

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

Health check:

```text
http://localhost:3001/api/v1/health
```

---

## 11. MVP Boundary

Do not implement unless approved:

- Group collaboration
- Group task assignment
- File upload storage API
- Multiple deadline links or `deadline_links` table/API
- Email reminder production sending
- Full LMS/Outlook production integration
- Long-term AI risk prediction
- Advanced admin analytics

Flutter source can target Android and iOS, but the primary demo targets are Flutter Web and Android. Real iOS builds require macOS and Xcode.

---

## 12. AI Agent Rules

When using an AI Agent:

1. provide the concrete task and allowed files/area.
2. Ask the Agent to read `docs/DEV_WORKFLOW.md`.
3. provide API/schema/setup docs when relevant.
4. Ask the Agent to implement only the assigned task.
5. Require a final report with changed files, run steps, test steps, docs updated, assumptions, blockers, and out-of-scope issues.

Agent must not:

- Add unrelated features, screens, endpoints, tables, packages, or architecture changes.
- Change API/schema silently.
- Modify unrelated files just because it sees an issue.
- Commit secrets or real data.
- Delete user work without confirmation.

If the Agent finds an issue outside the assigned task, record it in:

```text
docs/implementation/handoff/issues_backlog.md
```

---

## 13. Definition of Done

A task is done when:

1. The assigned requirement is completed.
2. The change stays within MVP scope.
3. Relevant verification was run or blocker is documented.
4. API/schema/setup docs are updated if needed.
5. No secret/private data is committed.
