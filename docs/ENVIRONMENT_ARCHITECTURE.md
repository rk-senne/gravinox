# Gravinox CMS — Environment & Codebase Architecture

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Author:** System Architect + Senior Developer  
**Status:** Draft

---

## 1. Codebase Architecture Patterns — Comparison

### 1.1 Pattern Overview

| Pattern | Description | Best For |
|---------|-------------|----------|
| **Monolith** | Single deployable unit, shared database | MVPs, small teams (<5 devs), rapid iteration |
| **Modular Monolith** | Single deployment, strict internal module boundaries | Growing teams (5-15), clear domain boundaries |
| **Microservices** | Independent services, own databases, network communication | Large teams (15+), independent scaling needs |
| **Serverless** | Function-as-a-Service, event-driven, no server management | Event-driven workloads, unpredictable traffic |
| **Hybrid (Modular + Edge)** | Modular core with edge functions for delivery | CMS/CDN products, global audience |

### 1.2 Detailed Comparison

#### Monolith

```
┌─────────────────────────────────┐
│         Single Process          │
│  ┌─────┐ ┌─────┐ ┌──────────┐  │
│  │Auth │ │Pages│ │  Media   │  │
│  └──┬──┘ └──┬──┘ └────┬─────┘  │
│     └───────┴──────────┘        │
│            Shared DB            │
└─────────────────────────────────┘
```

| Pros | Cons |
|------|------|
| Simple deployment | Scaling is all-or-nothing |
| Easy debugging (single process) | One bug can crash everything |
| No network latency between modules | Tight coupling risk |
| Fast development velocity | Deployment blocks entire team |
| Simple testing | Technology lock-in |

#### Modular Monolith (Gravinox Phase 1-3)

```
┌─────────────────────────────────────────┐
│            Single Deployment            │
│  ┌──────────┐  ┌──────────┐  ┌──────┐  │
│  │ Auth     │  │ CMS Core │  │Media │  │
│  │ Module   │  │ Module   │  │Module│  │
│  ├──────────┤  ├──────────┤  ├──────┤  │
│  │Interface │  │Interface │  │Iface │  │
│  └────┬─────┘  └────┬─────┘  └──┬───┘  │
│       │              │            │      │
│  ─────┴──────────────┴────────────┴───── │
│              Event Bus (in-process)      │
│  ────────────────────────────────────── │
│              Shared Database (RLS)       │
└─────────────────────────────────────────┘
```

| Pros | Cons |
|------|------|
| Module boundaries enforce separation | Still single deployment |
| Can extract to microservice later | Requires discipline to maintain boundaries |
| Shared infrastructure (simpler ops) | Shared DB can become bottleneck |
| Fast inter-module communication | All modules must use same language |
| Easier refactoring than microservices | Module coupling can creep in |

**Rules for module boundaries:**
1. No direct database access across modules (use interfaces)
2. Communication only via defined APIs or events
3. Each module owns its database tables
4. Shared kernel limited to types/DTOs only

#### Microservices (Gravinox Phase 4-5)

```
┌────────┐   ┌────────┐   ┌────────┐   ┌────────┐
│  Auth  │   │  CMS   │   │ Media  │   │Renderer│
│Service │   │Service │   │Service │   │Service │
├────────┤   ├────────┤   ├────────┤   ├────────┤
│  Own   │   │  Own   │   │  Own   │   │  Own   │
│   DB   │   │   DB   │   │   S3   │   │ Cache  │
└───┬────┘   └───┬────┘   └───┬────┘   └───┬────┘
    │            │            │            │
────┴────────────┴────────────┴────────────┴────
              Message Bus (Redis/NATS)
────────────────────────────────────────────────
              API Gateway
```

| Pros | Cons |
|------|------|
| Independent scaling per service | Network complexity |
| Independent deployment | Distributed transactions are hard |
| Technology diversity possible | Operational overhead (monitoring, tracing) |
| Fault isolation | Data consistency challenges |
| Team autonomy | Requires mature DevOps |

#### Serverless / Edge Functions

