# Gravinox CMS — Technical Implementation Plan

**Version:** 1.0  
**Date:** 2026-05-22  
**Status:** Draft  
**Author:** Senior Full-Stack Development Team

---

## 1. Technology Stack Decisions

### 1.1 Frontend

| Layer | Phase 1 (Current) | Phase 2 (Migration) | Phase 3 (Production) |
|-------|-------------------|---------------------|----------------------|
| Markup | Static HTML | Template-driven HTML | SSR/SSG via framework |
| Styling | Tailwind CSS (CDN) | Tailwind CSS (JIT, PostCSS) | Tailwind CSS (purged, optimized) |
| Interactivity | Vanilla JS | Alpine.js | SvelteKit or Next.js |
| Build Tool | None | Vite | Vite + Framework CLI |

**Framework Migration Decision Matrix:**

- **Next.js (React):** Best ecosystem, largest talent pool, Vercel-native ISR/SSG. Heavier bundle.
- **Nuxt (Vue):** Excellent DX, auto-imports, built-in state (Pinia). Smaller community than React.
- **SvelteKit:** Smallest bundles, fastest runtime, compiler-based. Smaller ecosystem.

**Recommendation:** SvelteKit for the page builder (performance-critical), with Next.js as fallback if hiring constraints arise.

### 1.2 Backend

| Concern | Technology | Rationale |
|---------|-----------|-----------|
| Primary API | Node.js + Fastify | High throughput, JSON-native, plugin ecosystem |
| Compute-heavy services | Go microservices | Image processing, PDF generation, search indexing |
| API Protocol | REST (primary) + GraphQL (content queries) | REST for CRUD, GraphQL for flexible frontend queries |
| Runtime | Node.js 20 LTS | Stability, native fetch, ESM support |

### 1.3 Database & Storage

| Component | Technology | Purpose |
|-----------|-----------|---------|
| Primary DB | PostgreSQL 16 | Relational data, JSONB for flexible content |
| Cache | Redis 7 (Cluster mode) | Session store, query cache, rate limiting, pub/sub |
| Search | Meilisearch | Typo-tolerant full-text search, faceted filtering |
| Object Storage | MinIO (self-hosted) / AWS S3 | Media files, backups, static assets |
| CDN | Cloudflare / CloudFront | Edge caching, DDoS protection, image optimization |

### 1.4 Real-time & Collaboration

| Component | Technology | Purpose |
|-----------|-----------|---------|
| WebSocket Server | Socket.io on Fastify | Real-time page builder collaboration |
| CRDT Library | Yjs | Conflict-free collaborative editing |
| Presence | Redis Pub/Sub | User presence indicators across instances |
| Event Streaming | NATS or Redis Streams | Async event processing, webhooks |

---

## 2. Project Structure

### 2.1 Monorepo Layout (Turborepo)

```
gravinox/
├── apps/
│   ├── web/                    # Marketing site & docs
│   ├── dashboard/              # Admin dashboard (SvelteKit)
│   ├── editor/                 # Page builder app
│   ├── renderer/               # SSR/SSG render service
│   └── api/                    # Fastify API server
├── packages/
│   ├── ui/                     # Shared UI component library
│   ├── blocks/                 # Page builder block definitions
│   ├── schema/                 # JSON schemas & TypeScript types
│   ├── db/                     # Prisma schema & migrations
│   ├── auth/                   # Auth utilities (JWT, OAuth)
│   ├── storage/                # S3/MinIO abstraction layer
│   ├── search/                 # Meilisearch client wrapper
│   ├── realtime/               # WebSocket & CRDT utilities
│   ├── config/                 # Shared ESLint, Tailwind, TS configs
│   └── utils/                  # Common helpers
├── services/
│   ├── image-processor/        # Go service for image optimization
│   ├── pdf-generator/          # Go service for PDF export
│   └── webhook-dispatcher/     # Event-driven webhook delivery
├── infrastructure/
│   ├── docker/
│   ├── kubernetes/
│   ├── terraform/
│   └── scripts/
├── turbo.json
├── package.json
├── pnpm-workspace.yaml
└── .github/workflows/
```

### 2.2 Package Management

- **Package Manager:** pnpm (workspace protocol, strict hoisting)
- **Build Orchestration:** Turborepo (caching, parallel builds, task dependencies)
- **Versioning:** Changesets for package versioning and changelogs

---

## 3. Frontend Architecture

### 3.1 Component System

**Phase 1 — Web Components (Current)**

Custom Elements provide framework-agnostic, encapsulated components during the vanilla JS phase:

