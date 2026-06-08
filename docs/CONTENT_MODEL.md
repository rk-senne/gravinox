# Gravinox CMS — Content Model

**Date:** 22 May 2026 | **Status:** Draft

---

## Overview

The content model defines how all content is structured in Gravinox. Everything is JSON-based, version-controlled, and renderable both visually (page builder) and via headless API.

---

## Core Entities

```
Site → Pages → Sections → Components → Fields
                                         ↓
                              Media (referenced by ID)
```

---

## Page Schema

```json
{
  "id": "page_uuid",
  "siteId": "site_uuid",
  "slug": "homepage",
  "title": "Homepage",
  "status": "published",
  "version": 12,
  "meta": {
    "title": "Welcome | Gravinox",
    "description": "Build anything. Scale everything.",
    "ogImage": "media_uuid",
    "noIndex": false,
    "canonicalUrl": null,
    "structuredData": {}
  },
  "settings": {
    "layout": "default",
    "theme": "inherit",
    "customCss": "",
    "scripts": { "head": "", "bodyEnd": "" }
  },
  "sections": [ "...Section objects..." ],
  "createdAt": "2026-05-22T10:00:00Z",
  "updatedAt": "2026-05-22T12:00:00Z",
  "publishedAt": "2026-05-22T12:00:00Z",
  "createdBy": "user_uuid"
}
```

---

## Section Schema

A section is a full-width row that contains one or more components.

```json
{
  "id": "sec_uuid",
  "type": "section",
  "label": "Hero Section",
  "settings": {
    "background": { "type": "color", "value": "#ffffff" },
    "padding": { "top": "lg", "bottom": "lg" },
    "maxWidth": "1280px",
    "columns": 1,
    "hidden": false,
    "anchor": "hero"
  },
  "components": [ "...Component objects..." ]
}
```

---

## Component Schema

```json
{
  "id": "comp_uuid",
  "type": "hero",
  "label": "Hero Banner",
  "props": {
    "title": "Welcome to Gravinox",
    "subtitle": "Build anything. Scale everything.",
    "alignment": "center",
    "backgroundImage": "media_uuid",
    "cta": {
      "label": "Get Started",
      "url": "/signup",
      "variant": "primary"
    }
  },
  "styles": {
    "className": "",
    "customCss": ""
  },
  "visibility": {
    "desktop": true,
    "tablet": true,
    "mobile": true
  }
}
```

---

## Component Type Registry

Each component type is defined by a schema:

```json
{
  "type": "hero",
  "label": "Hero Banner",
  "category": "headers",
  "icon": "layout-top",
  "description": "Full-width hero with title, subtitle, image, and CTA",
  "props": {
    "title": { "type": "text", "label": "Title", "required": true, "default": "Heading" },
    "subtitle": { "type": "text", "label": "Subtitle", "default": "" },
    "alignment": { "type": "select", "options": ["left", "center", "right"], "default": "center" },
    "backgroundImage": { "type": "media", "accept": "image/*" },
    "cta": { "type": "object", "schema": {
      "label": { "type": "text", "default": "Learn More" },
      "url": { "type": "url", "default": "#" },
      "variant": { "type": "select", "options": ["primary", "secondary", "ghost"], "default": "primary" }
    }}
  },
  "defaults": {
    "title": "Your Headline Here",
    "alignment": "center"
  }
}
```

### Field Types

| Type | Description | UI Control |
|------|-------------|-----------|
| `text` | Single-line string | Input |
| `richtext` | HTML content | TipTap editor |
| `number` | Numeric value | Number input |
| `boolean` | True/false | Toggle |
| `select` | One of options | Dropdown |
| `multiselect` | Many of options | Checkbox group |
| `media` | Reference to media asset | Media picker |
| `url` | URL string | URL input with validation |
| `color` | Hex/RGB color | Color picker |
| `object` | Nested fields | Fieldset |
| `array` | Repeatable items | Repeater |
| `reference` | Link to another page/entity | Entity picker |

---

## Media Schema

```json
{
  "id": "media_uuid",
  "siteId": "site_uuid",
  "filename": "hero-banner.jpg",
  "originalName": "DSC_0042.jpg",
  "mimeType": "image/jpeg",
  "size": 245000,
  "dimensions": { "width": 1920, "height": 1080 },
  "storageKey": "sites/site_uuid/media/hero-banner.jpg",
  "variants": {
    "thumbnail": "sites/site_uuid/media/hero-banner_thumb.webp",
    "medium": "sites/site_uuid/media/hero-banner_md.webp",
    "large": "sites/site_uuid/media/hero-banner_lg.webp"
  },
  "alt": "Mountain landscape at sunset",
  "folder": "/backgrounds",
  "tags": ["hero", "landscape"],
  "createdAt": "2026-05-22T10:00:00Z"
}
```

---

## Menu Schema

```json
{
  "id": "menu_uuid",
  "siteId": "site_uuid",
  "name": "main-navigation",
  "items": [
    {
      "id": "item_uuid",
      "label": "Products",
      "url": "/products",
      "target": "_self",
      "children": [
        { "id": "item_uuid2", "label": "CMS", "url": "/products/cms", "children": [] }
      ]
    }
  ]
}
```

---

## Versioning Model

```
Page (current pointer)
  └── PageVersion 1  (initial)
  └── PageVersion 2  (edit title)
  └── PageVersion 3  (add section)  ← published
  └── PageVersion 4  (draft edit)   ← current draft
```

- Every save creates a new version (append-only)
- `publishedVersionId` points to the live version
- `currentVersionId` points to the latest draft
- Diff between versions: JSON Patch (RFC 6902)
- Retention: last 100 versions kept, older archived to cold storage

---

*This model is the contract between page builder, API, and renderer. Changes require a migration plan.*