```
┌─────────────────────────────────────┐
│          Edge Network (Global)       │
│  ┌─────────┐  ┌─────────┐          │
│  │Page Rend│  │API Route│  ...      │
│  │Function │  │Function │          │
│  └────┬────┘  └────┬────┘          │
└───────┼─────────────┼───────────────┘
        │             │
┌───────┴─────────────┴───────────────┐
│         Origin Services              │
│    (Database, Storage, Auth)         │
└─────────────────────────────────────┘
```

| Pros | Cons |
|------|------|
| Zero server management | Cold start latency |
| Pay-per-invocation | Vendor lock-in |
| Auto-scaling to zero | Limited execution time |
| Global edge deployment | Debugging is harder |
| Great for read-heavy workloads | Stateless constraints |

### 1.3 Gravinox Decision: Hybrid Progressive Architecture

**We chose: Modular Monolith → Selective Microservice Extraction → Edge Delivery**

```
Phase 1-2: Modular Monolith (single Fastify server)
Phase 3:   Extract Media Service (independent scaling for uploads)
Phase 4:   Extract Auth Service (security isolation, SSO complexity)
Phase 4:   Extract Analytics Service (different scaling profile)
Phase 5:   Full service mesh with edge functions for delivery
```

**Rationale:**
- Start simple, prove the product, iterate fast
- Extract services only when there's a concrete scaling or team reason
- Edge functions for content delivery from day 1 (CDN-cached published pages)
- Never extract prematurely — the cost of wrong boundaries is high

---

## 2. Environment Strategy

### 2.1 Environment Overview

| Environment | Purpose | URL Pattern | Data | Deploy Trigger |
|-------------|---------|-------------|------|---------------|
| **Local** | Development | `localhost:5173` | Seed data / local DB | Manual |
| **Preview** | PR review | `pr-{number}.preview.gravinox.dev` | Snapshot from staging | Every PR push |
| **Staging** | Pre-production | `staging.gravinox.dev` | Anonymized prod copy | Merge to `main` |
| **Production** | Live | `app.gravinox.dev` | Real data | Manual promotion |
| **Canary** | Gradual rollout | `app.gravinox.dev` (10% traffic) | Real data | After staging approval |

### 2.2 Environment Parity Principles

1. **Same Docker image** across staging and production (only env vars differ)
2. **Same database schema** — migrations run in staging first, then prod
3. **Same infrastructure topology** — staging is a scaled-down mirror of prod
4. **Feature flags** for environment-specific behavior (not code branches)
5. **Secrets never shared** between environments

### 2.3 Local Development Setup

```yaml
# docker-compose.yml
services:
  postgres:
    image: postgres:16-alpine
    ports: ["5432:5432"]
    environment:
      POSTGRES_DB: gravinox_dev
      POSTGRES_USER: gravinox
      POSTGRES_PASSWORD: localdev
    volumes:
      - pgdata:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports: ["6379:6379"]

  minio:
    image: minio/minio:latest
    ports: ["9000:9000", "9001:9001"]
    command: server /data --console-address ":9001"
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin

  meilisearch:
    image: getmeili/meilisearch:v1.10
    ports: ["7700:7700"]
    environment:
      MEILI_ENV: development

volumes:
  pgdata:
```

### 2.4 Environment Variables

```bash
# .env.local (never committed)
NODE_ENV=development
DATABASE_URL=postgresql://gravinox:localdev@localhost:5432/gravinox_dev
REDIS_URL=redis://localhost:6379
S3_ENDPOINT=http://localhost:9000
S3_BUCKET=gravinox-media
S3_ACCESS_KEY=minioadmin
S3_SECRET_KEY=minioadmin
MEILISEARCH_URL=http://localhost:7700
SESSION_SECRET=local-dev-secret-change-in-prod
CORS_ORIGIN=http://localhost:5173
```

```bash
# .env.staging (managed via Vault/Secrets Manager)
NODE_ENV=staging
DATABASE_URL=postgresql://...@staging-db.internal:5432/gravinox
REDIS_URL=redis://staging-redis.internal:6379
S3_ENDPOINT=https://s3.eu-west-1.amazonaws.com
S3_BUCKET=gravinox-staging-media
CDN_URL=https://staging-cdn.gravinox.dev
```

### 2.5 Branch-to-Environment Mapping

