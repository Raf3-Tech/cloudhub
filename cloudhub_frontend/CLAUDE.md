# CloudHub Frontend

Flutter Web customer portal for the CloudHub hosting platform.

## Quick Start

```bash
# Install Flutter (if not already done)
# Flutter is at /home/raf3/flutter/bin/flutter

export PATH="$PATH:/home/raf3/flutter/bin"
cd cloudhub_frontend

flutter pub get
flutter run -d chrome
# or for web server:
flutter build web && cd build/web && python3 -m http.server 5555
```

## Backend

Backend runs on `http://localhost:8080` (Rust / Actix-Web).

```bash
cd ../cloudhub_backend
cp .env.example .env   # edit DATABASE_URL
docker-compose up -d   # starts PostgreSQL
cargo run
```

## Structure

```
lib/
├── core/
│   ├── constants/      # colors, theme, strings
│   ├── network/        # Dio client, endpoints
│   ├── router/         # GoRouter config
│   └── utils/          # responsive helpers, validators
├── features/
│   ├── auth/           # login, register, forgot password
│   ├── dashboard/      # analytics charts, stat cards
│   ├── websites/       # website table + detail
│   ├── domains/        # domain management
│   ├── cms/            # page builder + editor
│   ├── security/       # SSL, headers, vulnerability scan
│   ├── support/        # tickets + conversation thread
│   └── admin/          # admin metrics panel
└── shared/
    ├── layouts/        # MainLayout (sidebar + topbar + bottom nav)
    └── widgets/        # StatusBadge, StatCard, EmptyState, etc.
```

## Auth

- JWT stored in `SharedPreferences` (key: `auth_token`)
- Attached automatically via `_AuthInterceptor` on every request
- Session restored on app start via `loadProfile()`
- Role-based: `role == "admin"` unlocks Admin Panel

## Mock Fallback

All providers fall back to mock data on `DioException`, so the UI
works without the backend running. Remove mock fallbacks before production.

## MTL UX Bugs Fixed

See `MTL_UX_BUGS_FLAGGED.md` — 10 UX/UI issues from mtl.mw that CloudHub addresses.
