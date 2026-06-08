# Gravinox CMS — System Architecture Document

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Author:** Senior System Architect  
**Status:** Draft

---

## 1. Architecture Overview

Gravinox follows a **modular monolith** architecture that evolves into bounded microservices as scale demands. This approach provides the simplicity of a monolith during early phases while maintaining clear module boundaries that enable future decomposition.

### High-Level System Topology

```
                    ┌─────────────────────────────────┐
                    │          CDN / Edge              │
                    │   (Cloudflare / Fastly)          │
                    └──────────────┬──────────────────┘
                                   │
                    ┌──────────────┴──────────────────┐
                    │        Load Balancer             │
                    └──────┬───────────────┬──────────┘
                           │               │
              ┌────────────┴───┐   ┌───────┴────────────┐
              │  Admin App     │   │  Content Delivery   │
              │  (SvelteKit)   │   │  API (Public)       │
              └────────┬───────┘   └───────┬────────────┘
                       │                   │
              ┌────────┴───────────────────┴────────────┐
              │            API Gateway                    │
              │     (Rate limiting, Auth, Routing)        │
              └────────────────────┬────────────────────┘
                                   │
    ┌──────────┬──────────┬────────┴───┬──────────┬─────────────┐
    │          │          │            │          │             │
┌───┴───┐ ┌───┴───┐ ┌────┴────┐ ┌────┴───┐ ┌───┴────┐ ┌─────┴─────┐
│ CMS   │ │ Page  │ │ Media   │ │ Auth   │ │ Site   │ │ Analytics │
│ Core  │ │Builder│ │ Service │ │Service │ │Renderer│ │ Service   │
└───┬───┘ └───┬───┘ └────┬────┘ └────┬───┘ └───┬────┘ └─────┬─────┘
    │         │          │           │         │             │
    └─────────┴──────────┴───────────┴─────────┴─────────────┘
                                   │
              ┌────────────────────┴────────────────────┐
              │              Data Layer                   │
              │  PostgreSQL │ Redis │ S3 │ Meilisearch   │
              └────────────────────────────────────────┘
```

---

## 2. Architecture Decision Records (ADRs)

### ADR-001: Modular Monolith First, Microservices Later

**Status:** Accepted  
**Context:** Team is small (4-8 engineers). Microservices add operational complexity (networking, deployment, observability) that slows early iteration.  
**Decision:** Start as a modular monolith with clear module boundaries (separate directories, defined interfaces, no cross-module DB access). Decompose into services when a module needs independent scaling or a different tech stack.  
**Consequences:** Faster development velocity in Phase 1-2. Must maintain discipline on module boundaries. Extraction cost is manageable if interfaces are clean.

### ADR-002: Multi-Tenant Shared Database with Row-Level Security

**Status:** Accepted  
**Context:** Separate databases per tenant don't scale operationally for thousands of tenants. Schema-per-tenant adds migration complexity.  
**Decision:** Single PostgreSQL database with `org_id` on all tenant-scoped tables. PostgreSQL Row-Level Security (RLS) policies enforce isolation at the database level.  
**Consequences:** Simpler operations, single migration path. Must ensure RLS policies are correct (security-critical). Noisy-neighbor risk mitigated by connection pooling and query timeouts.

### ADR-003: Event-Driven Communication Between Modules

**Status:** Accepted  
**Context:** Modules need to react to each other's actions (e.g., page published → invalidate CDN cache, media deleted → update referencing pages).  
**Decision:** Internal event bus (in-process for monolith, Redis pub/sub for distributed). Events are typed, versioned, and logged. Consumers are idempotent.  
**Consequences:** Loose coupling between modules. Eventual consistency is acceptable for non-critical paths. Event store enables audit trail and replay.

### ADR-004: Edge-First Rendering Strategy

**Status:** Accepted  
**Context:** Published sites must load fast globally. Server-side rendering from origin adds latency for distant users.  
**Decision:** Published pages are pre-rendered to static HTML + JSON at publish time. Served from CDN edge. Dynamic elements (personalization, A/B tests) hydrate client-side. ISR for frequently-updated pages.  
**Consequences:** Sub-100ms TTFB globally for published content. Publish step takes 2-5 seconds (acceptable). Dynamic features require client-side JS.

---

