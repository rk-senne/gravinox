# Gravinox CMS — Technology Stack

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Status:** Approved

---

## Stack Summary

```
Frontend:    Tailwind CSS 4 → Alpine.js → SvelteKit
Backend:     Node.js 22 + Fastify + Mercurius (GraphQL)
Database:    PostgreSQL 16 + Redis 7
Search:      Meilisearch
Storage:     S3-compatible (Cloudflare R2)
Real-time:   Yjs + WebSocket
Infra:       Docker → Kubernetes (EKS) + Terraform
CDN:         Cloudflare
CI/CD:       GitHub Actions → ArgoCD
Monitoring:  Prometheus + Grafana + Loki + Tempo
```

---

## Frontend

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| **Styling** | Tailwind CSS | 4.x | Utility-first CSS, design tokens, JIT compilation |
| **Interactivity (Phase 1)** | Alpine.js | 3.x | Lightweight reactivity, no build step needed |
| **Framework (Phase 2+)** | SvelteKit | 2.x | Full-stack framework, SSR/SSG, file-based routing |
| **Build Tool** | Vite | 6.x | Fast HMR, native ESM, Tailwind plugin |
| **State (Phase 2+)** | Svelte Stores | — | Reactive state management |
| **Drag & Drop** | Custom (HTML DnD API) | — | Page builder interactions |
| **Rich Text** | TipTap | 2.x | Inline content editing |
| **Icons** | Lucide | — | Consistent icon set (SVG) |

### Why These Choices

- **Tailwind over Bootstrap/custom CSS:** Utility-first scales better with component libraries, purges unused CSS, integrates with design tokens from Figma
- **Alpine.js over React/Vue (Phase 1):** Zero build step, progressive enhancement, tiny footprint (15KB), easy to replace later
- **SvelteKit over Next.js/Nuxt (Phase 2+):** Smallest bundle sizes, best runtime performance, less boilerplate, native SSR without framework overhead

---

## Backend

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| **Runtime** | Node.js | 22 LTS | JavaScript runtime, TypeScript support |
| **Framework** | Fastify | 5.x | HTTP server, schema validation, plugin system |
| **API (Admin)** | REST | v1 | CRUD operations, file uploads |
| **API (Delivery)** | GraphQL (Mercurius) | — | Flexible content queries for headless consumers |
| **Auth** | Lucia Auth → Custom | — | Sessions, OAuth2, future SAML/SSO |
| **Validation** | Zod | 3.x | Runtime type checking, request/response schemas |
| **ORM** | Drizzle | — | Type-safe SQL, migrations, lightweight |
| **Queue** | BullMQ | 5.x | Background jobs, scheduled tasks, retries |
| **Real-time** | Yjs + ws | — | CRDT-based multiplayer collaboration |
| **Email** | Resend | — | Transactional emails |

### Why These Choices

- **Fastify over Express:** 2-3x faster, built-in schema validation, better plugin architecture, TypeScript-first
- **Drizzle over Prisma:** Lighter weight, SQL-like syntax, better performance, no binary engine
- **Mercurius over Apollo:** Native Fastify integration, better performance, simpler setup
- **BullMQ over custom:** Battle-tested, Redis-backed, dashboard UI, retry/backoff built-in

---

## Database & Storage

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| **Primary DB** | PostgreSQL | 16 | Relational data, JSONB for flexible content, RLS for multi-tenancy |
| **Cache** | Redis | 7 | Session store, query cache, pub/sub, job queue backend |
| **Search** | Meilisearch | 1.10+ | Full-text search, typo-tolerant, instant results |
| **Object Storage** | Cloudflare R2 / AWS S3 | — | Media files, backups, static assets |
| **File Processing** | Sharp | — | Image resize, crop, format conversion (WebP/AVIF) |

### Why These Choices

- **PostgreSQL over MySQL/MongoDB:** JSONB gives document flexibility with relational guarantees, RLS for multi-tenancy, mature ecosystem
- **Redis over Memcached:** Pub/sub for events, data structures for queues, persistence option
- **Meilisearch over Elasticsearch:** 10x easier to operate, fast enough for CMS search, typo-tolerant out of box
- **Cloudflare R2 over AWS S3:** Zero egress fees, S3-compatible API, pairs with Cloudflare CDN

