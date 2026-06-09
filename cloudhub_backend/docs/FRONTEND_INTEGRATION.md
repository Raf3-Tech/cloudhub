# CloudHub — Frontend Integration Guide

This document is the primary reference for the frontend agent building the CloudHub UI.

## Architecture Overview

```
Browser → Actix-Web REST API (port 8080) → PostgreSQL (port 5432)
```

The backend is stateless — all auth is JWT in the `Authorization: Bearer <token>` header.  
No cookies, no sessions.

---

## Authentication Flow

1. Call `POST /auth/register` or `POST /auth/login`
2. Store the returned `token` (localStorage or memory)
3. Attach to every subsequent request: `Authorization: Bearer <token>`
4. Token expires after 24 hours (configurable)
5. On 401, redirect to login

---

## Role-Based UI

Inspect `user.role` from the auth response:

| Role | Can access |
|------|-----------|
| `customer` | All own resources (websites, domains, pages, tickets, analytics) |
| `admin` | Everything + `GET /admin/dashboard` |

Show/hide admin menu items based on `user.role === "admin"`.

---

## Page-by-Page Backend Calls

### Dashboard Page
- `GET /admin/dashboard` — admin aggregate metrics
- `GET /analytics?website_id=all` — traffic/uptime overview
- `GET /websites` — website list for quick-status cards

### Websites Page
- `GET /websites` → list
- `POST /websites` → create
- `PUT /websites/{id}` → toggle status, SSL, rename domain
- `DELETE /websites/{id}` → confirm then delete

### Domains Page
- `GET /domains` → list with expiry dates (highlight < 30 days)
- `POST /domains` → register
- `PUT /domains/{id}` → update dns_status / renewal date
- `DELETE /domains/{id}`

### CMS / Pages
- `GET /pages` → list (filter by website_id on frontend)
- `POST /pages` → requires `website_id` (let user pick from their websites)
- `PUT /pages/{id}` → rich-text editor saves to `content`
- `DELETE /pages/{id}`
- `published: true` = live, `false` = draft

### Support Tickets
- `GET /tickets` → list, grouped by status
- `POST /tickets` → subject + description + priority
- `GET /tickets/{id}` → detail view
- `PUT /tickets/{id}` → update status (customer closes, admin resolves)

### Analytics Page
- `GET /analytics?website_id={id}` per website
- Charts: traffic over time, visitor pie, device donut, uptime badge

### Security Page
- `GET /security-report?website_id={id}`
- Render `header_analysis` as a checklist
- Display `vulnerability_score.grade` as a letter-grade badge (A+/A/B/C/F)

---

## Request/Response Conventions

- **Content-Type:** `application/json` on all POST/PUT
- **Dates:** ISO 8601 (`2026-06-09T12:00:00Z`) — use `new Date()` to format
- **expiration_date** in domains: `YYYY-MM-DD` plain date string
- **IDs:** UUID v4 strings — never integers
- **Delete success:** `204 No Content` (no body)
- **Create success:** `201 Created` with the new object
- **Update/Get success:** `200 OK` with the object

---

## Error Handling Pattern

```typescript
interface ApiError {
  error: "unauthorized" | "forbidden" | "not_found" | "bad_request" | "internal_error";
  message: string;
}
```

Recommended handling:
- `401` → clear token, redirect to `/login`
- `403` → show "Access denied" toast
- `400` → display `message` inline on the form
- `404` → show empty state
- `500` → show generic error banner

---

## Status Badge Colors

### Website Status
| status | color |
|--------|-------|
| active | green |
| pending | yellow |
| inactive | gray |
| suspended | red |

### DNS Status
| dns_status | color |
|-----------|-------|
| active | green |
| pending | yellow |
| failed | red |
| expired | orange |

### Ticket Status
| status | color |
|--------|-------|
| open | blue |
| in_progress | yellow |
| resolved | green |
| closed | gray |

### Ticket Priority
| priority | color |
|----------|-------|
| low | gray |
| medium | blue |
| high | orange |
| critical | red |

---

## Dev Setup

```bash
# Copy env
cp .env.example .env

# Start PostgreSQL + API
docker compose up

# API available at http://localhost:8080
# Seed admin: admin@cloudhub.io / Admin@123456
```

CORS is open (`*`) in development. Restrict in production.

---

## Recommended Frontend Stack

The backend imposes no frontend constraints. Suggested:
- **React + TypeScript** (Vite)
- **TanStack Query** for data fetching / cache
- **Tailwind CSS** + shadcn/ui for components
- **Recharts** or **Chart.js** for analytics visualizations
- **React Hook Form + Zod** for form validation (mirrors backend validation)

---

## Slug Validation (CMS)

The backend enforces: `^[a-z0-9]+(?:-[a-z0-9]+)*$`

Frontend helper:
```typescript
const toSlug = (title: string) =>
  title.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
```