## 3. System Components

### 3.1 CMS Core
- Content CRUD operations
- Content type definitions and validation
- Version control (append-only versions table)
- Publishing workflow (draft → review → published)
- Content search and filtering

### 3.2 Page Builder Engine
- Component registry (schema definitions)
- Render pipeline (JSON → HTML)
- Drag-and-drop state management
- Template system (pre-built page layouts)
- Component marketplace integration

### 3.3 Media Service
- Upload handling (multipart, presigned URLs)
- Image processing (resize, crop, format conversion)
- CDN integration (cache invalidation)
- Metadata extraction (EXIF, dimensions)
- Storage abstraction (S3, GCS, Azure Blob)

### 3.4 Auth Service
- Identity management (email/password, OAuth2)
- Session management (Redis-backed)
- Role-based access control (RBAC)
- API key management (for headless access)
- Future: SAML/SSO, SCIM provisioning

### 3.5 Site Renderer
- Static site generation (at publish time)
- Server-side rendering (for preview)
- Incremental static regeneration
- Theme/skin application
- SEO metadata injection

### 3.6 Analytics Service
- Page view tracking (privacy-respecting)
- Content performance metrics
- User behavior aggregation
- Dashboard data API
- Export capabilities

### 3.7 Plugin/Extension Runtime
- Sandboxed execution environment
- Plugin lifecycle management (install, enable, disable, uninstall)
- Hook system (before/after events)
- UI extension points (admin panels, builder blocks)
- Resource limits per plugin

### 3.8 Marketplace Service
- Template/plugin listing and discovery
- Review and rating system
- Payment processing (Stripe Connect)
- Version management and updates
- Quality assurance pipeline

---

## 4. Data Architecture

### 4.1 Database Strategy

**PostgreSQL** as the primary data store:
- JSONB columns for flexible content (page builder JSON, settings)
- Relational structure for core entities (users, sites, pages)
- Row-Level Security for tenant isolation
- Partitioning on `created_at` for large tables (page_versions, analytics)

### 4.2 Caching Layers

```
L1: Application memory (LRU, 64MB) — Component registry, config
L2: Redis (cluster mode) — Sessions, query results, rate limits
L3: CDN edge cache — Published pages, media assets, API responses
```

### Cache Invalidation Strategy
- **Published content:** Purge CDN on publish via API
- **Admin data:** Short TTL (60s) + event-driven invalidation
- **Sessions:** Redis TTL with sliding expiration
- **Media:** Immutable URLs (content-addressed), infinite cache

### 4.3 Event Store

All significant actions produce events stored in an append-only table:

```sql
CREATE TABLE events (
  id BIGSERIAL PRIMARY KEY,
  org_id UUID NOT NULL,
  event_type TEXT NOT NULL,      -- 'page.published', 'media.uploaded'
  aggregate_id UUID NOT NULL,    -- ID of the affected entity
  payload JSONB NOT NULL,        -- Event-specific data
  actor_id UUID,                 -- User who triggered
  created_at TIMESTAMPTZ DEFAULT now()
);
CREATE INDEX idx_events_org_type ON events(org_id, event_type, created_at);
```

Uses: Audit trail, event replay, analytics, debugging.

### 4.4 Content Delivery Pipeline

```
Author saves page → Store version in DB → 
Publish triggered → Render to HTML → 
Upload to CDN origin → Purge edge cache → 
Edge serves to visitors (< 50ms TTFB)
```

---

## 5. Scalability Strategy

### 5.1 Horizontal Scaling

| Component | Scaling Trigger | Strategy |
|-----------|----------------|----------|
| API servers | CPU > 70% or p95 latency > 200ms | HPA (Kubernetes) |
| WebSocket servers | Connection count > 10K per pod | Add pods, sticky sessions |
| Background workers | Queue depth > 1000 | Scale worker replicas |
| Database | Read load > 80% capacity | Add read replicas |

### 5.2 Database Scaling Path

1. **Phase 1-2:** Single primary + 1 read replica
2. **Phase 3:** Primary + 2 read replicas + pgBouncer connection pooling
3. **Phase 4:** Logical partitioning by org_id ranges
4. **Phase 5:** Citus for distributed PostgreSQL (if needed)

### 5.3 CDN & Edge

