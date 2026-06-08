# Gravinox CMS — UX/UI Design System Document

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Author:** Senior UX/UI Designer  
**Status:** Draft

---

## 1. Design Philosophy

### Core Principles

1. **Clarity** — Every interface element has a clear purpose. No ambiguity in actions or outcomes.
2. **Speed** — Interactions feel instant. Optimistic UI, skeleton loading, zero unnecessary steps.
3. **Delight** — Micro-interactions, smooth transitions, and thoughtful details that make work enjoyable.
4. **Accessibility** — WCAG 2.1 AA minimum. Every user, regardless of ability, has full access.

### Design Tenets

- Content is king — the UI should disappear when users are creating
- Progressive disclosure — show only what's needed, reveal complexity on demand
- Consistency over novelty — predictable patterns reduce cognitive load
- Mobile-aware admin — tablet editing is a first-class experience
- Dark mode is not an afterthought — designed simultaneously with light mode

---

## 2. Design System Architecture

### Bootstrap 5 UI Kit → Tailwind CSS Pipeline

```
Figma (Bootstrap 5 Design System UI Kit)
    ↓ Extract design tokens
Design Tokens (JSON)
    ↓ Transform to Tailwind config
tailwind.config.js (custom theme)
    ↓ Utility classes + @apply
Component Library (HTML + Tailwind)
    ↓ Compose
Page Templates
```

### Mapping Strategy

| Bootstrap 5 Concept | Tailwind CSS Implementation |
|---------------------|---------------------------|
| `.btn-primary` | `bg-primary-600 text-white px-4 py-2 rounded-lg` |
| `.card` | `bg-surface border border-border rounded-xl shadow-sm` |
| `.form-control` | `w-full px-3 py-2 border border-border rounded-lg focus:ring-2` |
| `.navbar` | `flex items-center justify-between px-6 py-3 bg-surface` |
| `.modal` | `fixed inset-0 z-50 flex items-center justify-center` |
| Grid system | `grid grid-cols-12 gap-4` or flexbox utilities |
| Spacing scale | Custom spacing scale in tailwind.config.js |
| Color palette | Extended palette with semantic naming |

---

## 3. Component Library Strategy

### Atomic Design Hierarchy

#### Atoms (Smallest building blocks)
- Button, Input, Label, Badge, Icon, Avatar, Spinner, Divider, Tooltip

#### Molecules (Combinations of atoms)
- Form Field (label + input + error), Search Bar, Card Header, Stat Card, Nav Item, Breadcrumb Item

#### Organisms (Complex UI sections)
- Sidebar Navigation, Top Bar, Page Card Grid, Media Gallery, Settings Form, Data Table

#### Templates (Page-level layouts)
- Dashboard Layout, Builder Layout (3-panel), Settings Layout, List/Detail Layout

#### Pages (Specific instances)
- Dashboard, Page List, Page Builder, Media Library, Menu Builder, Settings

---

## 4. Core User Flows

### 4.1 Dashboard Overview
```
Open App → Dashboard loads → View stats cards → See recent pages → Quick actions
```
**Key UX decisions:**
- Greeting with time-of-day context
- Stats cards show trend indicators (↑↓)
- Recent pages as cards with thumbnail, title, status, last modified
- Quick action buttons: New Page, View Site, Upload Media

### 4.2 Page Creation & Editing
```
Click "New Page" → Choose template or blank → Name page → Enter builder →
Add sections → Configure components → Preview → Publish
```
**Key UX decisions:**
- Template picker as a modal gallery with live previews
- Builder uses 3-panel layout: component sidebar | canvas | property inspector
- Drag-and-drop with visual drop indicators
- Auto-save every 30 seconds with manual save option
- Preview in new tab with responsive viewport switcher

### 4.3 Media Management
```
Navigate to Media → View grid/list → Upload (drag or click) → 
Organize in folders → Select for use in builder
```
**Key UX decisions:**
- Grid view default with list view toggle
- Drag-and-drop upload zone
- Inline rename, folder organization
- Image preview with metadata panel
- Bulk select and actions