```js
// Example: gravinox-button.js
class GravinoxButton extends HTMLElement {
  static get observedAttributes() { return ['variant', 'size', 'disabled']; }
  connectedCallback() { this.render(); }
  attributeChangedCallback() { this.render(); }
  render() {
    const variant = this.getAttribute('variant') || 'primary';
    this.innerHTML = `<button class="${this.getClasses(variant)}"><slot></slot></button>`;
  }
}
customElements.define('gx-button', GravinoxButton);
```

**Phase 2 — Framework Components (Migration)**

Components will be rewritten as Svelte components (or React if Next.js is chosen), maintaining the same API surface:

```svelte
<!-- Button.svelte -->
<script>
  export let variant = 'primary';
  export let size = 'md';
  export let disabled = false;
</script>
<button class={computeClasses(variant, size)} {disabled}>
  <slot />
</button>
```

### 3.2 State Management

| Phase | Solution | Scope |
|-------|----------|-------|
| Phase 1 | Custom EventBus + localStorage | Page-level state |
| Phase 2 | Alpine.js `$store` | App-wide reactive state |
| Phase 3 | Svelte stores / Zustand (React) | Full application state |

**State Architecture:**

```
┌─────────────────────────────────────────┐
│              Global Store                │
├─────────────┬───────────┬───────────────┤
│ Auth State  │ UI State  │ Content State │
│ - user      │ - sidebar │ - pages       │
│ - token     │ - modal   │ - blocks      │
│ - perms     │ - theme   │ - media       │
└─────────────┴───────────┴───────────────┘
         │                        │
    localStorage              IndexedDB
    (session)              (offline cache)
```

### 3.3 Routing

**Phase 1:** Hash-based routing with a lightweight custom router (~50 LOC).  
**Phase 2:** History API with Alpine.js router plugin.  
**Phase 3:** Framework file-based routing (SvelteKit `+page.svelte` / Next.js `app/` directory).

Route structure:
```
/                           → Marketing home
/login                      → Authentication
/dashboard                  → Site overview
/dashboard/sites/:id        → Site management
/dashboard/sites/:id/pages  → Page list
/editor/:pageId             → Page builder
/preview/:pageId            → Live preview
```

### 3.4 Build Tooling

```json
{
  "devDependencies": {
    "vite": "^5.x",
    "tailwindcss": "^4.x",
    "@tailwindcss/vite": "^4.x",
    "postcss": "^8.x",
    "autoprefixer": "^10.x",
    "terser": "^5.x"
  }
}
```

**Vite Configuration Highlights:**
- CSS: Tailwind v4 with `@tailwindcss/vite` plugin (no PostCSS config needed in v4)
- Code splitting: Dynamic imports for route-based chunks
- Asset optimization: Image compression, SVG inlining
- Dev server: HMR with WebSocket proxy for API

---

## 4. Backend Architecture

### 4.1 API Layer

**Fastify Server Structure:**

```
apps/api/
├── src/
│   ├── server.ts              # Fastify instance & plugin registration
│   ├── routes/
│   │   ├── v1/
│   │   │   ├── auth.ts
│   │   │   ├── sites.ts
│   │   │   ├── pages.ts
│   │   │   ├── media.ts
│   │   │   ├── blocks.ts
│   │   │   └── users.ts
│   │   └── graphql.ts         # GraphQL endpoint
│   ├── plugins/
│   │   ├── auth.ts            # JWT verification
│   │   ├── rbac.ts            # Permission checks
│   │   ├── rate-limit.ts
│   │   └── websocket.ts
│   ├── services/              # Business logic
│   ├── repositories/          # Data access (Prisma)
│   ├── middleware/
│   ├── validators/            # Zod schemas
│   └── types/
├── prisma/
│   ├── schema.prisma
│   └── migrations/
└── tests/
```

### 4.2 Authentication

**Multi-strategy auth flow:**

```
┌──────────┐     ┌──────────┐     ┌──────────┐
│  Client  │────▶│  API GW  │────▶│ Auth Svc │
└──────────┘     └──────────┘     └──────────┘
                                        │
                 ┌──────────────────────┼────────────────┐
                 │                      │                 │
           ┌─────────┐          ┌─────────┐      ┌─────────┐
           │Email/Pwd│          │  OAuth2  │      │   SSO   │
           │  (Argon2)│          │(Google,  │      │ (SAML/  │
           │         │          │ GitHub)  │      │  OIDC)  │
           └─────────┘          └─────────┘      └─────────┘
```

- **Access Token:** Short-lived JWT (15 min), signed with RS256
- **Refresh Token:** Opaque token stored in Redis, 30-day expiry, rotation on use
- **Session:** HTTP-only, Secure, SameSite=Strict cookie for web clients
- **API Keys:** For headless/programmatic access, scoped permissions

### 4.3 Authorization (RBAC + Resource-Level)

**Role Hierarchy:**
```
Super Admin → Organization Admin → Site Admin → Editor → Contributor → Viewer
```

**Permission Model:**

