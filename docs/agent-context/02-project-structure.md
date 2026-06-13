# project Structure

## Repository Layout

```text
unideadline-tracker-flutter/
+-- app/                 # Flutter app: Web, Android, iOS source
+-- server/              # Node.js + Express backend
+-- docs/                # project docs for the project owner and AI Agents
+-- docs/agent-context/  # Short agent-readable context files
+-- docs/implementation/ # Scope-lock rules, task template, handoff notes
+-- database/            # SQL schema, seed data, ERD notes
+-- scripts/             # Optional helper scripts
+-- README.md            # project overview
+-- package.json         # Root scripts
```

## Frontend Placement

Use `app/lib/` for Flutter code.

Suggested structure as the MVP grows:

```text
app/lib/
+-- core/            # Env, API client, models, providers, router
+-- features/        # Feature screens and widgets
+-- main.dart        # App bootstrap
```

## Backend Placement

Use `server/src/` for Express code.

Suggested structure as the API grows:

```text
server/src/
+-- index.js         # App bootstrap
+-- routes/          # Route registration
+-- controllers/     # Request handlers
+-- services/        # Business logic
+-- repositories/    # Supabase data access
+-- middleware/      # Auth, validation, errors
+-- utils/           # Pure helper functions
```

## Database Placement

Use `database/` for SQL files:

```text
database/
+-- schema.sql       # Tables, constraints, indexes, RLS
+-- seed.sql         # Fake demo data only
+-- README.md        # Optional database notes
```

## File Placement Rule

Before creating a new file, identify:

1. Which app layer it belongs to: frontend, backend, database, docs, script.
2. Which feature it belongs to: auth, courses, deadlines, dashboard, reminders, search/filter.
3. Whether an existing file already covers the same responsibility.