### 4.4 Menu Configuration
```
Navigate to Menu → View tree structure → Add/remove items →
Drag to reorder → Configure links → Save
```
**Key UX decisions:**
- Tree view with indentation for hierarchy
- Drag handles for reordering
- Inline editing of labels and URLs
- Preview of menu as it would appear on site

### 4.5 Settings & Site Configuration
```
Navigate to Settings → Choose category → Edit fields → Save
```
**Key UX decisions:**
- Categorized settings (General, SEO, Theme, Integrations)
- Form validation with inline errors
- Save confirmation toast
- Dangerous actions (delete site) require confirmation dialog

### 4.6 Publishing Workflow
```
Edit page → Click Publish → Review changes → Confirm → Live
```
**Key UX decisions:**
- Draft/Published status clearly visible
- Publish button shows diff of changes
- Scheduled publishing option
- Rollback to previous version available

---

## 5. Information Architecture

### Site Map
```
Gravinox CMS
├── Dashboard (/)
├── Pages (/pages)
│   ├── Page List
│   └── Page Builder (/pages/:id/edit)
├── Media (/media)
├── Menu (/menu)
├── Settings (/settings)
│   ├── General
│   ├── SEO
│   ├── Theme
│   └── Integrations
└── (Future) Analytics, Commerce, Plugins
```

### Navigation Hierarchy
- **Level 1:** Sidebar primary nav (Dashboard, Pages, Media, Menu, Settings)
- **Level 2:** Sub-navigation within sections (tabs or secondary nav)
- **Level 3:** Contextual actions (toolbar buttons, dropdown menus)
- **Level 4:** Modal/drawer overlays for focused tasks

---

## 6. Responsive Strategy

### Breakpoints (Tailwind defaults extended)

| Breakpoint | Width | Target |
|-----------|-------|--------|
| `sm` | 640px | Mobile landscape |
| `md` | 768px | Tablet portrait |
| `lg` | 1024px | Tablet landscape / small laptop |
| `xl` | 1280px | Desktop |
| `2xl` | 1536px | Large desktop |

### Admin on Tablet
- Sidebar collapses to icon-only rail on `md`
- Builder switches to single-panel with bottom sheet for properties
- Touch-friendly drag handles (larger hit targets, 44px minimum)
- Swipe gestures for panel switching

### Responsive Patterns
| Pattern | Desktop | Tablet | Mobile |
|---------|---------|--------|--------|
| Sidebar | Full 240px | Icon rail 64px | Hidden (hamburger) |
| Builder | 3-panel | 2-panel + drawer | Single panel |
| Cards grid | 3-4 columns | 2 columns | 1 column |
| Data tables | Full | Horizontal scroll | Card view |

---

## 7. Accessibility Standards

### WCAG 2.1 AA Compliance

#### Color & Contrast
- Minimum 4.5:1 contrast ratio for normal text
- Minimum 3:1 for large text and UI components
- Never rely on color alone to convey information
- Focus indicators visible in both light and dark themes

#### Keyboard Navigation
- All interactive elements reachable via Tab
- Logical tab order following visual layout
- Skip-to-content link on every page
- Keyboard shortcuts for power users (with discoverability)
- Escape closes modals/drawers
- Arrow keys navigate within components (tabs, menus, trees)

#### Screen Readers
- Semantic HTML (nav, main, aside, article, section)
- ARIA labels on icon-only buttons
- Live regions for dynamic content updates
- Meaningful alt text on images
- Form fields associated with labels

#### Motion & Animation
- `prefers-reduced-motion` respected globally
- No auto-playing animations
- Transitions under 300ms
- No flashing content (3 flashes/second limit)

#### Forms
- Visible labels (not placeholder-only)
- Error messages associated with fields via `aria-describedby`
- Required fields marked with both visual and ARIA indicators
- Autocomplete attributes where appropriate