```
feature/* ──────► Local only (developer machine)
     │
     ▼ (PR opened)
main ◄── PR ────► Preview environment (auto-deployed)
     │
     ▼ (merged)
main ─────────► Staging (auto-deployed, tests run)
     │
     ▼ (manual approval)
release/* ────► Production (blue-green deploy)
```

### 2.6 Infrastructure-as-Code (Terraform)

```
infrastructure/
├── modules/
│   ├── networking/        # VPC, subnets, security groups
│   ├── database/          # RDS PostgreSQL
│   ├── cache/             # ElastiCache Redis
│   ├── storage/           # S3 buckets + policies
│   ├── kubernetes/        # EKS cluster
│   ├── cdn/               # CloudFront distribution
│   └── monitoring/        # CloudWatch, Grafana
├── environments/
│   ├── staging/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   └── production/
│       ├── main.tf
│       ├── variables.tf
│       └── terraform.tfvars
├── backend.tf             # Remote state (S3 + DynamoDB lock)
└── versions.tf
```

**State management:**
- Remote state in S3 with DynamoDB locking
- Separate state files per environment
- State never stored locally or in git
- Plan output reviewed in PR before apply

---

## 3. Scaling Plan — Every Stage

### 3.1 Stage 0: Solo Developer (Now)

**Users:** 0 (development only)  
**Architecture:** Static HTML + Vite dev server  
**Infrastructure:** Laptop only

```
Developer Machine
├── Vite Dev Server (localhost:5173)
├── Static HTML/CSS/JS files
└── No backend yet
```

| Aspect | Setup |
|--------|-------|
| Compute | Local machine |
| Database | None (JSON files) |
| Storage | Local filesystem |
| CDN | None |
| CI/CD | None |
| Cost | $0/month |

**Scaling trigger to Stage 1:** Backend needed for persistence, auth, multi-user.

---

### 3.2 Stage 1: MVP Launch (1-100 users)

**Users:** 1-100 early adopters  
**Architecture:** Single server modular monolith  
**Infrastructure:** Single VPS or small cloud instance

```
┌─────────────────────────────────────┐
│        Single Server (4GB RAM)       │
│  ┌──────────────────────────────┐   │
│  │   Fastify API + SvelteKit    │   │
│  └──────────────┬───────────────┘   │
│  ┌──────────────┴───────────────┐   │
│  │   PostgreSQL + Redis          │   │
│  └──────────────────────────────┘   │
└─────────────────────────────────────┘
         │
    Cloudflare (DNS + CDN + SSL)
```

| Aspect | Setup |
|--------|-------|
| Compute | 1x VPS (4 vCPU, 8GB RAM) — Hetzner/DigitalOcean |
| Database | PostgreSQL on same server |
| Cache | Redis on same server |
| Storage | S3 bucket (Cloudflare R2 for free egress) |
| CDN | Cloudflare Free/Pro |
| CI/CD | GitHub Actions → SSH deploy |
| Monitoring | Uptime checks + basic logs |
| Cost | ~$40-80/month |

**What scales:**
- Cloudflare handles static asset caching globally
- Published pages served from CDN edge (no origin hit)
- Single server handles admin + API

**Scaling trigger to Stage 2:** Server CPU consistently >70%, response times >500ms, or need for zero-downtime deploys.

---

### 3.3 Stage 2: Growth (100-1,000 users)

**Users:** 100-1,000 active users  
**Architecture:** Separated services, managed database  
**Infrastructure:** Small cluster with managed services

```
┌──────────────────────────────────────────┐
│            Cloudflare CDN                  │
└────────────────────┬─────────────────────┘
                     │
┌────────────────────┴─────────────────────┐
│          Load Balancer (nginx)            │
└──────┬─────────────────────┬─────────────┘
       │                     │
┌──────┴──────┐      ┌──────┴──────┐
│  App Node 1 │      │  App Node 2 │
│  (API+SSR)  │      │  (API+SSR)  │
└──────┬──────┘      └──────┬──────┘
       │                     │
┌──────┴─────────────────────┴──────┐
│     Managed PostgreSQL (RDS)       │
│     Primary + 1 Read Replica       │
├────────────────────────────────────┤
│     Managed Redis (ElastiCache)    │
├────────────────────────────────────┤
│     S3 + CloudFront (Media)        │
└────────────────────────────────────┘
```

