# CloudHub — Project Context for Agents

## What This Is

CloudHub is a hosting-management platform. This directory contains the **Rust backend API**.  
The frontend agent should read `docs/API_REFERENCE.md` and `docs/FRONTEND_INTEGRATION.md` first.

## Stack

| Layer | Technology |
|-------|-----------|
| Language | Rust 2021 |
| HTTP Framework | Actix-Web 4 |
| Database | PostgreSQL 16 |
| DB Driver | SQLx 0.7 (runtime queries — no compile-time macro verification) |
| Auth | JWT (jsonwebtoken 9) + bcrypt password hashing |
| Containers | Docker + Docker Compose |

## Architecture

```
src/
├── main.rs                  # Server bootstrap, DI wiring
├── config.rs                # Config from env vars
├── errors.rs                # AppError → HTTP response mapping
├── models/                  # Data shapes (Serialize/Deserialize/FromRow)
│   ├── user.rs
│   ├── website.rs
│   ├── domain.rs
│   ├── page.rs
│   ├── ticket.rs
│   └── analytics.rs
├── repositories/            # SQL queries (sqlx runtime, not macros)
│   ├── user_repo.rs
│   ├── website_repo.rs
│   ├── domain_repo.rs
│   ├── page_repo.rs
│   └── ticket_repo.rs
├── services/                # Business logic
│   ├── auth_service.rs
│   ├── website_service.rs
│   ├── domain_service.rs
│   ├── page_service.rs
│   ├── ticket_service.rs
│   └── analytics_service.rs
└── api/
    ├── routes.rs            # All route wiring
    ├── handlers/            # HTTP request/response handlers
    └── middleware/
        └── auth.rs          # JWT middleware + claims extractor
```

## Key Design Decisions

- **Runtime sqlx queries** (not `query_as!` macros): avoids needing a live DB at compile time.
- **AppError** implements `ResponseError` — handlers return `Result<HttpResponse, AppError>` and errors serialize to JSON automatically.
- **Auth middleware** injects `Claims` into request extensions; handlers call `extract_claims(&req)` to get the current user.
- **CORS is open** (`*`) — tighten in production.
- **Analytics and Security Report** are mock implementations — real data would come from a metrics collector.

## Environment Variables

| Var | Default | Notes |
|-----|---------|-------|
| DATABASE_URL | — | Required. Postgres connection string |
| JWT_SECRET | — | Required. Long random string |
| JWT_EXPIRY_HOURS | 24 | Token lifetime |
| HOST | 0.0.0.0 | Bind address |
| PORT | 8080 | Bind port |
| RUST_LOG | debug | Log level |

## Running Locally

```bash
# Option A: Docker (recommended)
cp .env.example .env
docker compose up

# Option B: Native (needs Postgres running)
cp .env.example .env  # edit DATABASE_URL
cargo run
```

Seed admin: `admin@cloudhub.io` / `Admin@123456`

## API Base URL

`http://localhost:8080`

Full API docs: `docs/API_REFERENCE.md`  
Frontend guide: `docs/FRONTEND_INTEGRATION.md`

## Migrations

Single file: `migrations/20260609000001_initial_schema.sql`  
Tables: `users`, `websites`, `domains`, `pages`, `tickets`  
Run automatically on startup via `sqlx::migrate!`.

## Adding a New Endpoint

1. Add model fields to `src/models/`
2. Add SQL in `src/repositories/`
3. Add business logic in `src/services/`
4. Add handler in `src/api/handlers/`
5. Wire route in `src/api/routes.rs`
