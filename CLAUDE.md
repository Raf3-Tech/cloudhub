# CloudHub — Agent Entry Point

This is the monorepo root. Two sub-projects:

| Directory | What it is | Agent context |
|-----------|-----------|---------------|
| `cloudhub_backend/` | Rust/Actix-Web REST API | Read `cloudhub_backend/CLAUDE.md` first |
| `cloudhub_frontend/` | Flutter Web customer portal | Read `cloudhub_frontend/CLAUDE.md` first |

## Start Here

- **Working on the API?** → `cloudhub_backend/CLAUDE.md`
- **Working on the UI?** → `cloudhub_frontend/CLAUDE.md` + `cloudhub_backend/docs/FRONTEND_INTEGRATION.md`
- **Adding a feature end-to-end?** → Read both CLAUDE.md files, then `cloudhub_backend/docs/API_REFERENCE.md`

## Key Facts

- Backend runs on `http://localhost:8080`
- Frontend connects to backend via `lib/core/network/api_endpoints.dart` (change `baseUrl` for production)
- All frontend providers fall back to mock data on `DioException` — remove before production deploy
- JWT stored in `SharedPreferences` under key `auth_token`
- Admin seed: `admin@cloudhub.io` / `Admin@123456`
- CORS is open (`*`) — restrict to your frontend domain before production
