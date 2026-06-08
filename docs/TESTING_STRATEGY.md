# Gravinox CMS — Testing Strategy

**Date:** 22 May 2026 | **Status:** Draft

---

## Testing Pyramid

```
        ╱╲          E2E (Playwright)         — 5%  │ Critical user journeys
       ╱────╲       Visual Regression        — 5%  │ Component screenshots
      ╱────────╲    Integration (API + DB)   — 20% │ Endpoint contracts
     ╱────────────╲ Component Tests          — 20% │ UI behavior
    ╱────────────────╲ Unit Tests            — 50% │ Logic, utils, transforms
```

---

## Tools

| Type | Tool | Config |
|------|------|--------|
| Unit + Integration | Vitest | `vitest.config.ts` |
| Component | Testing Library + Vitest | `@testing-library/svelte` |
| E2E | Playwright | `playwright.config.ts` |
| Visual Regression | Percy or Playwright screenshots | CI-only |
| API Testing | Supertest + Vitest | In-process Fastify |
| Load Testing | k6 | `k6/scripts/` |
| Coverage | v8 (via Vitest) | Threshold enforcement |

---

## Coverage Thresholds (CI enforced)

| Metric | Minimum | Target |
|--------|---------|--------|
| Line coverage | 80% | 90% |
| Branch coverage | 75% | 85% |
| Function coverage | 80% | 90% |
| Critical paths | 100% | 100% |

CI fails if coverage drops below minimum.

---

## Test Patterns

### Unit Test (utility function)
```javascript
import { describe, it, expect } from 'vitest';
import { slugify } from './slugify';

describe('slugify', () => {
  it('converts spaces to hyphens', () => {
    expect(slugify('Hello World')).toBe('hello-world');
  });
  it('removes special characters', () => {
    expect(slugify('Hello! @World#')).toBe('hello-world');
  });
  it('handles empty string', () => {
    expect(slugify('')).toBe('');
  });
});
```

### API Integration Test
```javascript
import { describe, it, expect, beforeAll, afterAll } from 'vitest';
import { buildApp } from '../src/app';

describe('POST /api/v1/sites/:siteId/pages', () => {
  let app;
  beforeAll(async () => { app = await buildApp(); });
  afterAll(async () => { await app.close(); });

  it('creates a page and returns 201', async () => {
    const res = await app.inject({
      method: 'POST',
      url: '/api/v1/sites/site_1/pages',
      headers: { cookie: 'gx_session=valid_session' },
      payload: { title: 'Test Page', slug: 'test-page' },
    });
    expect(res.statusCode).toBe(201);
    expect(res.json().data.slug).toBe('test-page');
  });

  it('returns 422 for missing title', async () => {
    const res = await app.inject({
      method: 'POST',
      url: '/api/v1/sites/site_1/pages',
      headers: { cookie: 'gx_session=valid_session' },
      payload: { slug: 'no-title' },
    });
    expect(res.statusCode).toBe(422);
  });
});
```

### E2E Test (Playwright)
```javascript
import { test, expect } from '@playwright/test';

test('user can create and publish a page', async ({ page }) => {
  await page.goto('/');
  await page.click('text=+ New Page');
  await page.fill('[name="title"]', 'My First Page');
  await page.click('text=Save');
  await expect(page.locator('.toast')).toContainText('Saved');
  await page.click('text=Publish');
  await expect(page.locator('.status-badge')).toContainText('Published');
});
```

---

## Test Fixtures & Factories

```javascript
// tests/factories/page.js
export function buildPage(overrides = {}) {
  return {
    id: 'page_test_1',
    siteId: 'site_test_1',
    title: 'Test Page',
    slug: 'test-page',
    status: 'draft',
    sections: [],
    meta: { title: 'Test', description: '' },
    ...overrides,
  };
}
```

---

## CI Pipeline Integration

```yaml
# In GitHub Actions
test:
  runs-on: ubuntu-latest
  services:
    postgres:
      image: postgres:16
      env: { POSTGRES_DB: test, POSTGRES_PASSWORD: test }
    redis:
      image: redis:7
  steps:
    - uses: actions/checkout@v4
    - run: npm ci
    - run: npm run test:unit -- --coverage
    - run: npm run test:integration
    - run: npx playwright install --with-deps
    - run: npm run test:e2e
    - uses: codecov/codecov-action@v4  # Upload coverage
```

---

## What to Test vs What Not To

| Test | Don't Test |
|------|-----------|
| Business logic (transforms, validation) | Framework internals |
| API contracts (status codes, shapes) | Third-party library behavior |
| User flows (create, edit, publish) | CSS styling (use visual regression) |
| Error handling (edge cases) | Implementation details |
| Security (auth, permissions) | Trivial getters/setters |

---

*Tests are not optional. Every PR must include tests for new behavior.*