---

## 8. Theming System

### CSS Variable Architecture

```css
:root {
  /* Semantic tokens */
  --gx-color-primary: theme('colors.violet.600');
  --gx-color-surface: theme('colors.white');
  --gx-color-background: theme('colors.gray.50');
  --gx-color-border: theme('colors.gray.200');
  --gx-color-text: theme('colors.gray.900');
  --gx-color-text-muted: theme('colors.gray.500');
  --gx-color-success: theme('colors.emerald.600');
  --gx-color-warning: theme('colors.amber.500');
  --gx-color-error: theme('colors.red.600');
  
  /* Layout tokens */
  --gx-sidebar-width: 240px;
  --gx-topbar-height: 56px;
  --gx-radius: 8px;
  --gx-shadow: 0 1px 3px rgba(0,0,0,0.08);
}

[data-theme="dark"] {
  --gx-color-surface: theme('colors.gray.900');
  --gx-color-background: theme('colors.gray.950');
  --gx-color-border: theme('colors.gray.700');
  --gx-color-text: theme('colors.gray.100');
  --gx-color-text-muted: theme('colors.gray.400');
}
```

### Three-Layer Token Architecture
1. **Global tokens** — Raw values (colors, sizes, fonts)
2. **Semantic tokens** — Purpose-based (primary, surface, error)
3. **Component tokens** — Scoped overrides (button-bg, card-border)

---

## 9. Interaction Patterns

### Drag-and-Drop
- Visual ghost element follows cursor
- Drop zones highlight with dashed border + color change
- Smooth animation on drop (200ms ease)
- Keyboard alternative: select + move with arrow keys
- Cancel with Escape

### Inline Editing
- Double-click or pencil icon to enter edit mode
- Contenteditable for text, input overlay for structured data
- Save on blur or Enter, cancel on Escape
- Visual indicator of edit mode (subtle border/highlight)

### Real-time Preview
- Split-pane or new tab preview
- Changes reflect within 100ms
- Responsive viewport switcher (desktop/tablet/mobile)
- Device frame overlay option

### Undo/Redo
- Ctrl+Z / Ctrl+Shift+Z (Cmd on Mac)
- History panel showing named actions
- 50-step undo stack minimum
- Visual diff on hover over history items

---

## 10. Component Inventory (from Figma Bootstrap 5 Kit)

| Component | Variants | Tailwind Base Classes |
|-----------|----------|---------------------|
| **Button** | Primary, Secondary, Outline, Ghost, Danger, Sizes (sm/md/lg) | `inline-flex items-center justify-center font-medium rounded-lg transition-colors` |
| **Input** | Text, Email, Password, Number, Textarea, with/without icon | `w-full border rounded-lg px-3 py-2 focus:ring-2 focus:ring-primary-500` |
| **Select** | Single, Multi, Searchable | `border rounded-lg px-3 py-2` |
| **Card** | Default, Elevated, Interactive, Media | `bg-surface border rounded-xl p-4 shadow-sm` |
| **Modal** | Small, Medium, Large, Full-screen | `fixed inset-0 z-50 flex items-center justify-center` |
| **Alert** | Info, Success, Warning, Error, Dismissible | `flex items-start gap-3 p-4 rounded-lg border` |
| **Navigation** | Horizontal, Vertical, Tabs, Pills | `flex gap-1` |
| **Table** | Default, Striped, Hoverable, Compact | `w-full text-sm` |
| **Badge** | Default, Pill, Dot, with icon | `inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium` |
| **Tooltip** | Top, Right, Bottom, Left | `absolute z-50 px-2 py-1 text-xs rounded bg-gray-900 text-white` |
| **Dropdown** | Menu, Select, Context | `absolute z-40 bg-surface border rounded-lg shadow-lg py-1` |
| **Tabs** | Default, Pills, Underline | `flex border-b` |
| **Accordion** | Default, Flush, Always-open | `border rounded-lg divide-y` |
| **Breadcrumb** | Default, with icons | `flex items-center gap-2 text-sm` |
| **Pagination** | Default, Simple (prev/next), Compact | `flex items-center gap-1` |
| **Progress** | Bar, Circular, Steps | `h-2 bg-gray-200 rounded-full overflow-hidden` |
| **Toast** | Info, Success, Warning, Error, with action | `fixed bottom-4 right-4 z-50 flex items-start gap-3 p-4 rounded-lg shadow-lg` |