---

## Infrastructure

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Containerization** | Docker | Consistent builds, local dev parity |
| **Orchestration** | Kubernetes (EKS) | Auto-scaling, self-healing, rolling deploys (Stage 3+) |
| **CDN** | Cloudflare | Edge caching, DDoS protection, Workers for edge compute |
| **DNS** | Cloudflare | Fast propagation, DNSSEC |
| **SSL** | Cloudflare / Let's Encrypt | Automatic certificate management |
| **IaC** | Terraform | Infrastructure provisioning, multi-environment |
| **Secret Management** | AWS Secrets Manager / Vault | Credential storage, rotation |
| **CI/CD** | GitHub Actions | Build, test, push images |
| **GitOps** | ArgoCD | Kubernetes deployment, drift detection (Stage 3+) |
| **Registry** | GitHub Container Registry (GHCR) | Docker image storage |

### Infrastructure by Stage

| Stage | Compute | Database | Deploy Method |
|-------|---------|----------|---------------|
| 1 (MVP) | Single VPS | PostgreSQL on same server | SSH + Docker Compose |
| 2 (Growth) | 2 servers + LB | Managed RDS | Docker + rolling restart |
| 3 (Scale) | Kubernetes (3 nodes) | RDS Multi-AZ + replicas | ArgoCD GitOps |
| 4 (Enterprise) | Multi-region K8s | Cross-region replicas | ArgoCD multi-cluster |
| 5 (Platform) | Global K8s + Edge | Distributed (Citus) | Canary + feature flags |

---

## Observability

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Metrics** | Prometheus | System and application metrics collection |
| **Dashboards** | Grafana | Visualization, alerting rules |
| **Logs** | Grafana Loki | Structured log aggregation, correlation IDs |
| **Tracing** | OpenTelemetry + Tempo | Distributed request tracing |
| **Error Tracking** | Sentry | Frontend + backend error capture |
| **Uptime** | Cloudflare Health Checks | External availability monitoring |
| **APM** | Custom (OpenTelemetry) | Performance profiling |

---

## Development Tools

| Tool | Purpose |
|------|---------|
| **TypeScript** | Type safety across frontend and backend |
| **ESLint** | Code linting, consistent style |
| **Prettier** | Code formatting |
| **Vitest** | Unit + integration testing |
| **Playwright** | End-to-end testing |
| **Husky + lint-staged** | Pre-commit hooks |
| **Changesets** | Version management (monorepo) |
| **Turborepo** | Monorepo build orchestration |

---

## Security Tools

| Tool | Purpose |
|------|---------|
| **Helmet.js** | HTTP security headers |
| **DOMPurify** | XSS prevention for rich text |
| **bcrypt** | Password hashing |
| **CSRF tokens** | Cross-site request forgery prevention |
| **Snyk** | Dependency vulnerability scanning |
| **Cloudflare WAF** | Web application firewall |
| **Rate limiting** | Built into Fastify (per-route) |

---

## Version Pinning Policy

- **Major versions:** Pinned, upgrade quarterly after testing
- **Minor versions:** Auto-update in CI, manual review
- **Patch versions:** Auto-update (security fixes)
- **Lock file:** `package-lock.json` committed, exact versions in production

---

## Technology Radar

### Adopt (using now or next)
Tailwind CSS, Vite, PostgreSQL, Redis, Docker, Cloudflare, GitHub Actions

### Trial (evaluating for near-term use)
SvelteKit, Fastify, Meilisearch, Drizzle, BullMQ, Yjs

### Assess (watching for future phases)
Cloudflare Workers, Citus (distributed PG), ClickHouse (analytics), Kafka (event streaming)

### Hold (not adopting)
- WordPress/PHP — legacy architecture
- MongoDB — not needed with PostgreSQL JSONB
- GraphQL subscriptions — WebSocket sufficient
- Microservices (Phase 1-2) — premature complexity
- Kubernetes (Phase 1-2) — overkill for early scale

---

*Stack decisions are reviewed quarterly. Changes require an ADR (Architecture Decision Record).*
