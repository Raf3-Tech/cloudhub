# CloudHub

Customer self-service portal for web hosting and domain management. Built for the MTL brand.

## What It Does

CloudHub gives customers a single dashboard to manage their websites, domains, SSL certificates, CMS pages, support tickets, and hosting analytics — replacing manual support workflows with a self-service interface.

## Stack

| Layer | Technology |
|-------|-----------|
| Backend API | Rust · Actix-Web 4 · SQLx 0.7 |
| Database | PostgreSQL 16 |
| Frontend | Flutter Web · Riverpod · GoRouter |
| Auth | JWT (RS256) + bcrypt |
| Containers | Docker · Docker Compose |

## Structure

```
cloudhub.v1/
├── cloudhub_backend/     # Rust REST API (port 8080)
│   ├── src/
│   │   ├── api/          # Handlers, routes, auth middleware
│   │   ├── services/     # Business logic
│   │   ├── repositories/ # SQL queries (SQLx runtime)
│   │   └── models/       # Shared data types
│   ├── migrations/       # PostgreSQL schema
│   ├── docs/             # API reference + frontend integration guide
│   └── docker-compose.yml
└── cloudhub_frontend/    # Flutter Web app
    └── lib/
        ├── core/         # Theme, router, network client, validators
        ├── features/     # Auth, Dashboard, Websites, Domains, CMS,
        │                 # Security, Support, Admin
        └── shared/       # Layout, widgets
```

## Modules

| Module | Backend routes | Frontend page |
|--------|---------------|---------------|
| Auth | `/auth/*` | Login · Register · Forgot Password |
| Websites | `/websites/*` | Website list + detail |
| Domains | `/domains/*` | Domain management |
| CMS | `/pages/*` | Page builder + editor |
| Security | `/security-report` | SSL · headers · vulnerability scan |
| Analytics | `/analytics` | Traffic · uptime · device stats |
| Support | `/tickets/*` | Ticket list + detail thread |
| Admin | `/admin/dashboard` | Platform metrics (admin role only) |

## Quick Start

### Option A — Docker (full stack)

```bash
cd cloudhub_backend
cp .env.example .env        # set JWT_SECRET and DATABASE_URL
docker compose up           # starts PostgreSQL + Rust API on :8080
```

Then run the frontend:

```bash
cd cloudhub_frontend
flutter pub get
flutter run -d chrome       # connects to http://localhost:8080
```

### Option B — Supabase database + local API

```bash
cd cloudhub_backend
cp .env.example .env
# set DATABASE_URL to your Supabase direct connection string
cargo run                   # API on :8080, runs migrations on startup
```

### Seed admin account

`admin@cloudhub.io` / `Admin@123456`

## API Docs

- Full endpoint reference: [`cloudhub_backend/docs/API_REFERENCE.md`](cloudhub_backend/docs/API_REFERENCE.md)
- Frontend integration map: [`cloudhub_backend/docs/FRONTEND_INTEGRATION.md`](cloudhub_backend/docs/FRONTEND_INTEGRATION.md)

## Environment Variables

| Variable | Required | Default | Notes |
|----------|----------|---------|-------|
| `DATABASE_URL` | Yes | — | PostgreSQL connection string |
| `JWT_SECRET` | Yes | — | Long random string, keep secret |
| `JWT_EXPIRY_HOURS` | No | `24` | Token lifetime |
| `HOST` | No | `0.0.0.0` | Bind address |
| `PORT` | No | `8080` | Bind port |

## Auth Flow

1. `POST /auth/register` or `POST /auth/login` → returns `{ token, user }`
2. Frontend stores token in `SharedPreferences`
3. Every subsequent request attaches `Authorization: Bearer <token>`
4. Backend middleware decodes token and injects `Claims` into request context

## Brand Colors

| Name | Hex |
|------|-----|
| Primary blue | `#0A6DB7` |
| Primary dark | `#302E77` |
| Accent yellow | `#FFF200` |
