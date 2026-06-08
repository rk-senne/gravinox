# Gravinox CMS — Performance Strategy

**Date:** 22 May 2026 | **Status:** Draft

---

## Performance Budgets

### Published Sites (visitor-facing)

| Metric | Budget | Measurement |
|--------|--------|-------------|
| LCP | < 1.5s | Lighthouse CI |
| FCP | < 0.8s | Lighthouse CI |
| CLS | < 0.05 | Lighthouse CI |
| INP | < 150ms | Real User Monitoring |
| TTFB | < 100ms | CDN edge response |
| Total JS | < 50KB gzipped | Bundle analysis |
| Total CSS | < 20KB gzipped | Bundle analysis |
| Total page weight | < 500KB | Network tab |
| Lighthouse score | > 95 | CI gate |

### Admin CMS (editor-facing)

| Metric | Budget | Measurement |
|--------|--------|-------------|
| LCP | < 2.0s | Lighthouse CI |
| TTI | < 3.0s | Lighthouse CI |
| Total JS | < 200KB gzipped | Bundle analysis |
| Total CSS | < 30KB gzipped | Bundle analysis |
| API response (p95) | < 200ms | Server metrics |
| Page builder interaction | < 100ms | User timing API |

---

## Optimization Techniques

### Static Delivery (Published Pages)
- Pre-rendered to static HTML at publish time
- Served from CDN edge (Cloudflare) — no origin roundtrip
- Images: WebP/AVIF with `srcset`, lazy loading
- CSS: Tailwind purge (only used classes shipped)
- JS: Zero JS for static pages, progressive enhancement only
- Fonts: `font-display: swap`, preloaded, subset

### Admin App
- Code splitting per route (Vite dynamic imports)
- Component lazy loading (builder components loaded on demand)
- Skeleton screens for perceived performance
- Optimistic UI (show result before server confirms)
- Virtual scrolling for long lists (pages, media)
- Web Workers for heavy computation (JSON diff, image preview)

### API
- Redis caching (page content, component registry)
- Database query optimization (indexes, explain analyze)
- Connection pooling (PgBouncer)
- Response compression (gzip/brotli)
- Pagination (no unbounded queries)
- N+1 query prevention (DataLoader pattern)

---

## Monitoring & Alerting

| Metric | Tool | Alert Threshold |
|--------|------|-----------------|
| Core Web Vitals | Cloudflare RUM | LCP > 2.5s for 5 min |
| API latency p95 | Prometheus/Grafana | > 500ms for 5 min |
| Error rate | Sentry + Grafana | > 1% for 2 min |
| CDN cache hit ratio | Cloudflare analytics | < 90% |
| Database query time | pg_stat_statements | p95 > 100ms |
| Memory usage | Kubernetes metrics | > 80% of limit |
| Bundle size | CI check | Exceeds budget |

---

## CI Performance Gates

```yaml
# Fails PR if budgets exceeded
- name: Lighthouse CI
  run: |
    npx lhci autorun --assert.preset=lighthouse:recommended
    npx lhci assert --budgets-file=budgets.json

# budgets.json
[{
  "path": "/*",
  "resourceSizes": [
    { "resourceType": "script", "budget": 50000 },
    { "resourceType": "stylesheet", "budget": 20000 },
    { "resourceType": "total", "budget": 500000 }
  ],
  "timings": [
    { "metric": "largest-contentful-paint", "budget": 1500 },
    { "metric": "cumulative-layout-shift", "budget": 0.05 }
  ]
}]
```

---

## Image Optimization Pipeline

```
Upload → Validate → Generate variants:
  ├── thumbnail (150x150, WebP)
  ├── small (480w, WebP)
  ├── medium (960w, WebP)
  ├── large (1920w, WebP)
  └── original (preserved)

Serve via CDN with:
  <img srcset="small.webp 480w, medium.webp 960w, large.webp 1920w"
       sizes="(max-width: 768px) 100vw, 50vw"
       loading="lazy" decoding="async" alt="...">
```

---

*Performance is a feature. Regressions are bugs. Every PR is measured.*