```typescript
interface Permission {
  resource: 'site' | 'page' | 'media' | 'user' | 'template' | 'menu';
  action: 'create' | 'read' | 'update' | 'delete' | 'publish';
  scope: 'own' | 'team' | 'organization' | 'global';
  conditions?: Record<string, unknown>; // e.g., { status: 'draft' }
}
```

Permissions are evaluated via a policy engine middleware that checks role → resource → action → scope chain.

### 4.4 File Upload & Processing Pipeline

```
Client Upload → Presigned URL (S3) → Upload Complete Webhook
                                            │
                                            ▼
                                    ┌───────────────┐
                                    │  Job Queue    │
                                    │  (BullMQ)     │
                                    └───────┬───────┘
                                            │
                        ┌───────────────────┼───────────────────┐
                        ▼                   ▼                   ▼
                 ┌─────────────┐   ┌──────────────┐   ┌──────────────┐
                 │ Image Resize│   │ Video Trans- │   │  Metadata    │
                 │ (Sharp/Go)  │   │ code (FFmpeg)│   │  Extraction  │
                 └─────────────┘   └──────────────┘   └──────────────┘
                        │                   │                   │
                        ▼                   ▼                   ▼
                 ┌─────────────────────────────────────────────────┐
                 │              S3 (Multiple Variants)              │
                 │  original/ | thumbnails/ | optimized/ | video/   │
                 └─────────────────────────────────────────────────┘
```

Generated variants: thumbnail (150px), small (480px), medium (1024px), large (1920px), WebP + AVIF formats.

### 4.5 Content Versioning & Drafts

**Version Strategy:** Every save creates an immutable version record. Only the latest published version is served publicly.

```
Page (current) ──▶ PageVersion (v1, published)
                   PageVersion (v2, published)
                   PageVersion (v3, draft)      ← active editing
                   PageVersion (v4, draft)      ← autosave
```

- **Autosave:** Every 30 seconds during active editing (debounced)
- **Manual Save:** Creates a named checkpoint
- **Publish:** Promotes a draft version to published status
- **Rollback:** Restores any previous version as a new draft
- **Diff:** JSON-patch based diff between any two versions

---

## 5. Page Builder Engine

### 5.1 Block-Based Architecture

The page builder uses a recursive block tree structure. Every element on a page is a "block" — from layout containers to individual text elements.

**Block Categories:**
- **Layout:** Section, Container, Grid, Columns, Spacer
- **Content:** Heading, Paragraph, RichText, Image, Video, Icon
- **Interactive:** Button, Form, Accordion, Tabs, Modal, Carousel
- **Data:** Table, List, Chart, Map, Embed
- **Commerce:** Product Card, Cart, Checkout (future)
- **Custom:** User-defined blocks via Block SDK

### 5.2 Drag-and-Drop Implementation

**Libraries:** `@dnd-kit/core` (framework-agnostic) or custom Pointer Events implementation.

**DnD Architecture:**

```
┌─────────────────────────────────────────────────┐
│                  DnD Context                     │
├─────────────────────────────────────────────────┤
│  Drag Source (Block Palette / Existing Block)    │
│         │                                        │
│         ▼                                        │
│  Drag Overlay (Ghost element, follows cursor)    │
│         │                                        │
│         ▼                                        │
│  Drop Indicators (Visual insertion points)       │
│         │                                        │
│         ▼                                        │
│  Drop Handler (Updates block tree position)      │
└─────────────────────────────────────────────────┘
```

**Key behaviors:**
- Nested drop zones (blocks within blocks)
- Snap-to-grid alignment
- Collision detection with closest-center algorithm
- Keyboard-accessible reordering (a11y)
- Touch support for tablet editing

### 5.3 Component Schema (JSON-Based)

Every block type is defined by a JSON schema that describes its properties, default values, and editor UI:

```json
{
  "type": "heading",
  "version": "1.0.0",
  "category": "content",
  "icon": "type",
  "label": "Heading",
  "schema": {
    "properties": {
      "text": { "type": "string", "default": "Heading", "editor": "inline-text" },
      "level": { "type": "number", "enum": [1,2,3,4,5,6], "default": 2, "editor": "select" },
      "alignment": { "type": "string", "enum": ["left","center","right"], "default": "left", "editor": "button-group" }
    }
  },
  "styles": {
    "spacing": { "margin": true, "padding": true },
    "typography": { "fontSize": true, "fontWeight": true, "color": true },
    "visibility": { "responsive": true, "conditions": true }
  },
  "slots": [],
  "constraints": {
    "allowedParents": ["section", "container", "column"],
    "allowedChildren": []
  }
}
```

### 5.4 Render Pipeline