- All published content served from edge (Cloudflare Workers or Fastly Compute)
- Edge functions for personalization (geo, device, A/B variant)
- Media served via CDN with automatic format negotiation (WebP/AVIF)
- API responses cached at edge with `stale-while-revalidate`

### 5.4 Async Processing

Queue-based processing for:
- Image resizing and optimization
- Static site generation
- Email sending
- Webhook delivery
- Search index updates
- Analytics aggregation

---

## 6. Multi-Tenancy Model

### Isolation Layers

```
Layer 1: Network — Tenant-specific subdomains, API keys
Layer 2: Application — Middleware injects tenant context, all queries scoped
Layer 3: Database — RLS policies enforce row-level isolation
Layer 4: Storage — Tenant-prefixed S3 keys (/org_id/media/...)
```

### Resource Limits by Tier

| Resource | Starter | Pro | Business | Enterprise |
|----------|---------|-----|----------|-----------|
| Sites | 1 | 3 | 10 | Unlimited |
| Pages per site | 5 | Unlimited | Unlimited | Unlimited |
| Storage | 500MB | 5GB | 25GB | Custom |
| API requests/month | 10K | 100K | 1M | Custom |
| Bandwidth | 1GB | 10GB | 100GB | Custom |
| Team members | 1 | 3 | 10 | Unlimited |

### Data Partitioning

- All tables include `org_id` column
- RLS policy: `USING (org_id = current_setting('app.current_org')::uuid)`
- Application sets `app.current_org` on every connection from pool
- Cross-tenant queries impossible at DB level

---

## 7. Security Architecture

### 7.1 Zero-Trust Principles
- No implicit trust between services (mTLS in production)
- Every request authenticated and authorized
- Least-privilege access for all service accounts
- Network segmentation (private subnets for DB, cache)

### 7.2 Encryption
- **At rest:** AES-256 for database (RDS encryption), S3 SSE
- **In transit:** TLS 1.3 everywhere, HSTS headers
- **Application-level:** Sensitive fields encrypted before storage (API keys, tokens)

### 7.3 Secret Management
- HashiCorp Vault (or AWS Secrets Manager)
- Secrets injected as environment variables at deploy time
- Rotation policy: 90 days for service credentials
- No secrets in code, config files, or container images

### 7.4 Compliance

| Standard | Phase | Requirements |
|----------|-------|-------------|
| GDPR | Phase 1 | Data export, deletion, consent management |
| POPIA | Phase 1 | SA-specific data protection compliance |
| SOC 2 Type I | Phase 3 | Security controls documented |
| SOC 2 Type II | Phase 4 | Controls audited over 6 months |
| HIPAA | Phase 5 | BAA available, PHI handling (if needed) |

---

## 8. Deployment Architecture

### Kubernetes Cluster Topology

```
Production Cluster (EKS / GKE)
├── Namespace: gravinox-prod
│   ├── Deployment: api (3 replicas, HPA)
│   ├── Deployment: web (2 replicas)
│   ├── Deployment: renderer (2 replicas)
│   ├── Deployment: workers (2 replicas)
│   ├── StatefulSet: websocket (2 replicas, sticky)
│   ├── CronJob: analytics-aggregation (hourly)
│   └── CronJob: backup (daily)
├── Namespace: gravinox-data
│   ├── PostgreSQL (managed: RDS/CloudSQL)
│   ├── Redis (managed: ElastiCache/Memorystore)
│   └── Meilisearch (StatefulSet, 1 replica)
└── Namespace: gravinox-infra
    ├── Ingress Controller (nginx)
    ├── Cert Manager (Let's Encrypt)
    └── External Secrets Operator
```

### CI/CD Pipeline

```
Code Push → GitHub Actions:
  1. Lint + Type Check (parallel)
  2. Unit Tests (parallel)
  3. Build Docker images
  4. Push to container registry
  5. Deploy to staging (auto)
  6. Integration + E2E tests against staging
  7. Manual approval gate
  8. Blue-green deploy to production
  9. Smoke tests
  10. Traffic shift (canary 10% → 50% → 100%)
```

### Disaster Recovery

| Metric | Target |
|--------|--------|
| RPO (Recovery Point Objective) | < 5 minutes |
| RTO (Recovery Time Objective) | < 30 minutes |

