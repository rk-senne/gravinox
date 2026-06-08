# Gravinox CMS — Technical Implementation Plan

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Author:** Senior Full-Stack Developer  
**Status:** Draft

---

## 1. Technology Stack Decisions

### Frontend
| Layer | Technology | Rationale |
|-------|-----------|-----------|
| Styling | **Tailwind CSS 4.x** | Utility-first, JIT compilation, design token integration |
| Interactivity (Phase 1) | **Alpine.js** | Lightweight, progressive enhancement, no build step needed |
| Framework (Phase 2+) | **SvelteKit** | Best performance, smallest bundle, excellent DX |
| Build Tool | **Vite** | Fast HMR, native ESM, Tailwind integration |
| State Management | **Svelte stores** (later) / vanilla events (now) | Simple, reactive, no boilerplate |

### Backend
| Layer | Technology | Rationale |
|-------|-----------|-----------|
| Runtime | **Node.js 22 LTS** | Ecosystem, hiring pool, TypeScript native |
| Framework | **Fastify** | Fastest Node.js framework, schema validation, plugin system |
| API | **REST + GraphQL** (Mercurius) | REST for CRUD, GraphQL for content delivery |
| Auth | **Lucia Auth** → custom | Session-based, OAuth2, future SSO/SAML |

### Data & Infrastructure
| Layer | Technology | Rationale |
|-------|-----------|-----------|
| Database | **PostgreSQL 16** | JSONB for flexible content, RLS for multi-tenancy |
| Cache | **Redis 7** | Session store, query cache, pub/sub |
| Search | **Meilisearch** | Fast, typo-tolerant, easy to self-host |
| Storage | **S3-compatible** (MinIO local, AWS S3 prod) | Industry standard, CDN-friendly |
| Queue | **BullMQ** (Redis-backed) | Job processing, scheduled tasks |
| Real-time | **Yjs + WebSocket** | CRDT-based collaboration |

---

## 2. Project Structure

```
gravinox/
├── apps/
│   ├── web/                    # Admin SPA (SvelteKit)
│   ├── renderer/               # Site renderer (SSG/SSR)
│   └── docs/                   # Documentation site
├── packages/
│   ├── ui/                     # Shared component library
│   ├── tailwind-config/        # Shared Tailwind configuration
│   ├── types/                  # Shared TypeScript types
│   ├── sdk/                    # Client SDK for headless API
│   └── builder-engine/         # Page builder core logic
├── services/
│   ├── api/                    # Fastify API server
│   ├── media/                  # Media processing service
│   └── realtime/               # WebSocket collaboration server
├── infrastructure/
│   ├── docker/                 # Docker configurations
│   ├── k8s/                    # Kubernetes manifests
│   └── terraform/              # Infrastructure as code
├── docs/                       # Project documentation
├── turbo.json                  # Turborepo configuration
├── package.json                # Root workspace
└── tailwind.config.js          # Base Tailwind config
```

---

## 3. Frontend Architecture

### Current State (Phase 1 — Static HTML + Tailwind)
```
gravinox/
├── index.html          # Dashboard
├── pages.html          # Page listing
├── builder.html        # Page builder (empty placeholder)
├── media.html          # Media library
├── menu.html           # Menu builder
├── settings.html       # Settings
├── css/admin.css       # Tailwind-compiled CSS
├── js/app.js           # Alpine.js + vanilla JS
└── tailwind.config.js  # Design tokens
```

### Component System (Phase 1)
- HTML partials with Tailwind classes
- Alpine.js for interactivity (`x-data`, `x-show`, `x-on`)
- Custom elements for encapsulation where needed

### Migration Path to SvelteKit (Phase 2)
1. Extract components as `.svelte` files
2. Move routing to SvelteKit file-based routing
3. Add server-side data loading (`+page.server.js`)
4. Progressive hydration for builder

### Build Tooling
```json
{
  "devDependencies": {
    "tailwindcss": "^4.0.0",
    "@tailwindcss/vite": "^4.0.0",
    "vite": "^6.0.0",
    "alpinejs": "^3.14.0"
  }
}
```

---

## 4. Backend Architecture

### API Layer (Fastify)
```
services/api/
├── src/
│   ├── modules/
│   │   ├── auth/           # Login, sessions, OAuth
│   │   ├── pages/          # CRUD, versioning, publish
│   │   ├── media/          # Upload, transform, list
│   │   ├── menus/          # Menu tree CRUD
│   │   ├── sites/          # Multi-site management
│   │   ├── settings/       # Site configuration
│   │   └── components/     # Component registry
│   ├── plugins/
│   │   ├── auth.js         # Auth plugin
│   │   ├── rbac.js         # Permission checks
│   │   └── tenant.js       # Multi-tenant context
│   ├── db/
│   │   ├── schema.sql      # PostgreSQL schema
│   │   └── migrations/     # Versioned migrations
│   └── app.js              # Fastify app setup
```

