# Architecture

## High-Level Flow

```text
Flutter UI
  -> Dio API client / Supabase Auth client
  -> Express API route
  -> controller/service
  -> Supabase query
  -> PostgreSQL tables with RLS
```

## Frontend Rules

1. UI components should not hardcode backend URLs.
2. Read API base URL from runtime `API_BASE_URL`; local scripts derive it from `API_BASE_URL_WEB` or `API_BASE_URL_ANDROID`.
3. Keep API calls in service functions once the feature grows beyond a single screen.
4. Handle loading, error, empty, and success states.
5. Validate required form fields before submit.
6. Use `submission_link` in deadline create/edit/detail screens.

## Backend Rules

1. API response format must match `docs/API_CONTRACT.md`.
2. private endpoints require `Authorization: Bearer <access_token>`.
3. Validate body, params, and query values.
4. Do not trust `user_id` from the request body.
5. Derive `user_id` from the authenticated Supabase user.
6. Keep ownership checks server-side.
7. Do not add endpoints outside the contract unless the docs are updated and the task explicitly allows it.

## Database Rules

1. Schema source of truth is `docs/DATABASE_SCHEMA.md`.
2. Core tables are `profiles`, `courses`, `deadlines`, and `reminders`.
3. Enable RLS on app tables.
4. Users can only access their own data.
5. Use fake demo seed data only.

## Change Control

If a task requires changing architecture, API contract, or database schema, update the relevant docs in the same branch and call it out in the completion report.