| Aspect | Setup |
|--------|-------|
| Compute | 2x app servers (2 vCPU, 4GB each) behind LB |
| Database | Managed PostgreSQL (db.t3.medium) + 1 read replica |
| Cache | Managed Redis (cache.t3.small) |
| Storage | S3 + CloudFront for media |
| CDN | Cloudflare Pro (full site) |
| CI/CD | GitHub Actions → Docker → rolling deploy |
| Monitoring | Grafana Cloud (free tier) + PagerDuty |
| Workers | 1x background worker (same image, different entrypoint) |
| Cost | ~$300-500/month |

**What scales:**
- Horizontal app servers (add more behind LB)
- Read replica handles read-heavy dashboard queries
- Background workers for async tasks (image processing, emails)
- CDN absorbs all published page traffic

**Key changes from Stage 1:**
- Database moved to managed service (backups, failover)
- Zero-downtime deploys via rolling update
- Health checks and auto-restart
- Structured logging (JSON) shipped to central store

**Scaling trigger to Stage 3:** Need for Kubernetes orchestration, >5 services, team >8 engineers, or enterprise customers requiring SLA.

---

### 3.4 Stage 3: Scale (1,000-10,000 users)

**Users:** 1,000-10,000 active users  
**Architecture:** Kubernetes-orchestrated modular monolith  
**Infrastructure:** Managed Kubernetes + managed services

```
┌─────────────────────────────────────────────────────┐
│                 Cloudflare (CDN + WAF + DDoS)        │
└───────────────────────────┬─────────────────────────┘
                            │
┌───────────────────────────┴─────────────────────────┐
│              Kubernetes Cluster (EKS)                 │
│                                                      │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌──────────┐  │
│  │API Pods │ │Web Pods │ │Worker   │ │WebSocket │  │
│  │(HPA 2-8)│ │(HPA 2-4)│ │Pods 2-4 │ │Pods 2    │  │
│  └────┬────┘ └────┬────┘ └────┬────┘ └────┬─────┘  │
│       └────────────┴───────────┴────────────┘        │
│                    Service Mesh                       │
└───────────────────────────┬─────────────────────────┘
                            │
┌───────────────────────────┴─────────────────────────┐
│                  Data Layer                           │
│  ┌──────────────┐ ┌───────┐ ┌────────┐ ┌────────┐  │
│  │PostgreSQL    │ │Redis  │ │S3      │ │Meili-  │  │
│  │Primary + 2RR │ │Cluster│ │Buckets │ │search  │  │
│  └──────────────┘ └───────┘ └────────┘ └────────┘  │
└─────────────────────────────────────────────────────┘
```

| Aspect | Setup |
|--------|-------|
| Compute | EKS cluster (3 nodes, m5.large) with HPA |
| Database | RDS PostgreSQL (db.r5.large) + 2 read replicas |
| Cache | ElastiCache Redis cluster (3 nodes) |
| Storage | S3 with lifecycle policies |
| CDN | Cloudflare Enterprise |
| CI/CD | GitHub Actions → ECR → ArgoCD → K8s |
| Monitoring | Prometheus + Grafana + Loki + Tempo |
| Queue | BullMQ (Redis-backed) for async jobs |
| Search | Meilisearch (dedicated instance) |
| Cost | ~$1,500-3,000/month |

**What scales:**
- HPA auto-scales pods based on CPU/memory/custom metrics
- Database read replicas handle reporting + content delivery API
- Redis cluster for session distribution + caching
- Queue-based processing for heavy operations
- Separate worker pools for different job types

**Key changes from Stage 2:**
- Kubernetes for orchestration (self-healing, rolling updates)
- Horizontal Pod Autoscaler (HPA) for automatic scaling
- Service mesh for observability and traffic management
- GitOps deployment (ArgoCD)
- Full observability stack (metrics, logs, traces)
- Connection pooling (PgBouncer) for database efficiency

**Scaling trigger to Stage 4:** Enterprise customers requiring SLA, multi-region needs, >50K sites hosted, compliance requirements.

---

### 3.5 Stage 4: Enterprise (10,000-100,000 users)

**Users:** 10,000-100,000 active users  
**Architecture:** Selective microservices + multi-region  
**Infrastructure:** Multi-AZ Kubernetes + global edge