### Authentication Flow
1. Email/password → bcrypt hash → session token (Redis)
2. OAuth2 (Google, GitHub) → account linking
3. Future: SAML/SSO for enterprise, SCIM provisioning

### Authorization (RBAC)
| Role | Permissions |
|------|------------|
| Owner | Full access, billing, delete site |
| Admin | Manage users, all content, settings |
| Editor | Create/edit/publish content, media |
| Author | Create/edit own content (no publish) |
| Viewer | Read-only access |

### Content Versioning
- Every save creates a new version (append-only)
- `current_version_id` pointer on page record
- Diff between versions stored as JSON Patch
- Rollback = update pointer to previous version
- Retention policy: keep last 50 versions, archive older

---

## 5. Page Builder Engine

### Block-Based Architecture
```json
{
  "page": {
    "id": "page_abc123",
    "title": "Homepage",
    "sections": [
      {
        "id": "sec_1",
        "type": "hero",
        "props": {
          "title": "Welcome to Gravinox",
          "subtitle": "Build anything.",
          "backgroundImage": "media_xyz",
          "alignment": "center",
          "cta": { "label": "Get Started", "url": "/signup" }
        }
      },
      {
        "id": "sec_2",
        "type": "card-grid",
        "props": {
          "columns": 3,
          "cards": [...]
        }
      }
    ]
  }
}
```

### Component Schema
Each component type has a schema defining:
- `type` — Unique identifier
- `label` — Display name
- `category` — For component picker grouping
- `icon` — SVG icon reference
- `props` — JSON Schema for configurable properties
- `defaults` — Default prop values
- `render` — Server-side render function reference

### Drag-and-Drop Implementation
- **Library:** Custom implementation using HTML Drag and Drop API
- **Ghost element:** Cloned node with reduced opacity
- **Drop indicators:** CSS-animated dashed borders
- **Reorder:** Array splice on section list
- **Keyboard alternative:** Focus management + arrow keys

### Undo/Redo Stack
```javascript
class HistoryManager {
  stack = [];      // Array of page states (JSON snapshots)
  pointer = -1;   // Current position
  maxSize = 50;   // Maximum history depth
  
  push(state) { /* trim future, append, cap size */ }
  undo() { /* decrement pointer, return state */ }
  redo() { /* increment pointer, return state */ }
}
```

---

## 6. Data Models

### Core Schema (PostgreSQL)

```sql
-- Multi-tenancy
CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  plan TEXT DEFAULT 'starter',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Sites
CREATE TABLE sites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID REFERENCES organizations(id),
  name TEXT NOT NULL,
  domain TEXT,
  settings JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Pages
CREATE TABLE pages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  site_id UUID REFERENCES sites(id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  status TEXT DEFAULT 'draft', -- draft, published, archived
  current_version_id UUID,
  meta JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(site_id, slug)
);

-- Page Versions (append-only)
CREATE TABLE page_versions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  page_id UUID REFERENCES pages(id),
  content JSONB NOT NULL,  -- Full page builder JSON
  version_number INT NOT NULL,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Media
CREATE TABLE media (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  site_id UUID REFERENCES sites(id),
  filename TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  size_bytes BIGINT,
  storage_key TEXT NOT NULL,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Users
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT,
  name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Memberships (user ↔ org)
CREATE TABLE memberships (
  user_id UUID REFERENCES users(id),
  org_id UUID REFERENCES organizations(id),
  role TEXT DEFAULT 'editor',
  PRIMARY KEY (user_id, org_id)
);

-- Menus
CREATE TABLE menus (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  site_id UUID REFERENCES sites(id),
  name TEXT NOT NULL,
  items JSONB NOT NULL DEFAULT '[]',
  updated_at TIMESTAMPTZ DEFAULT now()
);
```

---

## 7. API Design

### RESTful Endpoints (v1)

```
# Pages
GET    /api/v1/sites/:siteId/pages
POST   /api/v1/sites/:siteId/pages
GET    /api/v1/sites/:siteId/pages/:pageId
PUT    /api/v1/sites/:siteId/pages/:pageId
DELETE /api/v1/sites/:siteId/pages/:pageId
POST   /api/v1/sites/:siteId/pages/:pageId/publish
GET    /api/v1/sites/:siteId/pages/:pageId/versions

# Media
GET    /api/v1/sites/:siteId/media
POST   /api/v1/sites/:siteId/media/upload
DELETE /api/v1/sites/:siteId/media/:mediaId

# Menus
GET    /api/v1/sites/:siteId/menus
PUT    /api/v1/sites/:siteId/menus/:menuId

# Settings
GET    /api/v1/sites/:siteId/settings
PUT    /api/v1/sites/:siteId/settings

# Content Delivery (public, cacheable)
GET    /api/v1/delivery/sites/:domain/pages/:slug
GET    /api/v1/delivery/sites/:domain/menus/:name
```