```
┌─────────────┐     ┌──────────────┐     ┌──────────────┐
│ Block Tree   │────▶│  Normalizer  │────▶│  Renderer    │
│ (JSON)       │     │ (validate,   │     │ (HTML gen)   │
│              │     │  defaults)   │     │              │
└─────────────┘     └──────────────┘     └──────┬───────┘
                                                  │
                                    ┌─────────────┼─────────────┐
                                    ▼                           ▼
                           ┌──────────────┐           ┌──────────────┐
                           │ Server Render│           │Client Render │
                           │ (Static HTML │           │(Interactive  │
                           │  for SEO/    │           │ editor view) │
                           │  published)  │           │              │
                           └──────────────┘           └──────────────┘
```

**Server-side rendering** produces static HTML + CSS for published pages (optimal for SEO and performance).  
**Client-side rendering** produces the interactive editor view with selection, drag handles, and inline editing.

### 5.5 Undo/Redo Stack

**Implementation:** Command pattern with an immutable state history.

```typescript
interface EditorHistory {
  past: BlockTree[];       // Previous states (max 100)
  present: BlockTree;      // Current state
  future: BlockTree[];     // Redo states
}

interface EditorCommand {
  type: string;
  execute(state: BlockTree): BlockTree;
  describe(): string;      // Human-readable description for history panel
}
```

**Supported operations:**
- Add/remove/move/duplicate block
- Edit block properties
- Style changes
- Batch operations (grouped as single undo step)
- Collaborative conflict resolution (CRDT-based merge)

**Storage:** History is kept in memory during editing session, with periodic snapshots persisted to IndexedDB for crash recovery.

---

## 6. Data Models

### 6.1 Entity Relationship Overview

```
Organization (1) ──── (*) Site
Site (1) ──── (*) Page
Site (1) ──── (*) Menu
Site (1) ──── (*) Template
Page (1) ──── (*) PageVersion
PageVersion (1) ──── (*) Block (JSON tree)
Site (1) ──── (*) Media
Organization (1) ──── (*) User
User (*) ──── (*) Role (via UserRole)
```

### 6.2 Core Models (Prisma Schema)

```prisma
model Organization {
  id        String   @id @default(cuid())
  name      String
  slug      String   @unique
  plan      Plan     @default(FREE)
  sites     Site[]
  members   UserOrganization[]
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}

model Site {
  id             String   @id @default(cuid())
  organizationId String
  organization   Organization @relation(fields: [organizationId], references: [id])
  name           String
  slug           String
  domain         String?  @unique
  settings       Json     // Theme, SEO defaults, analytics
  pages          Page[]
  menus          Menu[]
  templates      Template[]
  media          Media[]
  status         SiteStatus @default(ACTIVE)
  createdAt      DateTime @default(now())
  updatedAt      DateTime @updatedAt

  @@unique([organizationId, slug])
}

model Page {
  id          String   @id @default(cuid())
  siteId      String
  site        Site     @relation(fields: [siteId], references: [id])
  title       String
  slug        String
  path        String   // Full URL path
  templateId  String?
  template    Template? @relation(fields: [templateId], references: [id])
  versions    PageVersion[]
  status      PageStatus @default(DRAFT)
  publishedAt DateTime?
  seo         Json?    // title, description, og:image, etc.
  createdBy   String
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt

  @@unique([siteId, path])
  @@index([siteId, status])
}

model PageVersion {
  id          String   @id @default(cuid())
  pageId      String
  page        Page     @relation(fields: [pageId], references: [id])
  version     Int
  blocks      Json     // Block tree structure
  styles      Json?    // Page-level custom CSS/variables
  status      VersionStatus @default(DRAFT)
  changelog   String?
  createdBy   String
  createdAt   DateTime @default(now())

  @@unique([pageId, version])
  @@index([pageId, status])
}

model Media {
  id          String   @id @default(cuid())
  siteId      String
  site        Site     @relation(fields: [siteId], references: [id])
  filename    String
  mimeType    String
  size        Int      // bytes
  url         String
  variants    Json     // { thumbnail: url, small: url, medium: url, large: url }
  alt         String?
  caption     String?
  folderId    String?
  metadata    Json?    // EXIF, dimensions, duration
  uploadedBy  String
  createdAt   DateTime @default(now())

  @@index([siteId, mimeType])
  @@index([siteId, folderId])
}

model User {
  id            String   @id @default(cuid())
  email         String   @unique
  passwordHash  String?
  name          String
  avatar        String?
  provider      AuthProvider @default(EMAIL)
  providerId    String?
  organizations UserOrganization[]
  lastLoginAt   DateTime?
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt
}

model Menu {
  id      String @id @default(cuid())
  siteId  String
  site    Site   @relation(fields: [siteId], references: [id])
  name    String
  slug    String
  items   Json   // Recursive menu item tree
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@unique([siteId, slug])
}

model Template {
  id          String @id @default(cuid())
  siteId      String?
  site        Site?  @relation(fields: [siteId], references: [id])
  name        String
  description String?
  thumbnail   String?
  blocks      Json   // Default block tree
  category    String
  isGlobal    Boolean @default(false) // Available to all sites
  pages       Page[]
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}

enum Plan { FREE, STARTER, PRO, ENTERPRISE }
enum SiteStatus { ACTIVE, ARCHIVED, SUSPENDED }
enum PageStatus { DRAFT, PUBLISHED, ARCHIVED }
enum VersionStatus { DRAFT, PUBLISHED, ARCHIVED }
enum AuthProvider { EMAIL, GOOGLE, GITHUB, SAML }
```