---

## 11. Page Builder UX

### Layout
```
┌─────────────────────────────────────────────────────────┐
│ Topbar: [← Back] Page Title        [Preview] [Publish]  │
├────────┬────────────────────────────────┬───────────────┤
│        │                                │               │
│ Comp.  │         Canvas                 │  Property     │
│ Panel  │    (Visual editing area)       │  Inspector    │
│ 280px  │                                │    320px      │
│        │                                │               │
│ - Add  │  ┌──────────────────────┐      │  Component:   │
│ - Tree │  │   Section 1          │      │  - Settings   │
│ - Srch │  │   [Hero Component]   │      │  - Style      │
│        │  └──────────────────────┘      │  - Advanced   │
│        │  ┌──────────────────────┐      │               │
│        │  │   Section 2          │      │               │
│        │  │   [Content Block]    │      │               │
│        │  └──────────────────────┘      │               │
│        │                                │               │
│        │  [+ Add Section]               │               │
│        │                                │               │
├────────┴────────────────────────────────┴───────────────┤
│ Status bar: Auto-saved 2m ago | 3 sections | Draft      │
└─────────────────────────────────────────────────────────┘
```

### Component Panel (Left)
- Searchable component list grouped by category
- Drag from panel to canvas
- Layer tree view (toggle) showing page structure
- Collapsible to icon-only rail

### Canvas (Center)
- WYSIWYG representation of the page
- Click to select components
- Hover shows component boundaries
- Section controls: move up/down, duplicate, delete
- Responsive viewport toggle in topbar

### Property Inspector (Right)
- Context-sensitive: shows selected component's properties
- Tabbed: Content | Style | Advanced
- Form fields mapped to component schema
- Real-time preview of changes
- Collapsible

---

## 12. Design Tokens

### Colors
```
Primary:    50-950 scale (violet)
Gray:       50-950 scale (neutral)
Success:    50-950 scale (emerald)
Warning:    50-950 scale (amber)
Error:      50-950 scale (red)
Info:       50-950 scale (blue)
```

### Typography
| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Display | 2.25rem (36px) | 700 | 1.2 |
| H1 | 1.875rem (30px) | 700 | 1.3 |
| H2 | 1.5rem (24px) | 600 | 1.35 |
| H3 | 1.25rem (20px) | 600 | 1.4 |
| Body | 0.875rem (14px) | 400 | 1.5 |
| Small | 0.75rem (12px) | 400 | 1.5 |
| Caption | 0.6875rem (11px) | 500 | 1.4 |
| Code | 0.8125rem (13px) | 400 | 1.6 |

### Spacing Scale
```
0: 0px    1: 4px    2: 8px    3: 12px
4: 16px   5: 20px   6: 24px   8: 32px
10: 40px  12: 48px  16: 64px  20: 80px
```

### Shadows
```
xs:  0 1px 2px rgba(0,0,0,0.05)
sm:  0 1px 3px rgba(0,0,0,0.08)
md:  0 4px 6px rgba(0,0,0,0.07)
lg:  0 10px 15px rgba(0,0,0,0.1)
xl:  0 20px 25px rgba(0,0,0,0.15)
```

### Border Radius
```
none: 0      sm: 4px    md: 6px    lg: 8px
xl: 12px     2xl: 16px  full: 9999px
```

---

*This design system evolves with the product. All decisions are documented and versioned alongside the codebase.*
