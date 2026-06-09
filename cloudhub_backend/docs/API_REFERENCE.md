# CloudHub API Reference

**Base URL:** `http://localhost:8080`  
**Auth:** Bearer token in `Authorization` header for all protected routes.

---

## Health Check

```
GET /health
→ 200 { "status": "ok" }
```

---

## Authentication

### Register
```
POST /auth/register
Body: { "email": string, "password": string (min 8), "full_name": string }
→ 201 { "token": string, "user": UserProfile }
```

### Login
```
POST /auth/login
Body: { "email": string, "password": string }
→ 200 { "token": string, "user": UserProfile }
```

### Forgot Password
```
POST /auth/forgot-password
Body: { "email": string }
→ 200 { "message": string }
```

### Get Profile  *(auth required)*
```
GET /auth/profile
→ 200 UserProfile
```

**UserProfile shape:**
```json
{
  "id": "uuid",
  "email": "string",
  "full_name": "string",
  "role": "admin | customer",
  "is_active": true,
  "created_at": "ISO8601"
}
```

---

## Websites  *(auth required)*

| Method | Path | Description |
|--------|------|-------------|
| GET | /websites | List user's websites |
| POST | /websites | Create website |
| GET | /websites/{id} | Get single website |
| PUT | /websites/{id} | Update website |
| DELETE | /websites/{id} | Delete website → 204 |

**Website shape:**
```json
{
  "id": "uuid",
  "user_id": "uuid",
  "name": "string",
  "domain": "string",
  "status": "active | inactive | suspended | pending",
  "ssl_enabled": false,
  "created_at": "ISO8601",
  "updated_at": "ISO8601"
}
```

**Create body:** `{ "name": string, "domain": string, "ssl_enabled"?: boolean }`  
**Update body:** any subset of `{ name, domain, status, ssl_enabled }`

---

## Domains  *(auth required)*

| Method | Path | Description |
|--------|------|-------------|
| GET | /domains | List user's domains |
| POST | /domains | Register domain |
| PUT | /domains/{id} | Update domain |
| DELETE | /domains/{id} | Delete domain → 204 |

**Domain shape:**
```json
{
  "id": "uuid",
  "user_id": "uuid",
  "name": "string",
  "expiration_date": "YYYY-MM-DD",
  "dns_status": "active | pending | failed | expired",
  "created_at": "ISO8601",
  "updated_at": "ISO8601"
}
```

**Create body:** `{ "name": string, "expiration_date": "YYYY-MM-DD", "dns_status"?: string }`

---

## CMS Pages  *(auth required)*

| Method | Path | Description |
|--------|------|-------------|
| GET | /pages | List all pages across user's websites |
| POST | /pages | Create page |
| GET | /pages/{id} | Get single page |
| PUT | /pages/{id} | Update page |
| DELETE | /pages/{id} | Delete page → 204 |

**Page shape:**
```json
{
  "id": "uuid",
  "website_id": "uuid",
  "title": "string",
  "slug": "kebab-case-string",
  "content": "string (HTML/Markdown)",
  "published": false,
  "created_at": "ISO8601",
  "updated_at": "ISO8601"
}
```

**Create body:** `{ "website_id": uuid, "title": string, "slug": string, "content": string, "published"?: boolean }`  
**Slug rule:** lowercase alphanumeric + hyphens only (regex: `^[a-z0-9]+(?:-[a-z0-9]+)*$`)

---

## Support Tickets  *(auth required)*

| Method | Path | Description |
|--------|------|-------------|
| GET | /tickets | List user's tickets |
| POST | /tickets | Create ticket |
| GET | /tickets/{id} | Get single ticket |
| PUT | /tickets/{id} | Update ticket |

**Ticket shape:**
```json
{
  "id": "uuid",
  "user_id": "uuid",
  "subject": "string",
  "description": "string",
  "status": "open | in_progress | resolved | closed",
  "priority": "low | medium | high | critical",
  "created_at": "ISO8601",
  "updated_at": "ISO8601"
}
```

**Create body:** `{ "subject": string, "description": string (min 10), "priority"?: string }`  
**Update body:** any subset of `{ subject, status, priority }`

---

## Analytics  *(auth required)*

```
GET /analytics?website_id={uuid|all}
→ 200 {
  "website_id": string,
  "traffic": { "total_requests", "requests_today", "requests_this_week", "bandwidth_gb" },
  "visitors": { "unique_visitors", "returning_visitors", "new_visitors", "avg_session_duration_secs" },
  "uptime": { "percentage", "downtime_minutes_this_month", "last_incident" },
  "device_types": { "desktop_percent", "mobile_percent", "tablet_percent" }
}
```

---

## Security Report  *(auth required)*

```
GET /security-report?website_id={uuid|all}
→ 200 {
  "website_id": string,
  "ssl_status": { "enabled", "grade", "expiry_days", "protocol" },
  "header_analysis": { "content_security_policy", "x_frame_options", "x_content_type_options", "strict_transport_security", "score" },
  "vulnerability_score": { "score", "grade", "issues_found", "critical", "warnings" }
}
```

---

## Admin Dashboard  *(admin role required)*

```
GET /admin/dashboard
→ 200 {
  "total_users": number,
  "total_websites": number,
  "total_domains": number,
  "open_tickets": number,
  "active_websites": number
}
```

---

## Error Responses

All errors return:
```json
{
  "error": "unauthorized | forbidden | not_found | bad_request | internal_error",
  "message": "Human-readable description"
}
```

| Status | When |
|--------|------|
| 400 | Validation failure or bad input |
| 401 | Missing/invalid/expired JWT |
| 403 | Authenticated but wrong role |
| 404 | Resource not found |
| 500 | Server/database error |

---

## Enums Summary

| Field | Values |
|-------|--------|
| user.role | `admin`, `customer` |
| website.status | `active`, `inactive`, `suspended`, `pending` |
| domain.dns_status | `active`, `pending`, `failed`, `expired` |
| ticket.status | `open`, `in_progress`, `resolved`, `closed` |
| ticket.priority | `low`, `medium`, `high`, `critical` |

---

## Quick Start (curl)

```bash
# Register
curl -X POST http://localhost:8080/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"me@example.com","password":"secret123","full_name":"Test User"}'

# Login → get TOKEN
TOKEN=$(curl -s -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"me@example.com","password":"secret123"}' | jq -r .token)

# Create website
curl -X POST http://localhost:8080/websites \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"My Site","domain":"mysite.com","ssl_enabled":true}'
```