---

## 7. API Design

### 7.1 Versioning Strategy

- URL-based versioning: `/api/v1/...`
- Breaking changes increment major version
- Deprecation headers: `Sunset: <date>`, `Deprecation: true`
- Minimum 6-month support window for deprecated versions

### 7.2 Key REST Endpoints

**Authentication:**
```
POST   /api/v1/auth/register
POST   /api/v1/auth/login
POST   /api/v1/auth/refresh
POST   /api/v1/auth/logout
GET    /api/v1/auth/oauth/:provider
POST   /api/v1/auth/oauth/:provider/callback
```

**Sites:**
```
GET    /api/v1/sites                    # List user's sites
POST   /api/v1/sites                    # Create site
GET    /api/v1/sites/:siteId            # Get site details
PATCH  /api/v1/sites/:siteId            # Update site settings
DELETE /api/v1/sites/:siteId            # Archive site
POST   /api/v1/sites/:siteId/publish    # Deploy site
```

**Pages:**
```
GET    /api/v1/sites/:siteId/pages
POST   /api/v1/sites/:siteId/pages
GET    /api/v1/sites/:siteId/pages/:pageId
PATCH  /api/v1/sites/:siteId/pages/:pageId
DELETE /api/v1/sites/:siteId/pages/:pageId
POST   /api/v1/sites/:siteId/pages/:pageId/publish
POST   /api/v1/sites/:siteId/pages/:pageId/duplicate
GET    /api/v1/sites/:siteId/pages/:pageId/versions
POST   /api/v1/sites/:siteId/pages/:pageId/versions/:versionId/restore
```

**Media:**
```
GET    /api/v1/sites/:siteId/media
POST   /api/v1/sites/:siteId/media/upload-url   # Get presigned URL
POST   /api/v1/sites/:siteId/media/confirm       # Confirm upload complete
DELETE /api/v1/sites/:siteId/media/:mediaId
PATCH  /api/v1/sites/:siteId/media/:mediaId      # Update alt/caption
```

**Blocks (Page Builder):**
```
GET    /api/v1/blocks/registry           # Available block types
PUT    /api/v1/pages/:pageId/blocks      # Save block tree (autosave)
POST   /api/v1/pages/:pageId/blocks/render  # Server-render preview
```

### 7.3 GraphQL Schema (Content Delivery)

```graphql
type Query {
  site(domain: String!): Site
  page(siteId: ID!, path: String!): Page
  pages(siteId: ID!, filter: PageFilter, pagination: Pagination): PageConnection
  media(siteId: ID!, filter: MediaFilter): MediaConnection
  menu(siteId: ID!, slug: String!): Menu
  search(siteId: ID!, query: String!): SearchResults
}

type Page {
  id: ID!
  title: String!
  path: String!
  seo: SEO
  blocks: [Block!]!
  publishedAt: DateTime
}

type Block {
  id: ID!
  type: String!
  props: JSON!
  styles: JSON
  children: [Block!]
}
```

### 7.4 Response Format

All REST responses follow a consistent envelope:

```json
{
  "success": true,
  "data": { },
  "meta": {
    "page": 1,
    "perPage": 20,
    "total": 142,
    "totalPages": 8
  }
}
```

