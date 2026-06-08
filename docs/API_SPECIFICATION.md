# Gravinox CMS — API Specification

**Date:** 22 May 2026 | **Status:** Draft | **Base URL:** `https://api.gravinox.dev/v1`

---

## Authentication

### Methods
| Method | Use Case | Header |
|--------|----------|--------|
| Session cookie | Admin UI (browser) | `Cookie: gx_session=...` |
| Bearer token | Headless API consumers | `Authorization: Bearer <token>` |
| API key | Server-to-server, CI/CD | `X-API-Key: gx_live_...` |

### Auth Endpoints

```
POST   /auth/register        # Create account
POST   /auth/login           # Email + password → session
POST   /auth/logout          # Destroy session
POST   /auth/refresh         # Refresh token
GET    /auth/me              # Current user profile
POST   /auth/forgot-password # Send reset email
POST   /auth/reset-password  # Set new password
GET    /auth/oauth/:provider # OAuth redirect (google, github)
GET    /auth/oauth/callback  # OAuth callback
```

---

## Response Format

### Success
```json
{ "data": { ... }, "meta": { "total": 42, "page": 1, "perPage": 20, "pageCount": 3 } }
```

### Error
```json
{ "error": { "code": "VALIDATION_ERROR", "message": "Title is required", "details": [{ "field": "title", "message": "Required" }] } }
```

### Error Codes
| Code | HTTP | Meaning |
|------|------|---------|
| `UNAUTHORIZED` | 401 | Missing or invalid auth |
| `FORBIDDEN` | 403 | Insufficient permissions |
| `NOT_FOUND` | 404 | Resource doesn't exist |
| `VALIDATION_ERROR` | 422 | Invalid request body |
| `CONFLICT` | 409 | Version conflict (optimistic locking) |
| `RATE_LIMITED` | 429 | Too many requests |
| `INTERNAL_ERROR` | 500 | Server error |

---

## Pagination

Query params: `?page=1&perPage=20&sort=updatedAt&order=desc`

---

## Admin API (Authenticated)

### Pages
```
GET    /sites/:siteId/pages                    # List pages (filterable)
POST   /sites/:siteId/pages                    # Create page
GET    /sites/:siteId/pages/:pageId            # Get page (current draft)
PUT    /sites/:siteId/pages/:pageId            # Update page (creates version)
DELETE /sites/:siteId/pages/:pageId            # Delete page
POST   /sites/:siteId/pages/:pageId/publish    # Publish current draft
POST   /sites/:siteId/pages/:pageId/unpublish  # Revert to draft
GET    /sites/:siteId/pages/:pageId/versions   # List versions
POST   /sites/:siteId/pages/:pageId/restore/:versionId  # Restore version
POST   /sites/:siteId/pages/:pageId/duplicate  # Clone page
```

### Media
```
GET    /sites/:siteId/media                    # List media (filterable)
POST   /sites/:siteId/media/upload             # Upload file (multipart)
POST   /sites/:siteId/media/upload-url         # Get presigned upload URL
GET    /sites/:siteId/media/:mediaId           # Get media details
PUT    /sites/:siteId/media/:mediaId           # Update metadata (alt, tags)
DELETE /sites/:siteId/media/:mediaId           # Delete media
POST   /sites/:siteId/media/bulk-delete        # Bulk delete
```

### Menus
```
GET    /sites/:siteId/menus                    # List menus
POST   /sites/:siteId/menus                    # Create menu
GET    /sites/:siteId/menus/:menuId            # Get menu
PUT    /sites/:siteId/menus/:menuId            # Update menu
DELETE /sites/:siteId/menus/:menuId            # Delete menu
```

### Settings
```
GET    /sites/:siteId/settings                 # Get site settings
PUT    /sites/:siteId/settings                 # Update settings
GET    /sites/:siteId/settings/domains         # List custom domains
POST   /sites/:siteId/settings/domains         # Add custom domain
```

### Components (Registry)
```
GET    /components                             # List available component types
GET    /components/:type                       # Get component schema
```

### Users & Teams
```
GET    /organizations/:orgId/members           # List members
POST   /organizations/:orgId/members/invite    # Invite member
PUT    /organizations/:orgId/members/:userId   # Update role
DELETE /organizations/:orgId/members/:userId   # Remove member
```

---

## Content Delivery API (Public, Cacheable)

These endpoints serve published content. Cached at CDN edge.

```
GET    /delivery/:domain/pages/:slug           # Get published page
GET    /delivery/:domain/menus/:name           # Get menu
GET    /delivery/:domain/settings              # Get public site settings
GET    /delivery/:domain/sitemap.json          # Sitemap data
```

**Cache headers:** `Cache-Control: public, s-maxage=3600, stale-while-revalidate=86400`  
**Purge:** Automatic on publish via CDN API.

---

## Rate Limits

| Endpoint Group | Limit | Window |
|---------------|-------|--------|
| Auth (login/register) | 10 req | 1 minute |
| Admin API | 200 req | 1 minute |
| Content Delivery | 1000 req | 1 minute |
| Media upload | 30 req | 1 minute |
| Bulk operations | 5 req | 1 minute |

Response header: `X-RateLimit-Remaining: 142`

---

## Webhooks

```
POST   /sites/:siteId/webhooks                 # Register webhook
GET    /sites/:siteId/webhooks                 # List webhooks
DELETE /sites/:siteId/webhooks/:id             # Remove webhook
```

### Events
`page.created`, `page.updated`, `page.published`, `page.deleted`, `media.uploaded`, `media.deleted`, `site.settings_updated`

### Payload
```json
{
  "event": "page.published",
  "timestamp": "2026-05-22T12:00:00Z",
  "data": { "pageId": "...", "slug": "...", "siteId": "..." },
  "signature": "sha256=..."
}
```

Delivery: 3 retries with exponential backoff (1s, 10s, 60s).

---

*Full OpenAPI 3.1 spec will be auto-generated from Fastify route schemas.*
