# Gravinox CMS — SEO Strategy

**Date:** 22 May 2026 | **Status:** Draft

---

## Philosophy

Every page built with Gravinox must be SEO-excellent by default. Users shouldn't need to be SEO experts — the platform handles technical SEO automatically while exposing controls for those who want them.

---

## Automatic SEO (Zero Config)

| Feature | Implementation |
|---------|---------------|
| Clean URLs | `/products/cms` not `/page?id=123` |
| Canonical URLs | Auto-generated, editable |
| Meta title | Page title + site suffix (configurable) |
| Meta description | Auto-generated from first paragraph, editable |
| Open Graph tags | Title, description, image auto-populated |
| Twitter Card | Large image card by default |
| Sitemap.xml | Auto-generated, updated on publish |
| robots.txt | Generated from settings, per-page noindex option |
| Semantic HTML | Components render proper heading hierarchy (h1→h6) |
| Image alt text | Required field in media library |
| Lazy loading | `loading="lazy"` on below-fold images |
| Responsive images | `srcset` with multiple sizes auto-generated |
| Page speed | Pre-rendered static HTML, optimized assets |
| Mobile-friendly | Responsive by default, viewport meta tag |
| HTTPS | Enforced via Cloudflare, HSTS header |
| Structured data | JSON-LD auto-generated per page type |

---

## Structured Data (JSON-LD)

### Auto-generated per page type

```json
{
  "@context": "https://schema.org",
  "@type": "WebPage",
  "name": "Page Title",
  "description": "Page description",
  "url": "https://example.com/page",
  "datePublished": "2026-05-22",
  "dateModified": "2026-05-22",
  "publisher": {
    "@type": "Organization",
    "name": "Site Name",
    "logo": { "@type": "ImageObject", "url": "https://..." }
  }
}
```

### Supported Schema Types
| Page Type | Schema | Auto-fields |
|-----------|--------|-------------|
| Default | `WebPage` | Title, description, dates |
| Blog post | `Article` | Author, publish date, image |
| Product | `Product` | Price, availability, reviews |
| FAQ | `FAQPage` | Questions from accordion components |
| Contact | `LocalBusiness` | Address, phone, hours |

---

## Sitemap Generation

```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>https://example.com/</loc>
    <lastmod>2026-05-22</lastmod>
    <changefreq>weekly</changefreq>
    <priority>1.0</priority>
  </url>
</urlset>
```

- Auto-generated on every publish event
- Only includes `status: published` pages
- Respects `noIndex` flag (excluded from sitemap)
- Submitted to Google Search Console via API
- Image sitemap included for media-heavy pages

---

## SEO Scoring (Admin UI)

Each page shows an SEO score (0-100) based on:

| Check | Weight | Pass Criteria |
|-------|--------|---------------|
| Title length | 15% | 30-60 characters |
| Meta description | 15% | 120-160 characters |
| H1 present | 10% | Exactly one H1 |
| Heading hierarchy | 10% | No skipped levels |
| Image alt text | 10% | All images have alt |
| Internal links | 10% | At least 1 internal link |
| Content length | 10% | >300 words |
| Mobile friendly | 10% | Responsive components only |
| Page speed | 10% | LCP < 2.5s |

---

## Performance SEO

| Metric | Target | Impact |
|--------|--------|--------|
| LCP | < 2.5s | Core Web Vital |
| FID/INP | < 200ms | Core Web Vital |
| CLS | < 0.1 | Core Web Vital |
| TTFB | < 200ms | Server response |
| Total page size | < 500KB | Load speed |

Achieved via: static pre-rendering, CDN edge delivery, optimized images, minimal JS.

---

*SEO is built into the platform, not bolted on. Every component is designed to produce search-friendly markup.*