```
┌─────────────────────────────────────────────────────────────┐
│                    Global Edge (Cloudflare Workers)           │
│   Published pages, media, API caching, geo-routing           │
└──────────────────────────────┬──────────────────────────────┘
                               │
          ┌────────────────────┼────────────────────┐
          │                    │                    │
┌─────────┴──────┐  ┌─────────┴──────┐  ┌─────────┴──────┐
│  Region: EU    │  │  Region: US    │  │  Region: ZA    │
│  (Primary)     │  │  (Secondary)   │  │  (Secondary)   │
├────────────────┤  ├────────────────┤  ├────────────────┤
│ K8s Cluster    │  │ K8s Cluster    │  │ K8s Cluster    │
│ ├─ API (5-20)  │  │ ├─ API (3-10)  │  │ ├─ API (2-5)   │
│ ├─ Auth Svc    │  │ ├─ Auth Svc    │  │ ├─ Auth Svc    │
│ ├─ Media Svc   │  │ ├─ Media Svc   │  │ ├─ Media Svc   │
│ ├─ Workers     │  │ ├─ Workers     │  │ ├─ Workers     │
│ └─ WebSocket   │  │ └─ WebSocket   │  │ └─ WebSocket   │
├────────────────┤  ├────────────────┤  ├────────────────┤
│ PostgreSQL     │  │ PostgreSQL     │  │ PostgreSQL     │
│ (Primary)      │  │ (Read Replica) │  │ (Read Replica) │
│ Redis Cluster  │  │ Redis Cluster  │  │ Redis Cluster  │
└────────────────┘  └────────────────┘  └────────────────┘
```

| Aspect | Setup |
|--------|-------|
| Compute | Multi-region EKS (3 regions, 5-10 nodes each) |
| Database | RDS PostgreSQL Multi-AZ + cross-region replicas |
| Cache | ElastiCache Global Datastore |
| Storage | S3 with cross-region replication |
| CDN | Cloudflare Enterprise + Workers |
| CI/CD | ArgoCD multi-cluster + canary deployments |
| Monitoring | Datadog or Grafana Cloud (enterprise) |
| Auth | Extracted service (dedicated team) |
| Media | Extracted service (independent scaling) |
| Cost | ~$8,000-15,000/month |

**What scales:**
- Multi-region for data residency (GDPR: EU, POPIA: ZA)
- Auth service extracted (SSO/SAML complexity warrants isolation)
- Media service extracted (CPU-intensive image processing)
- Global edge handles 95%+ of read traffic
- Database sharding by organization for large tenants
- Dedicated node pools for different workload types

**Key changes from Stage 3:**
- Multi-region deployment
- Service extraction (Auth, Media, Analytics)
- Cross-region database replication
- Canary deployments (10% → 50% → 100%)
- Dedicated SRE team and on-call rotation
- SOC 2 compliance infrastructure (audit logs, encryption)
- PgBouncer + read/write splitting at application level

---

### 3.6 Stage 5: Platform (100,000+ users)

**Users:** 100,000+ active users, millions of published sites  
**Architecture:** Full platform with service mesh + edge compute  
**Infrastructure:** Global, multi-cloud capable

```
┌──────────────────────────────────────────────────────────────────┐
│                     Global Edge Compute Layer                      │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────────┐    │
│  │Page Rend.│ │API Cache │ │A/B Test  │ │Personalization   │    │
│  │Workers   │ │Workers   │ │Workers   │ │Workers           │    │
│  └──────────┘ └──────────┘ └──────────┘ └──────────────────┘    │
└──────────────────────────────┬───────────────────────────────────┘
                               │
┌──────────────────────────────┴───────────────────────────────────┐
│                        API Gateway (Kong/Envoy)                    │
│              Rate limiting, auth, routing, observability           │
└───┬──────┬──────┬──────┬──────┬──────┬──────┬──────┬────────────┘
    │      │      │      │      │      │      │      │
┌───┴──┐┌──┴──┐┌──┴──┐┌──┴──┐┌──┴──┐┌──┴──┐┌──┴──┐┌──┴──────┐
│ CMS  ││Auth ││Media││Rend.││Analy││Plugn││Mktpl││Commerce │
│ Core ││ Svc ││ Svc ││ Svc ││ Svc ││Runtm││ Svc ││  Svc    │
└──┬───┘└──┬──┘└──┬──┘└──┬──┘└──┬──┘└──┬──┘└──┬──┘└──┬──────┘
   │       │      │      │      │      │      │      │
┌──┴───────┴──────┴──────┴──────┴──────┴──────┴──────┴────────┐
│                    Data Mesh                                    │
│  PostgreSQL │ Redis │ S3 │ ClickHouse │ Kafka │ Elasticsearch  │
└──────────────────────────────────────────────────────────────┘
```

