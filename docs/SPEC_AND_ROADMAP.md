# Gravinox CMS — Product Specification & Roadmap

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Status:** Approved for Development

---

## Product Vision

**Gravinox** is an enterprise-grade content management system that combines the ease of visual page building with the power of headless content delivery. It competes directly with WordPress, Wix, and Shopify by offering a unified platform for content, commerce, and digital experience management.

**Tagline:** "Build anything. Scale everything."

---

## Design System Reference

**Figma Source:** [Bootstrap 5 Design System — UI Kit (Community)](https://www.figma.com/design/r6qgFVNmSCWKWNHyiAQIZM/Bootstrap-5-Design-System---UI-Kit--Community-?node-id=0-1&m=dev&t=aLFpqLEyRoxLSc7y-1)

All UI components will be implemented using **Tailwind CSS** with design tokens extracted from this Figma kit. The component library follows atomic design principles.

---

## Roadmap Overview

```
2026 Q2-Q3          Q4-2027 Q1          2027 Q2-Q4          2028 Q1-Q3          2028 Q4+
┌──────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────┐
│ PHASE 1  │────▶│   PHASE 2    │────▶│   PHASE 3    │────▶│   PHASE 4    │────▶│ PHASE 5  │
│Foundation│     │   Growth     │     │    Scale     │     │  Enterprise  │     │ Platform │
└──────────┘     └──────────────┘     └──────────────┘     └──────────────┘     └──────────┘
  6 months           8 months             10 months            12 months           Ongoing
```

---

## Phase 1: Foundation (Months 1–6)

### Objective
Deliver a working CMS with visual page builder that validates core product assumptions.

### Deliverables

| # | Feature | Priority | Effort |
|---|---------|----------|--------|
| 1.1 | Tailwind CSS setup with design tokens from Figma | P0 | 1 week |
| 1.2 | Component library (20+ components from Bootstrap 5 kit) | P0 | 4 weeks |
| 1.3 | Admin layout (sidebar, topbar, responsive) | P0 | 1 week |
| 1.4 | Dashboard page (stats, recent pages, quick actions) | P1 | 1 week |
| 1.5 | Page builder (drag-and-drop, component picker, property editor) | P0 | 6 weeks |
| 1.6 | Media library (upload, browse, select) | P1 | 2 weeks |
| 1.7 | Menu builder (tree structure, drag reorder) | P1 | 2 weeks |
| 1.8 | Settings page (site config, theme, SEO basics) | P2 | 1 week |
| 1.9 | Backend API (Fastify + PostgreSQL) | P0 | 4 weeks |
| 1.10 | Authentication (email/password, OAuth) | P0 | 2 weeks |
| 1.11 | Publishing (draft → published, CDN deployment) | P0 | 2 weeks |
| 1.12 | 10 starter templates | P1 | 2 weeks |

### Exit Criteria
- [ ] User can sign up, create a page with the builder, and publish it
- [ ] Published pages load in < 2 seconds
- [ ] 1,000 sign-ups achieved
- [ ] 50 paying customers on Pro tier

---

## Phase 2: Growth (Months 7–14)

### Objective
Accelerate user acquisition through collaboration, marketplace, and integrations.

### Deliverables

| # | Feature | Priority |
|---|---------|----------|
| 2.1 | Template marketplace (submit, browse, install) | P0 |
| 2.2 | Multi-site management (single dashboard) | P0 |
| 2.3 | Real-time collaboration (multiplayer editing) | P1 |
| 2.4 | Content scheduling (publish at future date) | P1 |
| 2.5 | Advanced SEO (structured data, sitemap, scoring) | P1 |
| 2.6 | Integrations: Google Analytics, Mailchimp, Zapier | P1 |
| 2.7 | Multi-language / localisation support | P2 |
| 2.8 | Custom domains with automatic SSL | P0 |
| 2.9 | Form builder component | P1 |
| 2.10 | A/B testing (page variants) | P2 |

### Exit Criteria
- [ ] 100+ templates in marketplace
- [ ] 2,000 paying customers
- [ ] 30% of users managing 2+ sites
- [ ] NPS > 40

---

## Phase 3: Scale (Months 15–24)

### Objective
Build developer ecosystem and enable platform extensibility.

### Deliverables

| # | Feature | Priority |
|---|---------|----------|
| 3.1 | Headless Content Delivery API (REST + GraphQL) | P0 |
| 3.2 | TypeScript/JavaScript SDK | P0 |
| 3.3 | Plugin SDK and sandboxed runtime | P0 |
| 3.4 | White-label solution (custom branding) | P1 |
| 3.5 | E-commerce module (products, cart, checkout) | P1 |
| 3.6 | Advanced analytics (funnels, heatmaps) | P2 |
| 3.7 | Git-based content workflows | P2 |
| 3.8 | Staging environments per site | P1 |
| 3.9 | Webhook system | P0 |
| 3.10 | API rate limiting and usage dashboard | P1 |

### Exit Criteria
- [ ] 50+ third-party plugins published
- [ ] Headless API serving 10M+ requests/month
- [ ] 500 white-label deployments
- [ ] Developer documentation rated 4.5+/5

---

## Phase 4: Enterprise (Months 25–36)

### Objective
Win enterprise contracts with governance, compliance, and reliability guarantees.

### Deliverables

| # | Feature | Priority |
|---|---------|----------|
| 4.1 | SSO (SAML 2.0, OIDC) | P0 |
| 4.2 | SCIM user provisioning | P1 |
| 4.3 | Comprehensive audit logs | P0 |
| 4.4 | SOC 2 Type II certification | P0 |
| 4.5 | GDPR/POPIA compliance tools | P0 |
| 4.6 | 99.99% SLA with financial credits | P0 |
| 4.7 | Granular RBAC (content-level permissions) | P1 |
| 4.8 | IP allowlisting | P2 |
| 4.9 | Private cloud / self-hosted deployment | P1 |
| 4.10 | Dedicated support with SLA | P0 |
| 4.11 | Data residency options (EU, US, ZA) | P1 |
| 4.12 | Custom contract and invoicing | P1 |

### Exit Criteria
- [ ] SOC 2 Type II certified
- [ ] 20 enterprise contracts (>$50K ACV)
- [ ] 99.95% actual uptime maintained
- [ ] Enterprise NRR > 130%

---

## Phase 5: Platform (Months 37+)

### Objective
Evolve from product to platform — the operating system for digital experiences.

### Deliverables

| # | Feature | Priority |
|---|---------|----------|
| 5.1 | App Store (third-party applications) | P0 |
| 5.2 | AI content assistant (writing, images, translation) | P0 |
| 5.3 | Visual workflow automation builder | P1 |
| 5.4 | Personalisation engine (segments, dynamic content) | P1 |
| 5.5 | Advanced BI and custom dashboards | P2 |
| 5.6 | Serverless functions (custom compute) | P1 |
| 5.7 | Marketplace payments and billing | P0 |
| 5.8 | Partner certification programme | P1 |
| 5.9 | Mobile app for content management | P2 |
| 5.10 | Voice/chat content creation | P3 |

### Exit Criteria
- [ ] 200+ apps in app store
- [ ] AI features used by 60%+ of active users
- [ ] Platform revenue > 25% of total
- [ ] $50M ARR

---

## Technical Specifications Summary

### Stack
- **Frontend:** Tailwind CSS 4.x, Alpine.js → SvelteKit
- **Backend:** Node.js, Fastify, PostgreSQL, Redis
- **Infrastructure:** Docker, Kubernetes, CDN (Cloudflare)
- **Search:** Meilisearch
- **Storage:** S3-compatible
- **Real-time:** WebSockets (Yjs for collaboration)

### Architecture
- Modular monolith → microservices (Phase 4+)
- Multi-tenant with PostgreSQL RLS
- Event-driven internal communication
- Edge-first content delivery

### Quality Standards
- WCAG 2.1 AA accessibility
- 80% test coverage minimum
- P95 API latency < 200ms
- Published page LCP < 1.5s
- Zero-downtime deployments

---

## Key Documents

| Document | Path | Author |
|----------|------|--------|
| Business Analysis | `docs/BUSINESS_ANALYSIS.md` | Business Analyst |
| UX/UI Design System | `docs/UX_UI_DESIGN.md` | UX/UI Designer |
| Technical Plan | `docs/TECHNICAL_PLAN.md` | Senior Developer |
| System Architecture | `docs/SYSTEM_ARCHITECTURE.md` | System Architect |
| Spec & Roadmap | `docs/SPEC_AND_ROADMAP.md` | Product (this doc) |

---

## Immediate Next Steps (Sprint 1)

1. ✅ Set up project structure
2. ⬜ Install and configure Tailwind CSS
3. ⬜ Extract design tokens from Figma Bootstrap 5 kit
4. ⬜ Build first 5 atomic components (Button, Input, Card, Badge, Alert)
5. ⬜ Rebuild admin layout with Tailwind
6. ⬜ Implement dashboard with real component library
7. ⬜ Set up Vite build pipeline

---

*This roadmap is reviewed monthly and adjusted based on user feedback, market conditions, and technical learnings.*
