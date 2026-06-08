# Gravinox CMS — Plugin Architecture

**Date:** 22 May 2026 | **Status:** Draft | **Phase:** 3+

---

## Overview

The plugin system allows third-party developers to extend Gravinox without modifying core code. Plugins run in sandboxed environments with defined resource limits.

---

## Plugin Types

| Type | Purpose | Example |
|------|---------|---------|
| **Component** | Add new page builder blocks | Google Maps block, pricing table |
| **Integration** | Connect external services | Mailchimp, Stripe, Analytics |
| **Theme** | Custom site themes | Industry-specific designs |
| **Workflow** | Automate content operations | Auto-translate, scheduled archive |
| **Widget** | Admin dashboard widgets | SEO checker, analytics summary |

---

## Plugin Manifest

Every plugin has a `gravinox-plugin.json`:

```json
{
  "id": "gx-plugin-google-maps",
  "name": "Google Maps",
  "version": "1.2.0",
  "author": { "name": "Gravinox Labs", "url": "https://gravinox.dev" },
  "description": "Embed Google Maps in your pages",
  "type": "component",
  "icon": "map-pin",
  "permissions": ["network:maps.googleapis.com"],
  "hooks": ["component:register"],
  "settings": {
    "apiKey": { "type": "string", "label": "Google Maps API Key", "required": true, "secret": true }
  },
  "entry": "dist/index.js",
  "minCoreVersion": "1.0.0"
}
```

---

## Hook System

Plugins subscribe to lifecycle hooks:

| Hook | Trigger | Use Case |
|------|---------|----------|
| `component:register` | App startup | Register custom builder components |
| `page:beforeSave` | Before page saved | Validate, transform content |
| `page:afterPublish` | After page published | Notify external service, purge cache |
| `media:afterUpload` | After file uploaded | Auto-tag, compress, watermark |
| `auth:afterLogin` | After user logs in | Sync with external system |
| `site:beforeRender` | Before page rendered | Inject scripts, modify HTML |
| `admin:registerPanel` | Admin UI loads | Add custom sidebar panel |
| `api:registerRoute` | API server starts | Add custom API endpoints |

### Hook Implementation

```javascript
// Plugin entry: dist/index.js
export default {
  hooks: {
    'component:register': (registry) => {
      registry.add({
        type: 'google-map',
        label: 'Google Map',
        category: 'embeds',
        props: {
          lat: { type: 'number', default: 0 },
          lng: { type: 'number', default: 0 },
          zoom: { type: 'number', default: 12, min: 1, max: 20 },
        },
        render: (props, settings) => {
          return `<iframe src="https://maps.googleapis.com/maps/api/staticmap?center=${props.lat},${props.lng}&zoom=${props.zoom}&key=${settings.apiKey}" loading="lazy"></iframe>`;
        }
      });
    },
    'page:afterPublish': async (page, context) => {
      await context.fetch('https://api.example.com/notify', {
        method: 'POST',
        body: JSON.stringify({ pageId: page.id }),
      });
    }
  }
};
```

---

## Sandboxing

Plugins run in isolated environments:

| Constraint | Limit | Reason |
|-----------|-------|--------|
| CPU time | 5s per hook invocation | Prevent infinite loops |
| Memory | 128MB per plugin | Prevent memory leaks |
| Network | Allowlisted domains only | Prevent data exfiltration |
| File system | No access | Security |
| Database | Via API only (no direct SQL) | Isolation |
| DOM access | Scoped to plugin container | Prevent XSS |

### Runtime: Isolated V8 (like Cloudflare Workers)

```
Plugin code → V8 Isolate (no Node.js APIs) → Limited context:
  - context.fetch()        (allowlisted URLs only)
  - context.storage.get/set()  (plugin-scoped KV store)
  - context.log()          (structured logging)
  - context.settings       (plugin settings from manifest)
```

---

## Plugin SDK

```bash
npm create gravinox-plugin my-plugin
```

Scaffolds:
```
my-plugin/
├── src/index.ts              # Plugin entry
├── src/components/           # Custom components (if type: component)
├── gravinox-plugin.json      # Manifest
├── package.json
├── tsconfig.json
├── vitest.config.ts
└── README.md
```

### SDK API

```typescript
import { definePlugin, defineComponent } from '@gravinox/plugin-sdk';

export default definePlugin({
  hooks: {
    'component:register': (registry) => {
      registry.add(defineComponent({
        type: 'my-widget',
        label: 'My Widget',
        props: { title: { type: 'text', default: 'Hello' } },
        render: (props) => `<div class="widget">${props.title}</div>`,
      }));
    }
  }
});
```

---

## Plugin Lifecycle

```
Install → Configure (settings) → Enable → Running
                                            ↓
                                    Disable → Uninstall
```

| State | Behavior |
|-------|----------|
| Installed | Code downloaded, not executing |
| Configured | Settings filled in by admin |
| Enabled | Hooks active, plugin running |
| Disabled | Hooks detached, data preserved |
| Uninstalled | Code + data removed |

---

## Marketplace Submission

1. Developer builds plugin with SDK
2. Runs `npx gravinox-plugin validate` (checks manifest, security scan)
3. Submits to marketplace via CLI or web form
4. Automated review: lint, security scan, sandbox test
5. Manual review: UX quality, documentation check
6. Published to marketplace (listed, searchable)

### Quality Requirements
- [ ] Manifest valid and complete
- [ ] No network calls to non-declared domains
- [ ] Executes within resource limits
- [ ] Has README with usage instructions
- [ ] Passes automated security scan
- [ ] No inline scripts or eval()

---

## Revenue Sharing

| Party | Split |
|-------|-------|
| Plugin developer | 80% |
| Gravinox platform | 20% |

Paid via Stripe Connect, monthly payouts, minimum $50 threshold.

---

*The plugin system is Gravinox's moat. A thriving ecosystem makes the platform irreplaceable.*