Error responses:
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Validation failed",
    "details": [
      { "field": "title", "message": "Title is required" }
    ]
  }
}
```

---

## 8. Performance Strategy

### 8.1 CDN & Edge Caching

| Content Type | Cache Strategy | TTL |
|-------------|---------------|-----|
| Published pages (HTML) | Edge cache + stale-while-revalidate | 5 min (revalidate on publish) |
| Static assets (JS/CSS) | Immutable, content-hashed filenames | 1 year |
| Media (images/video) | Edge cache with image optimization | 30 days |
| API responses | Vary by auth, short cache | 0–60s |
| GraphQL (public) | Persisted queries, edge cache | 5 min |

**Cache Invalidation:** Publish events trigger targeted purge via CDN API (Cloudflare Purge by Tag).

### 8.2 Lazy Loading & Code Splitting

- **Route-based splitting:** Each dashboard section is a separate chunk
- **Block-based splitting:** Editor blocks load on demand (only blocks used on a page are loaded)
- **Image lazy loading:** Native `loading="lazy"` + Intersection Observer for below-fold content
- **Component lazy loading:** Heavy components (charts, maps, code editors) load on first interaction

### 8.3 ISR/SSG Strategy

| Page Type | Rendering Strategy |
|-----------|-------------------|
| Published site pages | SSG at publish time, stored on CDN |
| Dynamic pages (e-commerce) | ISR with 60s revalidation |
| Dashboard/Editor | CSR (SPA, authenticated) |
| Marketing site | SSG, rebuilt on content change |

### 8.4 Database Performance

- **Connection pooling:** PgBouncer in transaction mode
- **Read replicas:** Separate read/write connections for heavy queries
- **Query optimization:** Materialized views for analytics, partial indexes
- **Redis caching layers:**
  - L1: In-memory LRU (per-instance, 100MB)
  - L2: Redis (shared, 30s–5min TTL depending on data type)
  - L3: PostgreSQL (source of truth)

### 8.5 Performance Budgets

| Metric | Target | Measurement |
|--------|--------|-------------|
| LCP (published pages) | < 1.5s | Lighthouse CI |
| FID | < 100ms | Web Vitals |
| CLS | < 0.1 | Web Vitals |
| TTI (editor) | < 3s | Custom metric |
| API p95 latency | < 200ms | APM |
| Bundle size (editor) | < 300KB gzipped | Build analysis |

---

## 9. Testing Strategy

### 9.1 Testing Pyramid

```
         ╱╲
        ╱  ╲         E2E Tests (Playwright)
       ╱    ╲        ~50 critical user journeys
      ╱──────╲
     ╱        ╲      Integration Tests (Vitest + Supertest)
    ╱          ╲     ~200 API & component integration tests
   ╱────────────╲
  ╱              ╲   Unit Tests (Vitest)
 ╱                ╲  ~1000+ pure function & component tests
╱──────────────────╲
```

### 9.2 Test Types & Tools

| Type | Tool | Scope | CI Gate |
|------|------|-------|---------|
| Unit | Vitest | Functions, utilities, validators | PR merge |
| Component | Vitest + Testing Library | UI components in isolation | PR merge |
| Integration | Vitest + Supertest | API routes, DB queries | PR merge |
| E2E | Playwright | Full user flows | Pre-deploy |
| Visual Regression | Playwright + Percy/Chromatic | UI screenshot comparison | PR merge |
| Performance | Lighthouse CI | Core Web Vitals | Pre-deploy (warning) |
| Load | k6 | API throughput & latency | Weekly scheduled |
| Security | OWASP ZAP + Snyk | Vulnerability scanning | Daily scheduled |

### 9.3 Test Infrastructure

- **Test database:** Isolated PostgreSQL per test suite (via `testcontainers`)
- **Fixtures:** Factory-based test data generation (`@faker-js/faker`)
- **Mocking:** MSW for API mocking in frontend tests
- **CI parallelization:** Tests sharded across 4 runners
- **Coverage threshold:** 80% line coverage minimum, 90% for critical paths (auth, payments)

---

## 10. DevOps & CI/CD

### 10.1 Container Strategy

```dockerfile
# Multi-stage build for API
FROM node:20-alpine AS builder
WORKDIR /app
COPY pnpm-lock.yaml package.json ./
RUN corepack enable && pnpm install --frozen-lockfile
COPY . .
RUN pnpm build --filter=api

FROM node:20-alpine AS runner
WORKDIR /app
COPY --from=builder /app/apps/api/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

