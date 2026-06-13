# DEV WORKFLOW - UniDeadline Tracker Flutter

## 1. Purpose

This file is the main workflow guide for personal development and AI Agent work on UniDeadline Tracker Flutter.

It explains how to:

- Read the right documents
- Define a task clearly
- Implement within MVP scope
- Verify locally
- Report completion
- Avoid scope drift

---

## 2. Project Context

| Item | Value |
|---|---|
| Project name | UniDeadline Tracker |
| Product type | Flutter app with responsive Web demo and Android demo target |
| Main users | University students |
| Main goal | Manage courses, deadlines, status, weekly dashboard, reminders, and submission links |
| Demo strategy | Local demo required; online deploy optional |
| Stable branch | `main` |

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
Android Demo
Basic In-app Reminder
Submission Link Storage
```

---

## 3. Required Docs

| File | Purpose |
|---|---|
| `docs/README_SETUP.md` | Local setup, Supabase setup, env, run commands, troubleshooting |
| `docs/API_CONTRACT.md` | API source of truth |
| `docs/DATABASE_SCHEMA.md` | Database schema and RLS source of truth |
| `docs/CODING_GUIDELINES.md` | Code, branch, commit, security rules |
| `docs/implementation/02_task_template.md` | Copy/paste task template for personal or Agent tasks |
| `docs/implementation/handoff/issues_backlog.md` | Out-of-scope issues found during work |

Reading order:

| Task type | Required reading |
|---|---|
| Any task | This file, `README_SETUP.md`, and the relevant task description |
| Setup/local run | `README_SETUP.md`, `CODING_GUIDELINES.md` |
| Flutter UI | `agent-context/06-ui-design.md`, `API_CONTRACT.md`, `CODING_GUIDELINES.md` |
| Backend/API | `agent-context/05-data-api-contract.md`, `API_CONTRACT.md`, `DATABASE_SCHEMA.md` |
| Database/Supabase | `agent-context/07-security-supabase.md`, `DATABASE_SCHEMA.md`, `README_SETUP.md` |
| Demo/QA | `README_SETUP.md`, `API_CONTRACT.md` |
| AI Agent task | This file and `implementation/02_task_template.md` |

---

## 4. Task Input

Each task should have at least:

```text
Task:
Goal:
Allowed files/area:
Acceptance criteria:
Verification required:
Notes/constraints:
```

Status values:

```text
Not started
In Progress
Done
Blocked
```

Priority values:

```text
Must
Should
Could
```

---

## 5. Standard Development Flow

1. Define the task and allowed scope.
2. Read the relevant docs.
3. Check current file state.
4. Implement only the assigned scope.
5. Run relevant local verification.
6. Update docs if API/schema/setup/workflow changed.
7. Report changed files, verification, assumptions, and blockers.

Optional branch flow:

```bash
git checkout main
git pull origin main
git checkout -b personal/<scope>
```

After implementation:

```bash
git status
git add .
git commit -m "feat(scope): short description"
```

---

## 6. Local Run Commands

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

Analyze Flutter:

```bash
cd app
flutter analyze
```

Backend syntax check:

```bash
node --check server/src/index.js
```

Local URLs:

```text
Flutter Web: dynamic localhost port from flutter run
Backend:     http://localhost:3001/api/v1
Health:      http://localhost:3001/api/v1/health
```

---

## 7. MVP Scope Control

Allowed MVP:

```text
Auth / User Account
Course Management
Deadline Management
Submission Status Tracking
Weekly Dashboard
Reminder & Priority
Search & Filter
Responsive Web App
Android Demo
Basic In-app Reminder
Submission Link Storage
```

Could-have if core MVP is stable:

```text
Email Reminder
Import PoC
Rule-based Priority Suggestion
Dark Mode
```

Out of scope unless approved:

```text
Group collaboration
File upload storage API
Multiple links / deadline_links table
Full LMS/Outlook production integration
Long-term AI risk prediction
Advanced admin analytics
```

MVP link decision:

```text
Use deadlines.submission_link.
Do not create deadline_links in MVP.
```

---

## 8. Agent Scope Lock

Every AI Agent task must include:

```text
Assigned task:
Allowed files/area:
Expected output:
Acceptance criteria:
Required docs:
Verification required:
```

Agent must not:

- Add unrelated features.
- Add screens/endpoints/tables/packages outside the assigned task.
- Change API/schema silently.
- Modify unrelated files.
- Commit secrets.
- Delete user work without confirmation.
- Fix out-of-scope issues silently.

If the Agent finds an issue outside the assigned task, it must report the issue or add it to:

```text
docs/implementation/handoff/issues_backlog.md
```

---

## 9. Backend/API Task Workflow

Backend tasks usually include:

```text
Route
Validation
Supabase query
Auth/ownership check
Standard response format
Error handling
Manual API test notes
```

Rules:

1. protect private endpoints.
2. Validate request body and query params.
3. Never trust `user_id` from request body.
4. Set `user_id` from authenticated user.
5. Ensure users access only their own data.
6. Return response format from `API_CONTRACT.md`.
7. Keep database usage aligned with `DATABASE_SCHEMA.md`.
8. Use `deadlines.submission_link` for document/submission URL.
9. Do not add separate link/upload endpoints in MVP.

Minimum verification:

```text
1. Valid request succeeds.
2. Missing token returns 401.
3. Invalid body returns 400.
4. Missing/inaccessible resource returns 404.
5. Response shape matches API contract.
```

---

## 10. Flutter/UI Task Workflow

Flutter tasks usually include:

```text
Screen/widget
Form state
Validation
API service call
Loading state
Error state
Empty state
Responsive layout
Manual UI test notes
```

Rules:

1. Keep UI simple and demo-friendly.
2. Validate required fields before submit.
3. Show validation and API error messages.
4. Use `UniApi` service methods for API calls.
5. Read local run env from `app/.env` through `scripts/flutter_run.ps1`.
6. Use deadline `submission_link` in deadline form/detail/list.
7. Do not add unrelated screens.

Minimum verification:

```text
1. Page renders.
2. Main action works.
3. Required validation appears.
4. Loading/error/empty states are handled.
5. Laptop and mobile widths are usable.
```

---

## 11. Database/Supabase Workflow

Database tasks usually include:

```text
database/schema.sql
database/seed.sql
RLS policy notes
Seed data notes
Backend impact notes
```

Rules:

1. Follow `DATABASE_SCHEMA.md`.
2. Core MVP tables are `profiles`, `courses`, `deadlines`, `reminders`.
3. Use `deadlines.submission_link`.
4. Enable RLS.
5. Use fake demo data only.
6. Do not commit real Supabase keys.

Minimum verification:

```text
1. Tables can be created.
2. Constraints exist.
3. RLS policies exist.
4. Seed data uses valid enum values.
5. Backend can query required data.
```

---

## 12. QA / Testing Workflow

Required coverage:

| Area | Minimum test |
|---|---|
| Auth | Login/session behavior |
| Course | Create, list, update, blocked delete if deadlines exist |
| Deadline | Create, list, detail, update, delete |
| Status | Not Started, In Progress, Submitted, Overdue |
| Dashboard | Weekly list and summary counts |
| Reminder | Enable/disable in-app reminders |
| Search/filter | Course/status/priority/date/search filters |
| Submission link | Add/edit/open `submission_link` in deadline |
| Responsive UI | Laptop and mobile browser |

---

## 13. Documentation Workflow

Update docs when:

| Change | Required update |
|---|---|
| Endpoint, request, response, validation, error | `API_CONTRACT.md` |
| Table, field, index, trigger, RLS, seed requirement | `DATABASE_SCHEMA.md` |
| Install/run/env/Supabase setup | `README_SETUP.md` |
| Branch/commit/coding workflow | `CODING_GUIDELINES.md` or this file |
| Agent instructions or scope lock | `docs/agent-context/` |

---

## 14. AI Agent prompt

Use the full template in:

```text
docs/implementation/02_task_template.md
```

Minimal prompt:

```text
Read docs/DEV_WORKFLOW.md first.
Complete only this assigned task:

<paste task>

Follow docs/API_CONTRACT.md if the task touches API.
Follow docs/DATABASE_SCHEMA.md if the task touches database.
Do not add features outside MVP.
Report changed files, tests, assumptions, blockers, and out-of-scope issues.
```

---

## 15. Required Completion Report

After finishing a task, report:

```text
Summary:
Files changed:
Implementation notes:
How to run:
How to test:
Docs updated:
Assumptions:
Blockers:
Out-of-scope issues found:
```

---

## 16. Definition of Done

A task is done only when:

1. Assigned requirement is completed.
2. Change stays inside MVP scope.
3. Relevant verification is done or blocker is documented.
4. API/schema/setup docs are updated if needed.
5. No secret/private data is committed.
