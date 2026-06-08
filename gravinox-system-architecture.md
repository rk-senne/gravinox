# Gravinox CMS — System Architecture Document

**Version:** 1.0  
**Date:** 2026-05-22  
**Author:** System Architecture Team  
**Status:** Living Document  
**Classification:** Internal — Engineering

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Architecture Decision Records](#2-architecture-decision-records-adrs)
3. [System Components](#3-system-components)
4. [Data Architecture](#4-data-architecture)
5. [Scalability Strategy](#5-scalability-strategy)
6. [Multi-tenancy Model](#6-multi-tenancy-model)
7. [Security Architecture](#7-security-architecture)
8. [Deployment Architecture](#8-deployment-architecture)
9. [Integration Architecture](#9-integration-architecture)
10. [Observability](#10-observability)
11. [Capacity Planning](#11-capacity-planning)
12. [Technology Radar](#12-technology-radar)
13. [Roadmap Alignment](#13-roadmap-alignment)

---

## 1. Architecture Overview

### High-Level System Description

Gravinox CMS is designed as a **modular monolith** that evolves into targeted microservices as scale demands. The system serves millions of tenant sites with sub-100ms response times at the edge.

### System Topology

```
┌─────────────────────────────────────────────────────────────────────┐
│                         EDGE LAYER (CDN)                            │
│   Cloudflare Workers / AWS CloudFront Functions                     │
│   - Static asset delivery                                           │
│   - Edge-side rendering (ISR)                                       │
│   - DDoS protection & WAF                                           │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────────┐
│                       API GATEWAY LAYER                              │
│   Kong / AWS API Gateway                                            │
│   - Rate limiting, auth token validation                            │
│   - Request routing, tenant resolution                              │
│   - API versioning                                                  │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────────┐
│                    APPLICATION LAYER                                  │
│  ┌────────────┐ ┌────────────┐ ┌────────────┐ ┌────────────┐       │
│  │  CMS Core  │ │Page Builder│ │   Media    │ │    Auth    │       │
│  │  Module    │ │  Engine    │ │  Service   │ │  Service   │       │
│  └────────────┘ └────────────┘ └────────────┘ └────────────┘       │
│  ┌────────────┐ ┌────────────┐ ┌────────────┐ ┌────────────┐       │
│  │   Site     │ │ Analytics  │ │  Plugin    │ │Marketplace │       │
│  │ Renderer   │ │  Service   │ │  Runtime   │ │  Service   │       │
│  └────────────┘ └────────────┘ └────────────┘ └────────────┘       │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────────┐
│                      DATA LAYER                                       │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐               │
│  │PostgreSQL│ │  Redis   │ │   S3     │ │  Kafka   │               │
│  │ (Primary)│ │ (Cache)  │ │ (Media)  │ │ (Events) │               │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘               │
└─────────────────────────────────────────────────────────────────────┘
```

### Design Principles

- **Module boundaries = future service boundaries** — each module has its own domain, API contract, and data ownership
- **Edge-first** — render as close to the user as possible
- **Event-driven** — modules communicate via domain events, enabling eventual consistency
- **Tenant-aware by default** — every request carries tenant context; isolation is enforced at every layer
- **API-first** — all functionality exposed via versioned APIs before any UI is built

---

## 2. Architecture Decision Records (ADRs)

### ADR-001: Modular Monolith First, Microservices Later

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-01-15 |
| **Deciders** | CTO, VP Engineering, Lead Architects |

**Context:**  
Gravinox is a greenfield project with a small-to-medium engineering team (15–30 engineers in Year 1). Premature microservices decomposition introduces operational complexity (service mesh, distributed tracing, data consistency) that slows velocity when the domain boundaries are still being discovered.

**Decision:**  
Build a modular monolith with strict module boundaries enforced via:
- Separate Gradle/Maven modules per domain
- Module-internal databases accessed only through the owning module's API
- Inter-module communication via an in-process event bus (migrateable to Kafka)
- No direct cross-module database joins

**Consequences:**
- ✅ Faster iteration in early phases
- ✅ Single deployment unit simplifies CI/CD and debugging
- ✅ Module boundaries can be validated before extraction
- ⚠️ Requires discipline to maintain module isolation
- ⚠️ Vertical scaling limits will eventually force extraction of hot modules (Media, Renderer)

**Extraction Triggers:**
- Module requires independent scaling (>3x traffic differential)
- Module requires different deployment cadence (>2 deploys/day independently)
- Team ownership boundaries solidify (>2 teams owning separate modules)

---

### ADR-002: Multi-Tenant Architecture (Shared DB with Tenant Isolation)

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-01-20 |
| **Deciders** | CTO, Data Architect, Security Lead |

**Context:**  
Gravinox must support millions of tenant sites. A database-per-tenant model is operationally infeasible at this scale. A shared-everything model risks noisy-neighbor problems and data leakage.

**Decision:**  
Adopt a **shared database, shared schema** model with **Row-Level Security (RLS)** in PostgreSQL:
- Every table includes a `tenant_id` column
- PostgreSQL RLS policies enforce tenant isolation at the database level
- Application-level middleware sets `current_setting('app.current_tenant')` per request
- Connection pooling (PgBouncer) with tenant-aware session variables
- Enterprise/high-value tenants can be promoted to dedicated schema or database (silo model)

**Tenant Tiers:**

| Tier | Isolation | Use Case |
|------|-----------|----------|
| Free/Starter | Shared pool, RLS | Millions of small sites |
| Professional | Shared DB, dedicated connection pool | Mid-market |
| Enterprise | Dedicated schema or database | Large orgs, compliance needs |

**Consequences:**
- ✅ Efficient resource utilization for millions of tenants
- ✅ Single schema migration path for shared tenants
- ✅ RLS provides defense-in-depth beyond application logic
- ⚠️ Complex migration path when promoting tenants between tiers
- ⚠️ Query performance requires careful indexing on `tenant_id`

---

### ADR-003: Event-Driven Communication

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-02-01 |
| **Deciders** | Lead Architects, Platform Team |

**Context:**  
Modules need to react to changes in other modules (e.g., content published → site re-rendered → CDN invalidated → analytics notified). Synchronous coupling creates cascading failures and tight dependencies.

**Decision:**  
Adopt an event-driven architecture:
- **Phase 1 (Monolith):** In-process event bus (Spring ApplicationEvents / custom EventBus)
- **Phase 2 (Scale):** Apache Kafka as the backbone for inter-service events
- **Event Schema:** CloudEvents specification with Avro/JSON Schema registry
- **Patterns:** Event sourcing for content versioning; CQRS for read-heavy paths (site rendering)

**Key Domain Events:**

| Event | Producer | Consumers |
|-------|----------|-----------|
| `content.published` | CMS Core | Site Renderer, Analytics, CDN Invalidator |
| `media.uploaded` | Media Service | CMS Core, CDN, Thumbnail Generator |
| `site.deployed` | Site Renderer | Analytics, Notification Service |
| `user.registered` | Auth Service | CMS Core, Email Service, Analytics |
| `plugin.installed` | Marketplace | Plugin Runtime, Billing |

**Consequences:**
- ✅ Loose coupling between modules
- ✅ Natural audit trail via event log
- ✅ Enables replay and reprocessing
- ⚠️ Eventual consistency requires careful UX design
- ⚠️ Event schema evolution must be managed (backward compatibility)

---

### ADR-004: Edge-First Rendering Strategy

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-02-10 |
| **Deciders** | CTO, Frontend Architect, Platform Team |

**Context:**  
CMS-rendered sites must load in <1s globally. Origin-based rendering adds latency for geographically distributed users. Competitors (Vercel, Netlify) have set expectations for edge-delivered content.

**Decision:**  
Implement a three-tier rendering strategy:

1. **Static Site Generation (SSG):** Pre-render pages at build time; serve from CDN edge. Default for marketing sites.
2. **Incremental Static Regeneration (ISR):** Stale-while-revalidate pattern; pages regenerated in background on content change. Default for blogs/content sites.
3. **Server-Side Rendering (SSR):** On-demand rendering at edge workers for dynamic/personalized content. Used for e-commerce, dashboards.

**Rendering Pipeline:**
```
Content Change → Build Queue → Render Worker → Edge Cache Invalidation → CDN Propagation
                                    ↓
                          Asset Optimization (images, CSS, JS)
```

**Edge Runtime:**
- Cloudflare Workers (primary) / AWS Lambda@Edge (secondary)
- V8 isolates for sub-millisecond cold starts
- Edge KV store for tenant configuration and routing

**Consequences:**
- ✅ Sub-100ms TTFB globally for static/ISR content
- ✅ Reduced origin load (90%+ requests served from edge)
- ✅ Cost-efficient at scale (pay-per-request at edge)
- ⚠️ Edge runtime limitations (no filesystem, limited CPU time)
- ⚠️ Cache invalidation complexity across global PoPs

---

## 3. System Components

### 3.1 CMS Core

**Responsibility:** Content lifecycle management — create, read, update, delete, version, and publish structured content.

**Key Capabilities:**
- **Content Modeling:** Dynamic schema definition (content types, fields, validations)
- **Versioning:** Full version history with diff, rollback, and branching (draft/published/scheduled)
- **Workflow Engine:** Configurable approval workflows (draft → review → approved → published)
- **Localization:** Multi-language content with fallback chains
- **Content API:** RESTful and GraphQL endpoints for headless consumption

**Data Model:**
```
content_types → defines schema (fields, validations, relationships)
content_entries → actual content instances (JSON document per entry)
content_versions → immutable version snapshots (event-sourced)
content_workflows → state machine definitions and transitions
```

**Technology:**
- PostgreSQL with JSONB for flexible content storage
- Event sourcing for version history (append-only event log)
- Full-text search via PostgreSQL tsvector + Elasticsearch for advanced queries

---

### 3.2 Page Builder Engine

**Responsibility:** Visual page composition using a component-based architecture with real-time preview.

**Key Capabilities:**
- **Component Registry:** Typed component catalog (text, image, video, form, custom)
- **Layout Engine:** Grid/flex-based responsive layout system
- **Render Pipeline:** Component tree → HTML/CSS/JS output with optimization
- **Theme System:** Inheritable design tokens (colors, typography, spacing)
- **Collaboration:** Real-time multi-user editing via CRDTs (Yjs)

**Architecture:**
```
┌─────────────────────────────────────────────┐
│           Page Builder Frontend              │
│  (React + Yjs CRDT for collaboration)       │
└──────────────────────┬──────────────────────┘
                       │ WebSocket + REST
┌──────────────────────▼──────────────────────┐
│           Component Registry                 │
│  - Built-in components (50+)                │
│  - Third-party components (marketplace)     │
│  - Custom components (tenant-defined)       │
└──────────────────────┬──────────────────────┘
                       │
┌──────────────────────▼──────────────────────┐
│           Render Pipeline                    │
│  Component Tree → AST → Optimized Output    │
│  - Tree shaking unused CSS/JS              │
│  - Image optimization directives           │
│  - Critical CSS extraction                 │
└─────────────────────────────────────────────┘
```

---

### 3.3 Media Service

**Responsibility:** Upload, store, transform, and deliver media assets globally.

**Key Capabilities:**
- **Upload:** Resumable uploads (tus protocol), drag-and-drop, bulk import
- **Storage:** S3-compatible object storage with lifecycle policies
- **Transformation:** On-the-fly image resizing, format conversion (WebP/AVIF), video transcoding
- **CDN Delivery:** Signed URLs with edge caching, responsive image srcsets
- **DAM Features:** Tagging, folders, search, usage tracking

**Architecture:**
```
Upload → Virus Scan → S3 Storage → Event: media.uploaded
                                         ↓
                              Transformation Queue (SQS/Kafka)
                                         ↓
                              Generate variants (thumbnails, responsive sizes)
                                         ↓
                              CDN Edge Cache (CloudFront/Cloudflare)
```

**Limits by Tier:**

| Tier | Storage | Max File Size | Bandwidth |
|------|---------|---------------|-----------|
| Free | 500 MB | 10 MB | 1 GB/mo |
| Pro | 50 GB | 100 MB | 100 GB/mo |
| Enterprise | Unlimited | 5 GB | Unlimited |

---

### 3.4 Auth Service

**Responsibility:** Identity management, authentication, authorization, and session management.

**Key Capabilities:**
- **Identity Providers:** Email/password, OAuth 2.0 (Google, GitHub, Microsoft), SAML 2.0, OIDC
- **MFA:** TOTP, WebAuthn/FIDO2, SMS (deprecated path)
- **Session Management:** JWT access tokens (15min) + opaque refresh tokens (30 days)
- **RBAC:** Role-based access control with tenant-scoped permissions
- **API Keys:** Scoped API keys for headless/programmatic access

**Authorization Model:**
```
Tenant → Organization → Workspace → Project → Resource
                ↓
        Roles: Owner, Admin, Editor, Viewer, Custom
                ↓
        Permissions: content.publish, media.upload, site.deploy, etc.
```

**Technology:**
- Custom auth service built on proven primitives (bcrypt/argon2, JWT RS256)
- Redis for session store and rate limiting
- Integration with external IdPs via OIDC/SAML adapters

---

### 3.5 Site Renderer

**Responsibility:** Transform content + templates into deployable sites using SSG, SSR, or ISR strategies.

**Key Capabilities:**
- **Build System:** Incremental builds (only re-render changed pages)
- **SSG:** Full static generation for content sites (output: HTML + assets)
- **SSR:** On-demand rendering for dynamic pages (edge workers)
- **ISR:** Background regeneration with stale-while-revalidate semantics
- **Preview:** Instant preview of draft content without full rebuild

**Render Pipeline:**
```
1. Content fetch (from CMS Core via internal API)
2. Template resolution (theme + page builder output)
3. Component rendering (server components → HTML)
4. Asset optimization (CSS/JS bundling, image optimization)
5. Output generation (HTML files or edge-deployable bundles)
6. Deployment (push to CDN / edge KV store)
7. Cache invalidation (targeted purge of changed URLs)
```

**Performance Targets:**
- Full site rebuild (1000 pages): <60 seconds
- Incremental rebuild (single page): <3 seconds
- ISR revalidation: <5 seconds
- SSR response time: <50ms at edge

---

### 3.6 Analytics Service

**Responsibility:** Privacy-respecting site analytics, business metrics, and usage tracking.

**Key Capabilities:**
- **Page Analytics:** Views, unique visitors, bounce rate, session duration
- **Content Performance:** Most viewed content, engagement metrics
- **Real User Monitoring (RUM):** Core Web Vitals (LCP, FID, CLS)
- **Business Metrics:** Conversion tracking, A/B test results
- **Platform Metrics:** Tenant usage, resource consumption, billing data

**Architecture:**
- Lightweight tracking script (<1KB, no cookies for basic analytics)
- Event ingestion via Kafka → ClickHouse for OLAP queries
- Pre-aggregated rollups for dashboard performance
- Data retention: raw events (90 days), aggregates (indefinite)

---

### 3.7 Plugin/Extension Runtime

**Responsibility:** Secure execution environment for third-party and custom extensions.

**Key Capabilities:**
- **Sandboxed Execution:** V8 isolates (Deno-style) for untrusted code
- **Hook System:** Lifecycle hooks (beforePublish, afterRender, onPageLoad)
- **API Access:** Scoped SDK with permission model (read content, write content, access media)
- **Resource Limits:** CPU time (50ms/invocation), memory (128MB), network (allowlisted domains)

**Security Model:**
```
Plugin Code → V8 Isolate (sandboxed)
                ↓
        Permission Check (declared capabilities vs granted permissions)
                ↓
        Scoped API Client (tenant-bound, rate-limited)
                ↓
        Audit Log (all plugin actions recorded)
```

**Plugin Types:**
- **UI Extensions:** Custom components, dashboard widgets
- **Backend Hooks:** Content transformations, workflow actions
- **Integrations:** Third-party connectors (Stripe, Mailchimp, Zapier)
- **Themes:** Complete site themes with customization options

---

### 3.8 Marketplace Service

**Responsibility:** Discovery, distribution, and monetization of plugins, themes, and templates.

**Key Capabilities:**
- **Catalog:** Searchable directory with categories, ratings, reviews
- **Distribution:** Versioned package delivery with automatic updates
- **Monetization:** Revenue sharing (70/30 split), subscription and one-time pricing
- **Review Pipeline:** Automated security scanning + manual review for published extensions
- **Developer Portal:** SDK documentation, testing tools, submission workflow

---

## 4. Data Architecture

### 4.1 Database Schema Strategy (PostgreSQL)

**Primary Database:** PostgreSQL 16+ with logical replication

**Schema Design Principles:**
- Every table includes `tenant_id` as the first column in composite primary keys
- Row-Level Security (RLS) policies on all tenant-scoped tables
- JSONB columns for flexible/extensible data (content fields, plugin metadata)
- Partitioning by `tenant_id` range for high-volume tables (content_entries, analytics_events)
- UUID v7 for primary keys (time-ordered, globally unique)

**Core Schema Overview:**

```sql
-- Tenant isolation enforced at DB level
ALTER TABLE content_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON content_entries
  USING (tenant_id = current_setting('app.current_tenant')::uuid);

-- Content entries with JSONB flexibility
CREATE TABLE content_entries (
  tenant_id     UUID NOT NULL,
  id            UUID NOT NULL DEFAULT gen_random_uuid(),
  content_type  VARCHAR(100) NOT NULL,
  slug          VARCHAR(500) NOT NULL,
  data          JSONB NOT NULL,
  status        VARCHAR(20) DEFAULT 'draft',
  version       INTEGER DEFAULT 1,
  created_at    TIMESTAMPTZ DEFAULT now(),
  updated_at    TIMESTAMPTZ DEFAULT now(),
  published_at  TIMESTAMPTZ,
  PRIMARY KEY (tenant_id, id)
) PARTITION BY HASH (tenant_id);
```

**Database Topology:**
- **Primary:** Single-writer with synchronous replication to standby
- **Read Replicas:** 2–5 replicas for read-heavy workloads (content delivery, analytics)
- **Connection Pooling:** PgBouncer (transaction mode) with tenant-aware session variables

---

### 4.2 Caching Layers

```
┌─────────────────────────────────────────────────┐
│  L1: Application Cache (in-process, 64MB)       │
│  - Hot content type schemas                     │
│  - Tenant configuration                        │
│  TTL: 60s, invalidated via event bus           │
├─────────────────────────────────────────────────┤
│  L2: Redis Cluster (distributed)                │
│  - Session data                                │
│  - Content entry cache (serialized)            │
│  - Rate limiting counters                      │
│  - Rendered page fragments                     │
│  TTL: 5min–1hr, invalidated on content.updated │
├─────────────────────────────────────────────────┤
│  L3: CDN Edge Cache (global PoPs)               │
│  - Full rendered pages (HTML)                  │
│  - Media assets (images, videos)               │
│  - Static assets (CSS, JS bundles)             │
│  TTL: 1hr–1yr, purged on content.published     │
└─────────────────────────────────────────────────┘
```

**Cache Invalidation Strategy:**
- Event-driven: `content.published` → purge specific URLs from CDN + Redis
- Surrogate keys: Tag cached responses with content IDs for targeted purging
- Stale-while-revalidate: Serve stale content while regenerating in background

---

### 4.3 Event Store for Audit Trail

**Implementation:** Append-only event log in PostgreSQL + Kafka

```sql
CREATE TABLE domain_events (
  id            UUID DEFAULT gen_random_uuid(),
  tenant_id     UUID NOT NULL,
  aggregate_id  UUID NOT NULL,
  event_type    VARCHAR(200) NOT NULL,
  event_data    JSONB NOT NULL,
  metadata      JSONB,  -- user_id, ip, user_agent, correlation_id
  occurred_at   TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (tenant_id, id)
) PARTITION BY RANGE (occurred_at);
```

**Retention Policy:**
- Hot storage (PostgreSQL): 90 days
- Warm storage (S3 Parquet): 2 years
- Cold storage (S3 Glacier): 7 years (compliance)

**Use Cases:**
- Content version history and rollback
- Security audit trail (who did what, when)
- Event replay for rebuilding read models
- Compliance reporting (GDPR data access logs)

---

### 4.4 Content Delivery Pipeline

```
Content Author → CMS Core (save draft)
                      ↓
              content.published event
                      ↓
         ┌────────────┼────────────┐
         ↓            ↓            ↓
   Site Renderer  Search Index  Analytics
         ↓
   Build Queue (priority-based)
         ↓
   Render Workers (parallel page generation)
         ↓
   Asset Pipeline (optimize images, bundle JS/CSS)
         ↓
   Deploy to Edge (push to CDN origin + invalidate)
         ↓
   Global CDN Propagation (<30s worldwide)
```

---

## 5. Scalability Strategy

### 5.1 Horizontal Scaling

**Stateless Application Tier:**
- All application instances are stateless; session state in Redis
- Kubernetes HPA (Horizontal Pod Autoscaler) based on CPU, memory, and custom metrics (request queue depth)
- Scale targets: 70% CPU utilization, <100ms p95 latency

**Scaling Dimensions:**

| Component | Scaling Trigger | Min Pods | Max Pods |
|-----------|----------------|----------|----------|
| API Gateway | Requests/sec > 10K | 3 | 50 |
| CMS Core | CPU > 70% | 5 | 30 |
| Site Renderer | Build queue depth > 100 | 3 | 100 |
| Media Service | Upload queue > 50 | 2 | 20 |
| Analytics Ingestion | Events/sec > 50K | 3 | 30 |

---

### 5.2 Database Sharding Approach

**Phase 1 (0–1M tenants):** Single PostgreSQL cluster with read replicas  
**Phase 2 (1M–10M tenants):** Hash-based partitioning by `tenant_id` across 16 partitions  
**Phase 3 (10M+ tenants):** Citus distributed PostgreSQL or dedicated shards per region

**Shard Key:** `tenant_id` (ensures all tenant data co-located)

**Cross-shard Queries:** Avoided by design — all queries are tenant-scoped. Platform-wide analytics use a separate OLAP store (ClickHouse).

---

### 5.3 CDN and Edge Computing

**CDN Strategy:**
- Multi-CDN (Cloudflare primary, CloudFront failover) with intelligent routing
- Edge caching for 90%+ of end-user requests (cache hit ratio target: 95%)
- Edge compute for SSR, A/B testing, personalization, and geo-routing

**Edge Capabilities:**
- Tenant routing (custom domain → tenant resolution at edge)
- Image optimization (on-the-fly resize/format conversion)
- Bot detection and challenge pages
- Geographic content adaptation

---

### 5.4 Queue-Based Async Processing

**Queue Infrastructure:** Apache Kafka (event streaming) + SQS/Redis (task queues)

**Async Workloads:**

| Queue | Purpose | SLA |
|-------|---------|-----|
| `site-builds` | Page rendering jobs | <60s for full build |
| `media-processing` | Image/video transformation | <30s for images, <5min for video |
| `email-delivery` | Transactional emails | <10s |
| `analytics-ingestion` | Event processing | <5s |
| `search-indexing` | Elasticsearch updates | <10s |
| `webhook-delivery` | Outbound webhook dispatch | <30s, 3 retries |

**Back-pressure Handling:**
- Priority queues (enterprise tenants get priority)
- Dead letter queues for failed processing
- Circuit breakers on downstream dependencies

---

## 6. Multi-tenancy Model

### Tenant Isolation Layers

```
┌─────────────────────────────────────────────┐
│  Layer 1: Network (API Gateway)             │
│  - Tenant resolved from domain/header/token │
│  - Rate limiting per tenant                 │
├─────────────────────────────────────────────┤
│  Layer 2: Application (Middleware)          │
│  - TenantContext injected into every request│
│  - All queries scoped to tenant_id          │
├─────────────────────────────────────────────┤
│  Layer 3: Database (RLS)                    │
│  - PostgreSQL RLS as defense-in-depth       │
│  - Even SQL injection cannot cross tenants  │
├─────────────────────────────────────────────┤
│  Layer 4: Storage (Prefix Isolation)        │
│  - S3: s3://media/{tenant_id}/...           │
│  - Redis: key prefix {tenant_id}:...        │
└─────────────────────────────────────────────┘
```

### Resource Limits (Noisy Neighbor Prevention)

| Resource | Free | Pro | Enterprise |
|----------|------|-----|------------|
| API requests/min | 60 | 1,000 | 10,000+ |
| Content entries | 100 | 10,000 | Unlimited |
| Sites | 1 | 5 | Unlimited |
| Custom domains | 0 | 3 | Unlimited |
| Build minutes/mo | 100 | 3,000 | Unlimited |
| Concurrent builds | 1 | 3 | 10 |

### Data Partitioning Strategy

- **Logical Partitioning:** All shared-pool tenants in same PostgreSQL cluster, isolated by RLS
- **Physical Partitioning:** Enterprise tenants can be migrated to dedicated infrastructure
- **Regional Partitioning:** Tenant data stored in region of choice (EU, US, APAC) for compliance
- **Tenant Migration:** Zero-downtime migration tooling between pools/regions

---

## 7. Security Architecture

### 7.1 Zero-Trust Network

**Principles:**
- No implicit trust based on network location
- Every service-to-service call authenticated via mTLS
- Every request authorized based on identity + context
- Least-privilege access by default

**Implementation:**
- Service mesh (Istio/Linkerd) for mTLS between all services
- Network policies restricting pod-to-pod communication
- API Gateway validates JWT on every external request
- Internal services use short-lived service tokens (SPIFFE/SPIRE)

---

### 7.2 Encryption

**In Transit:**
- TLS 1.3 for all external connections
- mTLS for all internal service-to-service communication
- Certificate rotation via cert-manager (90-day lifecycle)

**At Rest:**
- AES-256-GCM for database encryption (AWS RDS encryption)
- S3 server-side encryption (SSE-S3 or SSE-KMS for enterprise)
- Redis encryption at rest (AWS ElastiCache encryption)
- Application-level encryption for sensitive fields (PII, API keys)

---

### 7.3 Secret Management

- **Vault:** HashiCorp Vault for secret storage and dynamic credentials
- **Rotation:** Automated rotation for database credentials (every 24h)
- **Injection:** Secrets injected via Kubernetes CSI driver (not environment variables)
- **Audit:** All secret access logged and alerted on anomalies

---

### 7.4 Compliance

| Framework | Scope | Status |
|-----------|-------|--------|
| **GDPR** | EU tenant data, right to erasure, data portability | Required at launch |
| **SOC 2 Type II** | Security, availability, confidentiality | Target: Month 12 |
| **POPIA** | South African tenant data protection | Required at launch |
| **ISO 27001** | Information security management | Target: Month 18 |

**GDPR Implementation:**
- Data residency controls (EU tenants → EU region)
- Right to erasure: automated tenant data purge pipeline
- Data portability: full export in standard formats (JSON, CSV)
- Consent management: configurable cookie/tracking consent
- DPA (Data Processing Agreement) available for all tenants

**POPIA Implementation:**
- Information Officer designation
- PAIA manual compliance
- Cross-border data transfer controls
- Breach notification pipeline (<72 hours)

---

## 8. Deployment Architecture

### 8.1 Kubernetes Cluster Topology

```
┌─────────────────────────────────────────────────────────┐
│                   Production Environment                  │
│                                                          │
│  Region: Primary (eu-west-1)                            │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Control Plane (managed EKS)                       │ │
│  ├────────────────────────────────────────────────────┤ │
│  │  Node Pool: Application (m6i.xlarge, 10-50 nodes) │ │
│  │  Node Pool: Workers (c6i.2xlarge, 5-30 nodes)     │ │
│  │  Node Pool: Data (r6i.2xlarge, 3-10 nodes)        │ │
│  └────────────────────────────────────────────────────┘ │
│                                                          │
│  Region: Secondary (us-east-1) — Active-Passive DR      │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Scaled-down replica (50% capacity)                │ │
│  │  Async data replication from primary               │ │
│  └────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

**Namespaces:**
- `gravinox-core` — CMS Core, Page Builder, Auth
- `gravinox-render` — Site Renderer, Build Workers
- `gravinox-media` — Media Service, Transformation Workers
- `gravinox-data` — Redis, Kafka, Elasticsearch operators
- `gravinox-observability` — Monitoring stack
- `gravinox-system` — Ingress, cert-manager, external-dns

---

### 8.2 CI/CD Pipeline

```
Developer Push → GitHub Actions
        ↓
  Lint + Unit Tests (parallel)
        ↓
  Build Container Image (multi-arch)
        ↓
  Security Scan (Trivy + Snyk)
        ↓
  Integration Tests (testcontainers)
        ↓
  Push to ECR (tagged with git SHA)
        ↓
  Deploy to Staging (automatic)
        ↓
  E2E Tests + Performance Tests
        ↓
  Manual Approval Gate (for production)
        ↓
  Deploy to Production (blue-green)
        ↓
  Smoke Tests + Canary Validation
        ↓
  Full Traffic Shift (or Rollback)
```

**Pipeline SLAs:**
- Commit to staging: <10 minutes
- Staging to production: <30 minutes (including approval)
- Rollback time: <2 minutes

---

### 8.3 Blue-Green Deployments

- Two identical production environments (blue/green)
- New version deployed to inactive environment
- Health checks and smoke tests validate new version
- Traffic shifted via weighted DNS or ingress controller
- Instant rollback by shifting traffic back to previous environment
- Database migrations must be backward-compatible (expand-contract pattern)

---

### 8.4 Disaster Recovery

| Metric | Target |
|--------|--------|
| **RPO** (Recovery Point Objective) | <5 minutes |
| **RTO** (Recovery Time Objective) | <30 minutes |

**DR Strategy:**
- **Database:** Continuous WAL archiving to S3 + cross-region async replication
- **Object Storage:** S3 cross-region replication (automatic)
- **Configuration:** GitOps (all infra as code, recoverable from git)
- **Runbooks:** Automated failover playbooks tested quarterly
- **Chaos Engineering:** Monthly game days simulating region failure

---

## 9. Integration Architecture

### API Surface

| Protocol | Use Case | Authentication |
|----------|----------|----------------|
| **REST** | CRUD operations, admin API | Bearer JWT / API Key |
| **GraphQL** | Content delivery, flexible queries | API Key + rate limiting |
| **WebSocket** | Real-time collaboration, live preview | JWT with connection auth |
| **Webhooks** | Event notifications to external systems | HMAC-SHA256 signed payloads |

### REST API Design

- OpenAPI 3.1 specification (auto-generated from code)
- Versioned via URL path (`/api/v1/`, `/api/v2/`)
- Consistent error format (RFC 7807 Problem Details)
- Pagination: cursor-based (default) or offset-based
- Rate limiting: token bucket per tenant, communicated via headers

### GraphQL API

- Schema-first design with code generation
- Persisted queries for production (no arbitrary queries from untrusted clients)
- Complexity analysis and depth limiting
- DataLoader pattern for N+1 prevention
- Subscriptions via WebSocket for real-time updates

### Webhook System

```
Event Occurs → Webhook Dispatcher
                    ↓
        Filter (tenant subscriptions match?)
                    ↓
        Serialize payload (CloudEvents format)
                    ↓
        Sign with tenant's webhook secret (HMAC-SHA256)
                    ↓
        Deliver (HTTP POST, timeout: 10s)
                    ↓
        Retry on failure (exponential backoff, max 5 attempts)
                    ↓
        Dead letter after exhaustion (visible in dashboard)
```

### SDK & Developer Experience

- **JavaScript/TypeScript SDK:** `@gravinox/sdk` — typed client for all APIs
- **Python SDK:** `gravinox-python` — for backend integrations
- **CLI:** `gravinox-cli` — project scaffolding, local dev, deployment
- **Postman Collection:** Auto-generated from OpenAPI spec

---

## 10. Observability

### Three Pillars + Alerting

```
┌─────────────────────────────────────────────────────────┐
│                  Observability Stack                      │
│                                                          │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌──────────┐  │
│  │ Logging │  │ Metrics │  │ Tracing │  │ Alerting │  │
│  │  (Loki) │  │(Prometheus)│(Tempo)  │  │(Grafana) │  │
│  └─────────┘  └─────────┘  └─────────┘  └──────────┘  │
│                                                          │
│  Unified Dashboard: Grafana                             │
└─────────────────────────────────────────────────────────┘
```

### Logging

- **Format:** Structured JSON (timestamp, level, service, tenant_id, correlation_id, message)
- **Collection:** Fluent Bit → Grafana Loki
- **Retention:** 30 days hot, 1 year cold (S3)
- **Sensitive Data:** PII scrubbed before ingestion (email, IP masked)

### Metrics

- **Infrastructure:** Node CPU, memory, disk, network (Prometheus + node_exporter)
- **Application:** Request rate, latency (p50/p95/p99), error rate (RED method)
- **Business:** Active tenants, content published/day, builds/hour, API calls/tenant
- **SLIs/SLOs:**

| Service | SLI | SLO |
|---------|-----|-----|
| Content API | Availability | 99.95% |
| Content API | Latency (p99) | <200ms |
| Site Renderer | Build success rate | 99.9% |
| CDN | Cache hit ratio | >95% |
| Auth Service | Login success latency (p95) | <500ms |

### Distributed Tracing

- OpenTelemetry SDK instrumentation in all services
- Trace propagation via W3C TraceContext headers
- Sampling: 100% for errors, 10% for successful requests, 100% for slow requests (>1s)
- Trace storage: Grafana Tempo (14-day retention)

### Alerting

- **Severity Levels:** P1 (page immediately), P2 (page within 15min), P3 (ticket), P4 (review)
- **Channels:** PagerDuty (P1/P2), Slack (P3/P4), email (weekly digest)
- **Alert Examples:**
  - P1: Error rate >5% for 2 minutes
  - P1: Database replication lag >30 seconds
  - P2: Build queue depth >500 for 5 minutes
  - P3: Cache hit ratio <90% for 15 minutes

---

## 11. Capacity Planning

### Expected Load (Year 1 → Year 3)

| Metric | Year 1 | Year 2 | Year 3 |
|--------|--------|--------|--------|
| Total tenants | 100K | 1M | 5M |
| Active sites | 50K | 500K | 2.5M |
| API requests/day | 50M | 500M | 2.5B |
| Page views/day | 200M | 2B | 10B |
| Media storage | 50 TB | 500 TB | 2 PB |
| Builds/day | 100K | 1M | 5M |

### Resource Estimation (Year 1 Production)

| Resource | Specification | Quantity | Monthly Cost (est.) |
|----------|--------------|----------|---------------------|
| EKS Cluster | Managed control plane | 2 (primary + DR) | $1,500 |
| App Nodes | m6i.xlarge (4 vCPU, 16GB) | 15 | $7,500 |
| Worker Nodes | c6i.2xlarge (8 vCPU, 16GB) | 10 | $8,000 |
| PostgreSQL | db.r6g.2xlarge, Multi-AZ | 1 primary + 2 read | $6,000 |
| Redis | cache.r6g.xlarge, cluster mode | 6 nodes | $4,000 |
| Kafka (MSK) | kafka.m5.2xlarge | 3 brokers | $5,000 |
| S3 | Standard + IA lifecycle | 50 TB | $1,200 |
| CloudFront | 200M requests + 50TB transfer | — | $8,000 |
| **Total** | | | **~$41,200/mo** |

### Scaling Triggers

| Trigger | Action |
|---------|--------|
| API latency p95 > 150ms | Scale app nodes +20% |
| DB CPU > 70% sustained | Add read replica |
| Build queue > 500 items | Scale worker nodes +50% |
| Storage > 80% capacity | Expand volume / add partition |

---

## 12. Technology Radar

### Adopt (Use in Production)

| Technology | Purpose | Rationale |
|------------|---------|-----------|
| PostgreSQL 16 | Primary database | Proven, RLS, JSONB, partitioning |
| Redis 7 | Caching, sessions | Industry standard, cluster mode |
| Apache Kafka | Event streaming | Durable, scalable, ecosystem |
| Kubernetes (EKS) | Container orchestration | Industry standard, managed |
| TypeScript | Frontend + Node services | Type safety, ecosystem |
| Kotlin/Java | Backend services | JVM performance, Spring ecosystem |
| Terraform | Infrastructure as code | Multi-cloud, mature |
| Grafana + Prometheus | Observability | Open source, extensible |
| Cloudflare | CDN + edge compute | Global network, Workers platform |

### Trial (Evaluate in Non-Critical Paths)

| Technology | Purpose | Evaluation Criteria |
|------------|---------|---------------------|
| Deno | Plugin runtime | Security sandbox, V8 isolates |
| ClickHouse | Analytics OLAP | Query performance at scale |
| Nats JetStream | Lightweight messaging | Simpler alternative to Kafka for some paths |
| Wasm (Extism) | Plugin execution | Portable, language-agnostic sandboxing |
| CockroachDB | Distributed SQL | Global distribution without manual sharding |

### Assess (Research and Prototype)

| Technology | Purpose | Why Watching |
|------------|---------|--------------|
| SQLite (Turso/libSQL) | Edge database | Per-tenant edge databases |
| Bun | JS runtime | Performance claims, all-in-one tooling |
| Valkey | Redis fork | License concerns with Redis |
| OpenTelemetry Profiling | Continuous profiling | Emerging standard |

### Hold (Do Not Adopt)

| Technology | Reason |
|------------|--------|
| MongoDB | PostgreSQL JSONB covers document needs; avoid operational split |
| GraphQL subscriptions (public) | Security/cost concerns; use webhooks instead |
| Serverless-only architecture | Cold starts unacceptable for CMS admin; use for edge rendering only |
| Self-hosted Kubernetes | Operational burden; use managed EKS/GKE |

---

## 13. Roadmap Alignment

### Phase 1: Foundation (Months 1–6)

**Architecture Focus:** Modular monolith, single region, core features

| Milestone | Architecture Deliverable |
|-----------|-------------------------|
| MVP Launch | Monolith deployed on EKS, PostgreSQL, Redis |
| Content API | REST + GraphQL APIs with tenant isolation |
| Page Builder v1 | Component registry, basic render pipeline |
| Auth System | JWT auth, email/password, Google OAuth |
| Media v1 | S3 upload, basic image optimization |
| SSG Renderer | Static site generation, CDN delivery |

**Team Size:** 15–20 engineers  
**Infrastructure:** Single EKS cluster, single PostgreSQL instance, basic monitoring

---

### Phase 2: Scale (Months 7–12)

**Architecture Focus:** Extract hot services, multi-region, marketplace

| Milestone | Architecture Deliverable |
|-----------|-------------------------|
| Media Service extraction | Independent service with dedicated scaling |
| Site Renderer extraction | Separate worker pool, queue-based builds |
| ISR Implementation | Edge-based incremental regeneration |
| Plugin Runtime v1 | V8 isolate sandbox, hook system |
| Marketplace Launch | Extension catalog, developer portal |
| Multi-region | Active-passive DR in secondary region |

**Team Size:** 30–40 engineers  
**Infrastructure:** Multi-AZ, read replicas, Kafka cluster, enhanced monitoring

---

### Phase 3: Enterprise (Months 13–24)

**Architecture Focus:** Enterprise features, compliance, global scale

| Milestone | Architecture Deliverable |
|-----------|-------------------------|
| SOC 2 Certification | Audit logging, access controls, encryption |
| Dedicated Tenancy | Silo model for enterprise customers |
| Global Edge Network | Multi-CDN, edge SSR, regional data residency |
| Advanced Analytics | ClickHouse OLAP, real-time dashboards |
| E-commerce Module | Payment integration, inventory, checkout |
| White-label Platform | Full customization for agency/reseller partners |

**Team Size:** 50–70 engineers  
**Infrastructure:** Multi-region active-active, database sharding, dedicated enterprise clusters

---

### Phase 4: Platform (Months 25–36)

**Architecture Focus:** Platform ecosystem, AI features, global dominance

| Milestone | Architecture Deliverable |
|-----------|-------------------------|
| AI Content Assistant | LLM integration for content generation |
| Visual AI Builder | AI-powered layout and design suggestions |
| Full Microservices | Complete service decomposition where needed |
| Multi-cloud | Cloud-agnostic deployment (AWS + GCP) |
| Edge-native Apps | Full application runtime at edge |
| Developer Platform | Self-service infrastructure for extensions |

**Team Size:** 100+ engineers  
**Infrastructure:** Multi-cloud, global edge mesh, platform-as-a-service layer

---

## Appendix A: Key Architectural Constraints

1. **No vendor lock-in on core data** — content must be exportable in standard formats
2. **Backward-compatible APIs** — breaking changes only via new API versions
3. **Sub-second admin UX** — all CMS admin operations respond in <1s
4. **Global sub-100ms TTFB** — for published site pages at edge
5. **Zero-downtime deployments** — no maintenance windows
6. **Tenant data sovereignty** — data stays in tenant's chosen region

## Appendix B: Glossary

| Term | Definition |
|------|-----------|
| ISR | Incremental Static Regeneration — background page rebuild on content change |
| RLS | Row-Level Security — PostgreSQL feature enforcing row-level access policies |
| CRDT | Conflict-free Replicated Data Type — enables real-time collaboration |
| PoP | Point of Presence — CDN edge location |
| SPIFFE | Secure Production Identity Framework for Everyone — service identity standard |
| HPA | Horizontal Pod Autoscaler — Kubernetes auto-scaling mechanism |

---

*Document maintained by the Architecture Team. Last updated: 2026-05-22.*