### 10.2 Kubernetes Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Kubernetes Cluster                     │
├─────────────────────────────────────────────────────────┤
│  Ingress (nginx / Traefik)                              │
│       │                                                  │
│       ├── /api/*     → API Deployment (3 replicas)      │
│       ├── /graphql   → API Deployment                    │
│       ├── /ws        → WebSocket Deployment (sticky)     │
│       ├── /dashboard → Dashboard Deployment (2 replicas)│
│       └── /*         → Renderer Deployment (3 replicas) │
│                                                          │
│  Internal Services:                                      │
│  ├── PostgreSQL (StatefulSet / managed RDS)              │
│  ├── Redis Cluster (StatefulSet / ElastiCache)           │
│  ├── Meilisearch (StatefulSet)                           │
│  ├── MinIO (StatefulSet / S3)                            │
│  ├── Image Processor (Deployment, HPA)                   │
│  └── Job Worker (Deployment, KEDA-scaled)                │
│                                                          │
│  Observability:                                          │
│  ├── Prometheus + Grafana (metrics)                      │
│  ├── Loki (logs)                                         │
│  └── Tempo (traces)                                      │
└─────────────────────────────────────────────────────────┘
```

### 10.3 CI/CD Pipeline (GitHub Actions)

```yaml
# Simplified pipeline stages
on:
  pull_request: [lint, typecheck, test, build, visual-regression]
  push (main): [lint, typecheck, test, build, deploy-staging]
  release: [build, deploy-production, smoke-test, notify]
```

**Pipeline stages:**

1. **Lint & Format:** ESLint, Prettier, Stylelint (< 1 min)
2. **Type Check:** TypeScript strict mode (< 2 min)
3. **Unit & Integration Tests:** Vitest parallel (< 5 min)
4. **Build:** Turborepo cached builds (< 3 min with cache)
5. **E2E Tests:** Playwright against preview deployment (< 10 min)
6. **Deploy Staging:** Auto-deploy on main merge
7. **Deploy Production:** Manual approval gate + canary rollout
8. **Smoke Tests:** Critical path verification post-deploy

### 10.4 Environments

| Environment | Purpose | Deploy Trigger | Data |
|-------------|---------|---------------|------|
| Local | Development | Manual | Seeded fixtures |
| Preview | PR review | Per PR (Vercel/Fly preview) | Isolated DB |
| Staging | Integration testing | Push to main | Anonymized prod copy |
| Production | Live users | Release tag + approval | Real data |

---

## 11. Security

### 11.1 OWASP Top 10 Mitigations

| Risk | Mitigation |
|------|-----------|
| A01: Broken Access Control | RBAC middleware on every route, resource-level ownership checks, default-deny policy |
| A02: Cryptographic Failures | Argon2id for passwords, RS256 for JWTs, TLS 1.3 everywhere, secrets in Vault/SSM |
| A03: Injection | Parameterized queries (Prisma), Zod input validation, CSP headers, HTML sanitization (DOMPurify) |
| A04: Insecure Design | Threat modeling per feature, rate limiting on auth endpoints, account lockout |
| A05: Security Misconfiguration | Hardened Docker images (distroless), no default credentials, automated config scanning |
| A06: Vulnerable Components | Snyk/Dependabot automated scanning, pinned dependency versions, SBOM generation |
| A07: Auth Failures | MFA support, brute-force protection (progressive delays), session invalidation on password change |
| A08: Data Integrity Failures | Signed deployments, integrity checks on CDN assets (SRI), immutable infrastructure |
| A09: Logging & Monitoring | Structured logging (Pino), security event alerting, audit trail for admin actions |
| A10: SSRF | URL allowlisting for external fetches, no internal network access from user input, DNS rebinding protection |

### 11.2 Content Security Policy

```
Content-Security-Policy:
  default-src 'self';
  script-src 'self' 'nonce-{random}';
  style-src 'self' 'unsafe-inline';
  img-src 'self' data: https://*.gravinox.com https://*.cloudfront.net;
  connect-src 'self' wss://*.gravinox.com https://api.gravinox.com;
  frame-src 'self' https://*.gravinox.com;
  object-src 'none';
  base-uri 'self';
  form-action 'self';
  frame-ancestors 'self';
  upgrade-insecure-requests;
```

### 11.3 Rate Limiting

| Endpoint Category | Limit | Window | Action on Exceed |
|-------------------|-------|--------|-----------------|
| Auth (login/register) | 5 requests | 15 min | Block + CAPTCHA |
| API (authenticated) | 1000 requests | 1 min | 429 + Retry-After |
| API (unauthenticated) | 60 requests | 1 min | 429 + Retry-After |
| File upload | 50 files | 1 hour | 429 |
| Publish | 10 publishes | 1 hour | 429 |

Implementation: Redis sliding window counter via `@fastify/rate-limit` with custom key generators (user ID, IP, API key).

### 11.4 Input Sanitization & Validation

- **Request validation:** Zod schemas on every endpoint (body, params, query)
- **HTML content:** DOMPurify server-side sanitization before storage
- **File uploads:** MIME type verification (magic bytes, not just extension), virus scanning (ClamAV)
- **SQL:** Prisma parameterized queries (no raw SQL without explicit parameterization)
- **Output encoding:** Context-aware escaping in rendered HTML

### 11.5 Additional Security Measures

- **CORS:** Strict origin allowlist, no wildcard in production
- **Security headers:** HSTS, X-Content-Type-Options, X-Frame-Options, Referrer-Policy
- **Secrets management:** HashiCorp Vault or AWS Secrets Manager, rotated quarterly
- **Audit logging:** All admin actions, permission changes, and data exports logged with actor, timestamp, and IP
- **Penetration testing:** Quarterly third-party pen tests, continuous bug bounty program

---

## 12. Migration Path

### 12.1 Phase Overview

```
Phase 1 (Current)     Phase 2              Phase 3              Phase 4
Static HTML +    →    Alpine.js +     →    SvelteKit +     →    Full Platform
Vanilla JS +          Vite Build +         API Integration +    Multi-tenant +
Tailwind CDN          Tailwind JIT         Auth + DB            Commerce
                                                                
Duration: 0-3mo       Duration: 3-6mo      Duration: 6-12mo     Duration: 12-18mo
```

### 12.2 Phase 1 → Phase 2: Build System & Interactivity

**Goals:** Introduce build tooling, replace inline scripts with modules, add reactive state.

**Steps:**
1. Initialize Vite project, move HTML files to `src/`
2. Install Tailwind CSS as PostCSS plugin (replace CDN link)
3. Convert inline `<script>` tags to ES modules
4. Introduce Alpine.js for reactive UI (dropdowns, modals, forms)
5. Set up component file structure (one file per UI component)
6. Add ESLint + Prettier for code quality
7. Configure dev server with HMR

**Breaking changes:** None to end users. Internal tooling change only.

### 12.3 Phase 2 → Phase 3: Framework & Backend

**Goals:** Introduce SvelteKit, connect to real API, add authentication.

**Steps:**
1. Initialize SvelteKit project within monorepo
2. Migrate Alpine.js components to Svelte components (one at a time)
3. Set up Fastify API server with initial routes (auth, sites)
4. Configure Prisma + PostgreSQL, run initial migrations
5. Implement JWT auth flow (login, register, refresh)
6. Connect frontend to API (replace mock data with real fetches)
7. Deploy staging environment (Docker Compose → single server)
8. Migrate page builder prototype to Svelte with real persistence

**Migration strategy for components:**
```
Alpine.js component → Svelte component wrapper → Pure Svelte component
(coexist during migration via custom element bridge)
```

### 12.4 Phase 3 → Phase 4: Scale & Features

**Goals:** Multi-tenancy, collaboration, commerce, enterprise features.

**Steps:**
1. Implement organization/team model and RBAC
2. Add real-time collaboration (Yjs + WebSocket)
3. Build template marketplace
4. Add e-commerce blocks (product, cart, checkout)
5. Implement custom domain routing (wildcard SSL, DNS verification)
6. Add analytics dashboard
7. Migrate to Kubernetes (from single-server Docker)
8. Implement white-label/reseller capabilities
9. SOC 2 compliance preparation

### 12.5 Risk Mitigation

| Risk | Mitigation |
|------|-----------|
| Framework choice regret | Web Components as intermediate layer; component logic is framework-agnostic |
| Data migration issues | Schema versioning from day 1; all migrations are reversible |
| Performance regression | Lighthouse CI in pipeline; performance budgets block deploys |
| Team scaling | Monorepo allows independent team ownership of packages |
| Vendor lock-in | S3-compatible storage (not AWS-specific), self-hostable search, standard protocols |

### 12.6 Success Metrics Per Phase

| Phase | Key Metrics |
|-------|------------|
| Phase 1 | Page loads < 2s, 0 JS errors in console, Lighthouse > 90 |
| Phase 2 | Build time < 10s, HMR < 500ms, bundle < 100KB |
| Phase 3 | API p95 < 200ms, auth flow complete, 80% test coverage |
| Phase 4 | 99.9% uptime, < 3s editor load, 1000+ concurrent editors |

---

## Appendix A: Decision Records

| Decision | Choice | Alternatives Considered | Rationale |
|----------|--------|------------------------|-----------|
| Package manager | pnpm | npm, yarn, bun | Strict hoisting, disk efficiency, workspace protocol |
| ORM | Prisma | Drizzle, Knex, TypeORM | Type safety, migration tooling, schema-first |
| API framework | Fastify | Express, Hono, Koa | Performance, plugin system, schema validation |
| Frontend framework | SvelteKit | Next.js, Nuxt, Remix | Bundle size, compiler approach, DX |
| Search engine | Meilisearch | Typesense, Elasticsearch | Simplicity, typo tolerance, low resource usage |
| Real-time | Yjs + Socket.io | Automerge, Liveblocks | Mature CRDT, large community, self-hostable |
| Hosting | Kubernetes | Vercel, Fly.io, Railway | Control, multi-region, cost at scale |

---

## Appendix B: Estimated Timeline

| Milestone | Target Date | Dependencies |
|-----------|-------------|-------------|
| Phase 1 complete (static prototype) | Month 3 | Design system finalized |
| Phase 2 complete (build + Alpine.js) | Month 6 | Phase 1 |
| MVP launch (Phase 3, limited beta) | Month 12 | Phase 2, API stable |
| Public launch (Phase 4) | Month 18 | Phase 3, security audit |
| Enterprise features | Month 24 | Public launch, customer feedback |

---

*Document maintained by the Gravinox Engineering Team. Last updated: 2026-05-22.*
