# Gravinox CMS — Component Catalog

**Date:** 22 May 2026 | **Status:** Draft  
**Figma Source:** [Bootstrap 5 Design System UI Kit](https://www.figma.com/design/r6qgFVNmSCWKWNHyiAQIZM)

---

## Build Order (Priority Phases)

### Sprint 1 — Foundation (Week 1-2)
| # | Component | Category | Figma Node | Acceptance Criteria |
|---|-----------|----------|-----------|-------------------|
| 1 | Button | Atoms | Buttons | All variants (primary, secondary, outline, ghost, danger), 3 sizes, disabled state, loading state, icon support |
| 2 | Input | Atoms | Forms/Input | Text, email, password, number, with label, error state, helper text, icon prefix/suffix |
| 3 | Badge | Atoms | Badges | 6 colors, pill variant, dot variant, with icon |
| 4 | Alert | Molecules | Alerts | Info, success, warning, error, dismissible, with icon |
| 5 | Card | Molecules | Cards | Default, with image, with footer, interactive (hover), loading skeleton |

### Sprint 2 — Navigation (Week 3-4)
| # | Component | Category | Acceptance Criteria |
|---|-----------|----------|-------------------|
| 6 | Sidebar Nav | Organisms | Collapsible, active state, icon + label, nested items, mobile drawer |
| 7 | Top Bar | Organisms | Title, actions slot, breadcrumb, responsive |
| 8 | Tabs | Molecules | Default, pills, underline, vertical, keyboard navigable |
| 9 | Breadcrumb | Molecules | Auto-generated from route, custom separator, truncation |
| 10 | Dropdown | Molecules | Menu items, dividers, icons, keyboard nav, positioning |

### Sprint 3 — Data Display (Week 5-6)
| # | Component | Category | Acceptance Criteria |
|---|-----------|----------|-------------------|
| 11 | Table | Organisms | Sortable, selectable rows, pagination, responsive (card view on mobile) |
| 12 | Modal | Organisms | Sizes (sm/md/lg/full), close on escape, focus trap, scroll lock |
| 13 | Toast | Molecules | Auto-dismiss, stack, action button, position options |
| 14 | Tooltip | Atoms | 4 positions, delay, keyboard accessible |
| 15 | Progress | Atoms | Bar, circular, steps, animated, with label |

### Sprint 4 — Forms (Week 7-8)
| # | Component | Category | Acceptance Criteria |
|---|-----------|----------|-------------------|
| 16 | Select | Molecules | Single, multi, searchable, creatable, async options |
| 17 | Checkbox / Radio | Atoms | Group, indeterminate, custom styling |
| 18 | Toggle | Atoms | On/off, with label, disabled |
| 19 | Textarea | Atoms | Auto-resize, character count, max length |
| 20 | File Upload | Molecules | Drag zone, preview, progress, multi-file |

### Sprint 5 — Page Builder Components (Week 9-12)
| # | Component | Category | Acceptance Criteria |
|---|-----------|----------|-------------------|
| 21 | Hero | Sections | Title, subtitle, CTA, background image/color, alignment options |
| 22 | Card Grid | Sections | 2-4 columns, responsive, configurable card content |
| 23 | Text Block | Sections | Rich text, heading levels, alignment |
| 24 | Image + Text | Sections | Side-by-side, reversible, responsive stack |
| 25 | Accordion | Sections | Multiple items, single/multi expand, animated |
| 26 | Testimonials | Sections | Carousel or grid, avatar, quote, attribution |
| 27 | CTA Banner | Sections | Title, description, button, background |
| 28 | Footer | Sections | Columns, links, social icons, copyright |
| 29 | Navigation Bar | Sections | Logo, links, mobile hamburger, sticky option |
| 30 | Form Section | Sections | Configurable fields, submit action, validation |

---

## Component Specification Template

Each component must include:

```
/components/<name>/
├── <Name>.svelte          # Component implementation (or .html for Phase 1)
├── <Name>.test.js         # Unit tests
├── <Name>.stories.js      # Visual variants (Storybook-style)
├── README.md              # Usage docs, props table, examples
└── schema.json            # Page builder property schema
```

### Props Documentation Format

| Prop | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| `variant` | `'primary' \| 'secondary'` | `'primary'` | No | Visual style |
| `size` | `'sm' \| 'md' \| 'lg'` | `'md'` | No | Size variant |
| `disabled` | `boolean` | `false` | No | Disabled state |
| `loading` | `boolean` | `false` | No | Show spinner |

---

## Quality Checklist (per component)

- [ ] Renders correctly in light and dark mode
- [ ] Responsive (mobile, tablet, desktop)
- [ ] Keyboard accessible (focus, activation)
- [ ] Screen reader tested (ARIA labels, roles)
- [ ] All variants visually match Figma
- [ ] Unit tests pass (props, events, states)
- [ ] No console errors or warnings
- [ ] Tailwind classes only (no custom CSS unless necessary)
- [ ] Documented with usage examples

---

*Components are built incrementally. Each sprint delivers usable, tested components.*