**Strategy:**
- Database: Continuous WAL archiving to S3, point-in-time recovery
- Media: S3 cross-region replication
- Config: Infrastructure as Code (Terraform), GitOps
- Failover: Multi-AZ deployment, automated failover for managed services

---

## 9. Integration Architecture

### External Integration Patterns

| Pattern | Use Case | Implementation |
|---------|----------|---------------|
| **Webhooks** | Notify external systems of events | HTTP POST with retry (3x exponential backoff) |
| **REST API** | Third-party content consumption | Versioned API with API keys |
| **GraphQL** | Flexible content queries | Mercurius with schema stitching |
| **SDK** | Developer integration | TypeScript, Python, Go SDKs |
| **Zapier/n8n** | No-code integrations | Trigger + Action definitions |

### Webhook Event Catalog
```
page.created, page.updated, page.published, page.deleted
media.uploaded, media.deleted
site.created, site.settings_updated
user.invited, user.role_changed
form.submitted (future)
order.placed (future, commerce)
```

---

## 10. Observability

### Three Pillars

| Pillar | Tool | Purpose |
|--------|------|---------|
| **Logging** | Grafana Loki | Structured JSON logs, correlation IDs |
| **Metrics** | Prometheus + Grafana | System and business metrics |
| **Tracing** | OpenTelemetry + Tempo | Request flow across services |

### Key SLIs (Service Level Indicators)

| SLI | SLO | Measurement |
|-----|-----|-------------|
| Availability | 99.95% | Successful responses / total requests |
| Latency (API) | p95 < 200ms | Request duration histogram |
| Latency (published pages) | p95 < 100ms | CDN edge response time |
| Error rate | < 0.1% | 5xx responses / total responses |
| Data durability | 99.999999% | No data loss events |

### Alerting Severity Levels

| Level | Response Time | Example |
|-------|--------------|---------|
| P1 Critical | 5 minutes | Service down, data loss risk |
| P2 High | 30 minutes | Degraded performance, partial outage |
| P3 Medium | 4 hours | Non-critical feature broken |
| P4 Low | Next business day | Cosmetic issue, minor bug |

---

## 11. Capacity Planning

### Year 1 Projections

| Metric | Month 6 | Month 12 |
|--------|---------|----------|
| Registered users | 5,000 | 20,000 |
| Active sites | 1,000 | 5,000 |
| Pages served/day | 500K | 5M |
| API requests/day | 200K | 2M |
| Media storage | 100GB | 1TB |
| Database size | 10GB | 50GB |

### Infrastructure Cost Estimate (Year 1)

| Service | Monthly Cost |
|---------|-------------|
| Kubernetes cluster (3 nodes) | $600 |
| PostgreSQL (managed, multi-AZ) | $400 |
| Redis (managed) | $150 |
| S3 storage + transfer | $200 |
| CDN (Cloudflare Pro) | $200 |
| Monitoring (Grafana Cloud) | $100 |
| CI/CD (GitHub Actions) | $100 |
| **Total** | **~$1,750/month** |

---

## 12. Technology Radar

### Adopt (Use in production)
- PostgreSQL, Redis, Tailwind CSS, Vite, Fastify, Docker, Kubernetes

### Trial (Use in non-critical paths)
- SvelteKit, Meilisearch, Yjs (collaboration), BullMQ

### Assess (Evaluate for future use)
- Cloudflare Workers (edge compute), Turso (edge SQLite), Drizzle ORM

### Hold (Do not adopt yet)
- Microservices (premature), GraphQL subscriptions (WebSocket sufficient), Blockchain (no use case)

---

## 13. Roadmap Alignment — Architecture Evolution

| Phase | Architecture State |
|-------|-------------------|
| **Phase 1** (Foundation) | Static HTML + Tailwind → Single Fastify server + PostgreSQL |
| **Phase 2** (Growth) | SvelteKit frontend + API server + Redis + S3 |
| **Phase 3** (Scale) | Modular monolith with clear boundaries, CDN delivery, worker queues |
| **Phase 4** (Enterprise) | Extract Auth + Media as independent services, multi-region |
| **Phase 5** (Platform) | Full service mesh, plugin runtime isolation, edge compute |

---

*Architecture decisions are revisited quarterly. This document is the source of truth for system design.*