### Response Format
```json
{
  "data": { ... },
  "meta": { "total": 42, "page": 1, "perPage": 20 },
  "error": null
}
```

---

## 8. Performance Strategy

### Frontend
- **Code splitting:** Per-route chunks, lazy-load builder components
- **Asset optimization:** Tailwind purge, image optimization (WebP/AVIF)
- **Caching:** Service worker for admin shell, CDN for static assets
- **Skeleton loading:** Instant perceived performance

### Backend
- **CDN:** Edge caching for delivery API (Cloudflare/Fastly)
- **Redis cache:** Page content, component registry, session data
- **Database:** Connection pooling (pgBouncer), read replicas
- **ISR:** Incremental Static Regeneration for published pages

### Performance Budgets
| Metric | Target |
|--------|--------|
| FCP (admin) | <1.0s |
| LCP (admin) | <2.0s |
| TTI (admin) | <3.0s |
| FCP (published site) | <0.5s |
| LCP (published site) | <1.5s |
| JS bundle (admin) | <200KB gzipped |
| CSS (admin) | <30KB gzipped |

---

## 9. Testing Strategy

### Testing Pyramid
```
         ╱╲
        ╱ E2E ╲         5% — Critical user journeys
       ╱────────╲
      ╱Integration╲     25% — API + component integration
     ╱──────────────╲
    ╱   Unit Tests    ╲  70% — Functions, utilities, logic
   ╱────────────────────╲
```

### Tools
| Type | Tool | Coverage Target |
|------|------|----------------|
| Unit | **Vitest** | 80% line coverage |
| Component | **Testing Library** | All interactive components |
| Integration | **Supertest** (API) | All endpoints |
| E2E | **Playwright** | Critical flows (create page, publish, media upload) |
| Visual | **Percy** or **Chromatic** | Component library |
| Performance | **Lighthouse CI** | Every PR |
| Load | **k6** | API endpoints under load |

---

## 10. DevOps & CI/CD

### Docker
```dockerfile
# Multi-stage build
FROM node:22-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine AS runner
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
EXPOSE 3000
CMD ["node", "dist/app.js"]
```

### CI Pipeline (GitHub Actions)
```
Push → Lint → Type Check → Unit Tests → Build → 
Integration Tests → E2E Tests → Deploy to Staging →
Smoke Tests → (Manual approval) → Deploy to Production
```

### Environments
| Environment | Purpose | Deploy Trigger |
|-------------|---------|---------------|
| Local | Development | Manual |
| Preview | PR review | Every PR |
| Staging | Pre-production testing | Merge to `main` |
| Production | Live | Manual promotion from staging |

---

## 11. Security

### OWASP Top 10 Mitigations
| Threat | Mitigation |
|--------|-----------|
| Injection | Parameterized queries (pg driver), input validation (Zod schemas) |
| Broken Auth | Bcrypt hashing, secure session cookies, rate limiting on login |
| XSS | Content Security Policy, output encoding, DOMPurify for rich text |
| CSRF | SameSite cookies, CSRF tokens for state-changing requests |
| SSRF | URL allowlisting for external fetches, no user-controlled URLs in server requests |
| Security Misconfiguration | Helmet.js headers, no debug in production, secrets in Vault |

### Additional Measures
- Rate limiting: 100 req/min per IP (API), 10 req/min (auth endpoints)
- Input validation: Zod schemas on all request bodies
- File upload: Type validation, size limits, virus scanning
- Audit logging: All admin actions logged with user, timestamp, IP
- Dependency scanning: `npm audit` + Snyk in CI

---

## 12. Migration Path (Current → Full Application)

### Phase 1 (Now): Static HTML + Tailwind
- Set up Tailwind CSS with proper config
- Build all admin pages as static HTML
- Add Alpine.js for interactivity
- Local JSON file storage for page data

### Phase 2 (Month 3): Add Backend
- Introduce Fastify API server
- PostgreSQL for data persistence
- Connect frontend to API via fetch
- Basic auth (email/password)

### Phase 3 (Month 6): SvelteKit Migration
- Convert HTML pages to SvelteKit routes
- Server-side rendering for admin
- Component library extraction
- Real-time collaboration (Yjs)

### Phase 4 (Month 12): Full Platform
- Multi-tenancy
- Plugin system
- Headless content delivery API
- Marketplace infrastructure

---

*This plan is iterative. Each phase delivers working software while building toward the full vision.*