| Aspect | Setup |
|--------|-------|
| Compute | Multi-region K8s (5+ regions), 50-200 pods total |
| Database | PostgreSQL (Citus distributed) + ClickHouse (analytics) |
| Cache | Redis Global + edge KV stores |
| Storage | Multi-region S3 + edge caching |
| CDN | Cloudflare Enterprise + custom Workers |
| Messaging | Kafka for event streaming |
| Search | Elasticsearch cluster (dedicated) |
| CI/CD | Multi-cluster GitOps + feature flags (LaunchDarkly) |
| Monitoring | Full observability platform (custom dashboards) |
| Plugin Runtime | Isolated V8 sandboxes (Deno Deploy-style) |
| Cost | ~$40,000-80,000/month |

**What scales:**
- Every service independently scalable
- Edge compute handles personalization without origin roundtrip
- Kafka event streaming for decoupled communication
- ClickHouse for real-time analytics at scale
- Plugin runtime in isolated sandboxes (security + resource limits)
- Database sharding (Citus) for horizontal write scaling
- Multi-cloud capability for enterprise requirements

---

### 3.7 Scaling Decision Matrix

| Signal | Action | Stage Transition |
|--------|--------|-----------------|
| Response time p95 > 500ms | Add app replicas | Any stage |
| Database CPU > 70% | Add read replica | Stage 1 → 2 |
| Need zero-downtime deploys | Add load balancer | Stage 1 → 2 |
| >5 services to manage | Adopt Kubernetes | Stage 2 → 3 |
| Enterprise SLA required | Multi-AZ deployment | Stage 3 → 4 |
| Data residency requirements | Multi-region | Stage 3 → 4 |
| Service needs independent scaling | Extract to microservice | Stage 3 → 4 |
| >1M API requests/day | API gateway + rate limiting | Stage 3 → 4 |
| >100K concurrent users | Edge compute + sharding | Stage 4 → 5 |
| Plugin ecosystem needed | Isolated runtime | Stage 4 → 5 |

### 3.8 Cost Progression Summary

| Stage | Users | Monthly Cost | Cost/User |
|-------|-------|-------------|-----------|
| 0 - Solo Dev | 0 | $0 | — |
| 1 - MVP | 1-100 | $40-80 | $0.40-$80 |
| 2 - Growth | 100-1K | $300-500 | $0.30-$5 |
| 3 - Scale | 1K-10K | $1,500-3,000 | $0.15-$3 |
| 4 - Enterprise | 10K-100K | $8,000-15,000 | $0.08-$1.50 |
| 5 - Platform | 100K+ | $40,000-80,000 | $0.40-$0.80 |

**Unit economics improve with scale** — cost per user decreases as infrastructure is shared more efficiently.

---

## 4. Developer Onboarding

### Getting Started (5 minutes)

```bash
# 1. Clone
git clone https://github.com/gravinox/gravinox.git
cd gravinox

# 2. Start infrastructure
docker compose up -d

# 3. Install dependencies
npm install

# 4. Run migrations + seed
npm run db:migrate
npm run db:seed

# 5. Start dev server
npm run dev
# → http://localhost:5173
```

### Required Tools

| Tool | Version | Purpose |
|------|---------|---------|
| Node.js | 22 LTS | Runtime |
| Docker | 24+ | Local infrastructure |
| Git | 2.40+ | Version control |
| VS Code | Latest | Recommended editor |

### Recommended VS Code Extensions
- Tailwind CSS IntelliSense
- Svelte for VS Code (Phase 2+)
- ESLint + Prettier
- Docker
- GitLens

---

*This document is updated as the system evolves through each scaling stage.*
