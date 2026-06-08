# Gravinox CMS — UX/UI Design System Document

**Version:** 1.0  
**Date:** 2026-05-22  
**Author:** Senior UX/UI Designer  
**Figma Source:** [Bootstrap 5 Design System UI Kit](https://www.figma.com/design/r6qgFVNmSCWKWNHyiAQIZM/Bootstrap-5-Design-System---UI-Kit--Community-?node-id=0-1&m=dev&t=aLFpqLEyRoxLSc7y-1)

---

## 1. Design Philosophy

### Core Principles

| Principle | Description |
|-----------|-------------|
| **Clarity** | Every interface element communicates its purpose instantly. Zero ambiguity in labels, icons, and affordances. Content creators should never wonder "what does this do?" |
| **Speed** | Performance is a feature. Sub-100ms interaction feedback, optimistic UI updates, lazy-loaded panels, and skeleton screens ensure the CMS feels instantaneous. |
| **Delight** | Micro-interactions, smooth transitions, and contextual animations reward user actions without distracting from the task. |
| **Accessibility** | WCAG 2.1 AA as the baseline, not the ceiling. Every user, regardless of ability, device, or context, can manage their content effectively. |

### Design Tenets

1. **Content-first** — The UI recedes; user content takes center stage.
2. **Progressive disclosure** — Show only what's needed now; reveal complexity on demand.
3. **Consistent vocabulary** — One term per concept across the entire platform.
4. **Forgiving interactions** — Undo everywhere, confirm destructive actions, auto-save drafts.
5. **Enterprise-ready** — Multi-tenant, role-aware UI that scales from solo creators to large teams.

---

## 2. Design System Architecture

### Bootstrap 5 UI Kit → Tailwind CSS Adaptation

We use the Bootstrap 5 Figma UI Kit as our **design reference** and translate its visual language into **Tailwind CSS utility classes** and custom design tokens.

```
┌─────────────────────────────────────────────────┐
│  Figma (Bootstrap 5 UI Kit)                     │
│  ─ Visual specs, spacing, color, typography     │
└──────────────────────┬──────────────────────────┘
                       │ Extract tokens
                       ▼
┌─────────────────────────────────────────────────┐
│  Design Tokens (JSON / CSS Variables)           │
│  ─ colors, spacing, radii, shadows, fonts       │
└──────────────────────┬──────────────────────────┘
                       │ Feed into
                       ▼
┌─────────────────────────────────────────────────┐
│  tailwind.config.js                             │
│  ─ Extended theme using design tokens           │
└──────────────────────┬──────────────────────────┘
                       │ Consumed by
                       ▼
┌─────────────────────────────────────────────────┐
│  Component Library (React/Vue)                  │
│  ─ Atomic components styled with Tailwind       │
└─────────────────────────────────────────────────┘
```

### Mapping Strategy

| Bootstrap 5 Concept | Tailwind Implementation |
|---------------------|------------------------|
| `.btn-primary` | `bg-primary-600 text-white hover:bg-primary-700 rounded-md px-4 py-2` |
| `.card` | `bg-white dark:bg-gray-800 rounded-lg shadow-sm border border-gray-200` |
| `.form-control` | `w-full border border-gray-300 rounded-md px-3 py-2 focus:ring-2 focus:ring-primary-500` |
| Spacing (0.25rem units) | Tailwind's default spacing scale (1 = 0.25rem) |
| Breakpoints (sm/md/lg/xl/xxl) | Tailwind breakpoints (sm:640, md:768, lg:1024, xl:1280, 2xl:1536) |

---

## 3. Component Library Strategy

### Atomic Design Hierarchy

```
Pages
  └── Templates
        └── Organisms
              └── Molecules
                    └── Atoms
```

#### Atoms
Smallest indivisible UI elements:
- Button, Input, Label, Icon, Badge, Avatar, Spinner, Checkbox, Radio, Toggle, Tooltip

#### Molecules
Combinations of atoms forming functional units:
- Search bar (input + icon + button)
- Form field (label + input + helper text + error message)
- Card header (avatar + title + badge)
- Breadcrumb item (link + separator icon)
- Notification item (icon + text + timestamp + action)

#### Organisms
Complex UI sections composed of molecules:
- Navigation sidebar
- Data table with sorting/filtering/pagination
- Media gallery grid
- Page builder toolbar
- Settings form section
- Publishing status bar

#### Templates
Page-level layouts defining content zones:
- Dashboard layout (sidebar + topbar + main content area)
- Builder layout (sidebar panel + canvas + property inspector)
- Settings layout (vertical tabs + form area)
- Media library layout (toolbar + grid/list view + detail panel)

#### Pages
Specific instances of templates with real content:
- Dashboard, Page Editor, Media Manager, Menu Builder, Site Settings, User Management

---

## 4. Core User Flows

### 4.1 Dashboard Overview

```
Login → Dashboard
         ├── Quick Stats (pages, visits, media count, last published)
         ├── Recent Activity Feed
         ├── Quick Actions (New Page, Upload Media, View Site)
         ├── Content Status Overview (Draft / Review / Published)
         └── System Notifications
```

**Key UX Decisions:**
- Personalized greeting with role-aware content
- Drag-to-reorder dashboard widgets
- Skeleton loading states for each card
- Empty states with guided onboarding for new users

### 4.2 Page Creation & Editing (Drag-and-Drop Builder)

```
Dashboard → Pages List → "+ New Page"
  → Choose Template (or Blank)
    → Page Builder Opens:
        ├── Left: Component Panel (searchable, categorized)
        ├── Center: Live Canvas (WYSIWYG)
        ├── Right: Property Inspector (context-sensitive)
        └── Bottom: Layer Tree (optional, collapsible)
    → Drag component to canvas
    → Select component → Edit properties
    → Preview (responsive toggle: desktop/tablet/mobile)
    → Save Draft / Submit for Review / Publish
```

**Key UX Decisions:**
- Auto-save every 30 seconds with visual indicator
- Undo/Redo stack (Cmd+Z / Cmd+Shift+Z)
- Component search with fuzzy matching
- Snap-to-grid with visual guides
- Inline text editing (double-click to edit)
- Version history with visual diff

### 4.3 Media Management

```
Dashboard → Media Library
  ├── Upload (drag-and-drop zone + file picker)
  ├── Browse (grid/list toggle, folder navigation)
  ├── Search & Filter (type, date, size, tags)
  ├── Select → Preview Panel (metadata, usage, alt text)
  └── Actions: Rename, Move, Delete, Edit (crop/resize), Copy URL
```

**Key UX Decisions:**
- Bulk upload with progress indicators
- Image optimization suggestions (WebP conversion, compression)
- Alt text prompts for accessibility compliance
- "Used in" reference tracking to prevent orphan deletions
- Lazy-loaded thumbnails with blur-up placeholders

### 4.4 Menu Configuration

```
Dashboard → Menus
  ├── Select Menu (Header, Footer, Sidebar, Custom)
  ├── Add Items (Pages, Custom Links, Categories)
  ├── Drag to Reorder / Nest (indent for sub-items)
  ├── Edit Item (label, URL, target, icon, visibility rules)
  └── Save → Preview in context
```

**Key UX Decisions:**
- Visual tree with drag handles and nesting indicators
- Maximum 3 levels of nesting (with warning at limit)
- Live preview of menu in site header/footer
- Conditional visibility rules (logged-in, role-based, device)

### 4.5 Settings & Site Configuration

```
Dashboard → Settings
  ├── General (site name, tagline, logo, favicon)
  ├── SEO (meta defaults, sitemap, robots.txt)
  ├── Appearance (theme selection, colors, fonts)
  ├── Users & Roles (invite, permissions matrix)
  ├── Integrations (analytics, email, CDN, APIs)
  ├── Performance (caching, lazy loading, CDN)
  └── Advanced (custom code injection, redirects, backups)
```

**Key UX Decisions:**
- Vertical tab navigation for settings categories
- Inline validation with real-time feedback
- "Unsaved changes" warning on navigation away
- Role-based visibility (admins see all; editors see subset)

### 4.6 Publishing Workflow

```
Draft → Submit for Review → Approved → Schedule/Publish
  │         │                    │
  │         ├── Rejected         ├── Unpublish
  │         │   (with comments)  │
  │         ▼                    ▼
  │     Revise & Resubmit    Archive
  ▼
Auto-saved
```

**Key UX Decisions:**
- Visual status badges (Draft=gray, Review=amber, Published=green)
- Side-by-side diff for reviewers
- Scheduled publishing with timezone awareness
- One-click rollback to previous version
- Publish confirmation with SEO checklist


---

## 5. Information Architecture

### Site Map

```
Gravinox CMS Admin
├── Dashboard
├── Content
│   ├── Pages (list, create, edit)
│   ├── Blog Posts (list, create, edit)
│   ├── Components (reusable blocks)
│   └── Categories & Tags
├── Media Library
│   ├── Images
│   ├── Videos
│   ├── Documents
│   └── Folders
├── Menus
│   ├── Header Navigation
│   ├── Footer Navigation
│   └── Custom Menus
├── Appearance
│   ├── Themes
│   ├── Customizer (colors, fonts, layout)
│   └── Custom CSS/JS
├── Users
│   ├── All Users
│   ├── Roles & Permissions
│   └── Invite
├── Settings
│   ├── General
│   ├── SEO
│   ├── Performance
│   ├── Integrations
│   └── Advanced
├── Analytics (overview, pages, traffic)
└── Help & Support
```

### Navigation Hierarchy

**Primary Navigation:** Collapsible left sidebar (icon + label, collapses to icon-only)  
**Secondary Navigation:** Horizontal tabs or vertical sub-nav within sections  
**Tertiary Navigation:** Breadcrumbs for deep pages  
**Contextual Navigation:** Right-click menus, action dropdowns on list items  

### Navigation Principles
- Maximum 2 clicks to reach any primary function
- Persistent sidebar with active state indicators
- Recent items and favorites for power users
- Global search (Cmd+K) with instant results across all content types

---

## 6. Responsive Strategy

### Mobile-First Approach

All components are designed mobile-first and enhanced for larger viewports.

### Breakpoints

| Breakpoint | Width | Target | Admin Behavior |
|------------|-------|--------|----------------|
| `sm` | 640px | Mobile landscape | Single column, bottom nav |
| `md` | 768px | Tablet portrait | Collapsible sidebar, simplified builder |
| `lg` | 1024px | Tablet landscape / small laptop | Full sidebar, builder with panels |
| `xl` | 1280px | Desktop | Full experience, multi-panel layouts |
| `2xl` | 1536px | Large desktop | Extended canvas, side-by-side preview |

### Admin on Tablet

- Sidebar collapses to overlay drawer (swipe to open)
- Page builder switches to sequential mode (panel → canvas → properties)
- Drag-and-drop uses long-press to initiate
- Touch-friendly hit targets (minimum 44×44px)
- Floating action button for primary actions

### Responsive Patterns

| Pattern | Usage |
|---------|-------|
| Stack | Forms, settings panels on mobile |
| Off-canvas | Sidebar navigation on tablet |
| Priority+ | Navigation items overflow to "More" menu |
| Responsive tables | Horizontal scroll or card-based on mobile |
| Adaptive density | Compact mode on smaller screens |

---

## 7. Accessibility Standards

### WCAG 2.1 AA Compliance

#### Color & Contrast
- Minimum 4.5:1 contrast ratio for normal text
- Minimum 3:1 for large text (18px+ or 14px+ bold)
- Minimum 3:1 for UI components and graphical objects
- Never rely on color alone to convey information (use icons + text)

#### Keyboard Navigation
- All interactive elements reachable via Tab key
- Logical tab order following visual layout
- Visible focus indicators (2px ring, offset, high contrast)
- Skip-to-content link as first focusable element
- Keyboard shortcuts for power users (with discoverability via `?` key)
- Escape key closes modals, dropdowns, and overlays
- Arrow keys navigate within composite widgets (tabs, menus, trees)

#### Screen Reader Support
- Semantic HTML5 elements (`nav`, `main`, `aside`, `section`, `article`)
- ARIA landmarks for all major regions
- ARIA labels for icon-only buttons
- Live regions (`aria-live`) for dynamic content updates (toasts, status changes)
- Descriptive alt text for all meaningful images
- `aria-expanded`, `aria-selected`, `aria-checked` for interactive states
- Announce page transitions in SPA navigation

#### Motion & Animation
- Respect `prefers-reduced-motion` media query
- No auto-playing animations longer than 5 seconds
- Pause/stop controls for any moving content
- Transitions under 300ms for UI feedback

#### Forms
- Every input has an associated `<label>`
- Error messages linked via `aria-describedby`
- Required fields marked with both visual indicator and `aria-required`
- Inline validation announced to screen readers
- Logical grouping with `<fieldset>` and `<legend>`

---

## 8. Theming System

### Dark/Light Mode

```css
/* CSS Variable Architecture */
:root {
  --color-bg-primary: #ffffff;
  --color-bg-secondary: #f8fafc;
  --color-bg-tertiary: #f1f5f9;
  --color-text-primary: #0f172a;
  --color-text-secondary: #475569;
  --color-text-muted: #94a3b8;
  --color-border: #e2e8f0;
  --color-surface: #ffffff;
  --color-overlay: rgba(0, 0, 0, 0.5);
}

[data-theme="dark"] {
  --color-bg-primary: #0f172a;
  --color-bg-secondary: #1e293b;
  --color-bg-tertiary: #334155;
  --color-text-primary: #f8fafc;
  --color-text-secondary: #cbd5e1;
  --color-text-muted: #64748b;
  --color-border: #334155;
  --color-surface: #1e293b;
  --color-overlay: rgba(0, 0, 0, 0.7);
}
```

### Theme Detection & Switching
- Auto-detect system preference via `prefers-color-scheme`
- Manual toggle in top bar (sun/moon icon)
- Persist preference in localStorage
- Smooth transition (150ms) between themes
- No flash of unstyled content (FOUC) on load

### Custom Brand Themes

Gravinox supports white-label theming for enterprise clients:

```
Brand Theme = {
  primaryColor: "#2563eb",    → generates full shade scale (50-950)
  secondaryColor: "#7c3aed",
  accentColor: "#06b6d4",
  fontFamily: "Inter",
  borderRadius: "0.5rem",     → applied globally
  logoUrl: "/brand/logo.svg",
  faviconUrl: "/brand/favicon.ico"
}
```

### CSS Variable Architecture

```
Layer 1: Primitive tokens    → raw values (blue-600: #2563eb)
Layer 2: Semantic tokens     → purpose-based (color-action-primary: var(--blue-600))
Layer 3: Component tokens    → scoped (btn-primary-bg: var(--color-action-primary))
```

This three-layer system allows theme changes to cascade without touching component code.


---

## 9. Interaction Patterns

### Drag-and-Drop

| Aspect | Implementation |
|--------|---------------|
| Initiation | Mouse: click + drag (150ms threshold). Touch: long-press (300ms) |
| Visual feedback | Ghost element at 80% opacity, drop zone highlights with dashed border |
| Constraints | Snap-to-grid (8px), alignment guides, boundary containment |
| Accessibility | Keyboard alternative: select item → arrow keys to move → Enter to place |
| Cancel | Escape key or drop outside valid zone returns to original position |
| Multi-select | Shift+click for range, Cmd+click for individual, then drag group |

### Inline Editing

- Double-click text to enter edit mode
- Contenteditable with floating toolbar (bold, italic, link, heading)
- Click outside or press Escape to exit edit mode
- Changes auto-saved with debounce (1 second after last keystroke)
- Visual indicator: subtle blue border around editable region on hover

### Real-Time Preview

- Split-pane view: editor left, preview right (resizable divider)
- Full-screen preview with device frame selector (desktop/tablet/mobile)
- Live updates as properties change (no manual refresh)
- Preview in new tab for true browser rendering
- Shareable preview links for stakeholder review (time-limited)

### Undo/Redo

- Command pattern: every mutation pushed to history stack
- Stack depth: 50 actions (configurable)
- Keyboard: Cmd+Z (undo), Cmd+Shift+Z (redo)
- Visual: undo/redo buttons in toolbar with tooltip showing action name
- Batch operations: group related changes (e.g., "Move and resize" = 1 undo step)
- Persistent across session (stored in IndexedDB until publish)

### Additional Patterns

| Pattern | Behavior |
|---------|----------|
| Optimistic updates | UI updates immediately; rolls back on server error |
| Skeleton screens | Gray placeholder shapes during data loading |
| Toast notifications | Bottom-right, auto-dismiss (5s), action button for undo |
| Confirmation dialogs | Only for destructive/irreversible actions |
| Contextual menus | Right-click on canvas elements, list items |
| Command palette | Cmd+K opens global search + actions |
| Autosave indicator | "Saved" / "Saving..." / "Unsaved changes" in status bar |

---

## 10. Component Inventory

### Mapped from Bootstrap 5 Figma UI Kit → Tailwind CSS

### Buttons

| Variant | Tailwind Classes | Usage |
|---------|-----------------|-------|
| Primary | `bg-primary-600 text-white hover:bg-primary-700 active:bg-primary-800 rounded-md px-4 py-2 font-medium transition-colors` | Primary actions (Save, Publish) |
| Secondary | `bg-white text-gray-700 border border-gray-300 hover:bg-gray-50 rounded-md px-4 py-2` | Secondary actions (Cancel, Back) |
| Danger | `bg-red-600 text-white hover:bg-red-700 rounded-md px-4 py-2` | Destructive actions (Delete) |
| Ghost | `text-gray-600 hover:bg-gray-100 rounded-md px-4 py-2` | Tertiary actions, toolbar buttons |
| Icon | `p-2 rounded-md hover:bg-gray-100 text-gray-500` | Icon-only actions with aria-label |

**Sizes:** `sm` (px-3 py-1.5 text-sm), `md` (px-4 py-2 text-sm), `lg` (px-6 py-3 text-base)  
**States:** default, hover, active, focus (ring-2 ring-primary-500 ring-offset-2), disabled (opacity-50 cursor-not-allowed)

### Forms

| Component | Tailwind Classes |
|-----------|-----------------|
| Text Input | `w-full border border-gray-300 rounded-md px-3 py-2 text-sm focus:ring-2 focus:ring-primary-500 focus:border-primary-500` |
| Textarea | Same as input + `resize-y min-h-[80px]` |
| Select | Input classes + `appearance-none bg-[url('chevron.svg')] bg-no-repeat bg-right` |
| Checkbox | `h-4 w-4 rounded border-gray-300 text-primary-600 focus:ring-primary-500` |
| Radio | `h-4 w-4 border-gray-300 text-primary-600 focus:ring-primary-500` |
| Toggle | `relative w-11 h-6 bg-gray-200 rounded-full peer-checked:bg-primary-600 transition-colors` |
| File Upload | Drop zone with `border-2 border-dashed border-gray-300 rounded-lg p-8 text-center hover:border-primary-400` |

**Validation States:**
- Error: `border-red-500 focus:ring-red-500` + red helper text
- Success: `border-green-500 focus:ring-green-500` + green helper text

### Cards

| Variant | Usage |
|---------|-------|
| Default | Content containers, dashboard widgets |
| Interactive | Clickable cards (pages list, templates) — adds `hover:shadow-md cursor-pointer transition-shadow` |
| Media | Image top + content bottom (media library grid) |
| Stat | Icon + number + label (dashboard metrics) |

**Base:** `bg-white dark:bg-gray-800 rounded-lg shadow-sm border border-gray-200 dark:border-gray-700 overflow-hidden`

### Modals

| Size | Width | Usage |
|------|-------|-------|
| Small | `max-w-sm` | Confirmations, simple prompts |
| Medium | `max-w-lg` | Forms, detail views |
| Large | `max-w-2xl` | Complex forms, previews |
| Full | `max-w-5xl` | Media picker, code editor |

**Structure:** Overlay (`bg-black/50`) + centered panel with header/body/footer  
**Behavior:** Focus trap, Escape to close, click overlay to close (configurable)

### Alerts

| Type | Colors | Icon |
|------|--------|------|
| Info | `bg-blue-50 text-blue-800 border-blue-200` | ℹ️ Info circle |
| Success | `bg-green-50 text-green-800 border-green-200` | ✓ Check circle |
| Warning | `bg-amber-50 text-amber-800 border-amber-200` | ⚠️ Triangle |
| Error | `bg-red-50 text-red-800 border-red-200` | ✕ X circle |

**Features:** Dismissible (×), optional action button, icon left-aligned

### Navigation

| Component | Implementation |
|-----------|---------------|
| Sidebar | Fixed left, 256px expanded / 64px collapsed, icon + label items |
| Top bar | Sticky, contains breadcrumbs, search, notifications, user menu |
| Tabs | Horizontal underline style for content sections |
| Breadcrumbs | Slash-separated, truncated middle items on overflow |
| Pagination | Numbered pages + prev/next + "showing X of Y" |

### Tables

**Base:** `w-full text-sm text-left`  
**Header:** `bg-gray-50 dark:bg-gray-700 text-gray-600 uppercase text-xs font-medium tracking-wider`  
**Rows:** `border-b border-gray-200 hover:bg-gray-50`  
**Features:** Sortable columns (click header), row selection (checkbox), bulk actions toolbar, responsive (horizontal scroll on mobile)

### Badges

| Variant | Classes |
|---------|---------|
| Default | `inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium` |
| Status: Draft | `bg-gray-100 text-gray-700` |
| Status: Review | `bg-amber-100 text-amber-700` |
| Status: Published | `bg-green-100 text-green-700` |
| Status: Archived | `bg-red-100 text-red-700` |

### Tooltips

- Position: top (default), bottom, left, right
- Style: `bg-gray-900 text-white text-xs rounded px-2 py-1 shadow-lg`
- Trigger: hover (300ms delay) or focus
- Arrow indicator pointing to trigger element

### Dropdowns

- Trigger: button click (not hover)
- Panel: `bg-white rounded-md shadow-lg border border-gray-200 py-1 min-w-[160px]`
- Items: `px-4 py-2 text-sm hover:bg-gray-100 cursor-pointer`
- Supports: icons, dividers, nested submenus, keyboard navigation (arrows + enter)

### Tabs

| Style | Usage |
|-------|-------|
| Underline | Primary content sections (settings, page properties) |
| Pill | Filters, view toggles (grid/list) |
| Vertical | Settings sidebar navigation |

### Accordions

- Header: `flex justify-between items-center px-4 py-3 cursor-pointer hover:bg-gray-50`
- Chevron rotates 180° on expand (transition-transform)
- Content: animated height with `overflow-hidden transition-all`
- Supports: single-open or multi-open mode

### Progress Bars

- Track: `h-2 bg-gray-200 rounded-full overflow-hidden`
- Fill: `h-full bg-primary-600 rounded-full transition-all duration-300`
- Variants: determinate (percentage), indeterminate (animated pulse)
- Labels: percentage text above or inline

### Spinners

| Type | Usage |
|------|-------|
| Border spinner | `animate-spin h-5 w-5 border-2 border-primary-600 border-t-transparent rounded-full` |
| Dots | Three pulsing dots for content loading |
| Skeleton | Gray rectangles mimicking content layout |
| Full-page | Centered spinner with overlay for page transitions |

### Toasts

- Position: bottom-right stack (newest on top)
- Style: `bg-white rounded-lg shadow-xl border p-4 flex items-start gap-3`
- Auto-dismiss: 5 seconds (configurable, pausable on hover)
- Actions: optional "Undo" or "View" button
- Stacking: max 3 visible, older ones collapse


---

## 11. Page Builder UX

### Layout Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│  Top Toolbar                                                      │
│  [← Back] [Undo] [Redo] | Page Title | [Preview ▾] [Save] [Publish]│
├────────────┬─────────────────────────────────┬───────────────────┤
│            │                                 │                   │
│  Component │         Canvas                  │    Property       │
│  Panel     │                                 │    Inspector      │
│            │   ┌─────────────────────────┐   │                   │
│  [Search]  │   │                         │   │  [Element Name]   │
│            │   │    Live Preview          │   │                   │
│  Sections  │   │    of Page               │   │  Layout           │
│  ─ Hero    │   │                         │   │  ─ Width, Height  │
│  ─ Content │   │    (drag targets        │   │  ─ Margin, Pad    │
│  ─ Gallery │   │     highlighted)        │   │                   │
│  ─ CTA     │   │                         │   │  Style            │
│  ─ Footer  │   │                         │   │  ─ Colors         │
│            │   └─────────────────────────┘   │  ─ Typography     │
│  Elements  │                                 │  ─ Borders        │
│  ─ Text    │   [Desktop] [Tablet] [Mobile]   │  ─ Shadows        │
│  ─ Image   │                                 │                   │
│  ─ Button  │                                 │  Content           │
│  ─ Video   │                                 │  ─ Text, Links    │
│  ─ Form    │                                 │  ─ Media source   │
│  ─ Divider │                                 │                   │
│            │                                 │  Advanced          │
│            │                                 │  ─ CSS classes     │
│            │                                 │  ─ Animations      │
│            │                                 │  ─ Visibility      │
├────────────┴─────────────────────────────────┴───────────────────┤
│  Layer Tree (collapsible)                                         │
│  ▶ Header  ▶ Hero Section  ▶ Content Block  ▶ Footer             │
└──────────────────────────────────────────────────────────────────┘
```

### Canvas

| Feature | Behavior |
|---------|----------|
| Zoom | Cmd+scroll or zoom controls (50%–200%) |
| Pan | Space+drag or scroll |
| Selection | Click to select, Shift+click for multi-select |
| Resize | Drag handles on selected elements (8 points) |
| Move | Drag selected element, shows alignment guides |
| Responsive toggle | Switch viewport width (desktop/tablet/mobile) |
| Grid overlay | Toggle 12-column grid visualization |
| Rulers | Optional pixel rulers on top and left edges |

### Sidebar Component Panel

- **Categorized sections:** Layout, Content, Media, Forms, Commerce, Custom
- **Search:** Fuzzy search across all components with keyboard shortcut (/)
- **Drag preview:** Thumbnail + label, ghost follows cursor
- **Favorites:** Star frequently used components for quick access
- **Custom blocks:** User-saved reusable component combinations
- **Recently used:** Quick access to last 5 components dragged

### Property Inspector

- **Context-sensitive:** Shows properties relevant to selected element
- **Tabbed sections:** Layout | Style | Content | Advanced
- **Responsive overrides:** Per-breakpoint property values (icon indicates override)
- **Value inputs:** Numeric with scrub (drag to change), color picker, font selector
- **Spacing visualizer:** Box model diagram (margin/padding) with editable values
- **Computed view:** Shows final resolved values

### Layer Tree

- **Hierarchical view:** Reflects DOM structure of the page
- **Actions:** Rename, hide/show (eye icon), lock (lock icon), duplicate, delete
- **Drag to reorder:** Move layers up/down or nest inside containers
- **Selection sync:** Clicking layer selects on canvas and vice versa
- **Collapse/expand:** Manage complex nested structures
- **Search/filter:** Find layers by name or type

---

## 12. Design Tokens

### Colors

```javascript
// tailwind.config.js - colors extension
colors: {
  primary: {
    50:  '#eff6ff',
    100: '#dbeafe',
    200: '#bfdbfe',
    300: '#93c5fd',
    400: '#60a5fa',
    500: '#3b82f6',
    600: '#2563eb',  // Default primary
    700: '#1d4ed8',
    800: '#1e40af',
    900: '#1e3a8a',
    950: '#172554',
  },
  secondary: {
    50:  '#f5f3ff',
    100: '#ede9fe',
    200: '#ddd6fe',
    300: '#c4b5fd',
    400: '#a78bfa',
    500: '#8b5cf6',
    600: '#7c3aed',  // Default secondary
    700: '#6d28d9',
    800: '#5b21b6',
    900: '#4c1d95',
    950: '#2e1065',
  },
  success: {
    50: '#f0fdf4', 500: '#22c55e', 700: '#15803d',
  },
  warning: {
    50: '#fffbeb', 500: '#f59e0b', 700: '#b45309',
  },
  danger: {
    50: '#fef2f2', 500: '#ef4444', 700: '#b91c1c',
  },
  gray: {
    50:  '#f8fafc',
    100: '#f1f5f9',
    200: '#e2e8f0',
    300: '#cbd5e1',
    400: '#94a3b8',
    500: '#64748b',
    600: '#475569',
    700: '#334155',
    800: '#1e293b',
    900: '#0f172a',
    950: '#020617',
  },
}
```

### Typography

```javascript
// tailwind.config.js - typography extension
fontFamily: {
  sans: ['Inter', 'system-ui', '-apple-system', 'sans-serif'],
  mono: ['JetBrains Mono', 'Fira Code', 'monospace'],
},
fontSize: {
  'xs':   ['0.75rem',  { lineHeight: '1rem' }],      // 12px
  'sm':   ['0.875rem', { lineHeight: '1.25rem' }],   // 14px
  'base': ['1rem',     { lineHeight: '1.5rem' }],    // 16px
  'lg':   ['1.125rem', { lineHeight: '1.75rem' }],   // 18px
  'xl':   ['1.25rem',  { lineHeight: '1.75rem' }],   // 20px
  '2xl':  ['1.5rem',   { lineHeight: '2rem' }],      // 24px
  '3xl':  ['1.875rem', { lineHeight: '2.25rem' }],   // 30px
  '4xl':  ['2.25rem',  { lineHeight: '2.5rem' }],    // 36px
},
```

| Role | Token | Size | Weight | Usage |
|------|-------|------|--------|-------|
| Display | `text-4xl font-bold` | 36px | 700 | Page titles, hero headings |
| Heading 1 | `text-3xl font-semibold` | 30px | 600 | Section headings |
| Heading 2 | `text-2xl font-semibold` | 24px | 600 | Sub-section headings |
| Heading 3 | `text-xl font-medium` | 20px | 500 | Card titles |
| Body | `text-base font-normal` | 16px | 400 | Default content |
| Body Small | `text-sm font-normal` | 14px | 400 | Secondary text, table cells |
| Caption | `text-xs font-medium` | 12px | 500 | Labels, badges, metadata |
| Code | `text-sm font-mono` | 14px | 400 | Code snippets, technical values |

### Spacing

Based on 4px base unit (Tailwind default):

| Token | Value | Usage |
|-------|-------|-------|
| `space-0.5` | 2px | Tight icon gaps |
| `space-1` | 4px | Inline element spacing |
| `space-2` | 8px | Compact padding, icon margins |
| `space-3` | 12px | Form field gaps |
| `space-4` | 16px | Standard padding, card content |
| `space-5` | 20px | Section padding (small) |
| `space-6` | 24px | Card padding, list gaps |
| `space-8` | 32px | Section margins |
| `space-10` | 40px | Large section spacing |
| `space-12` | 48px | Page section dividers |
| `space-16` | 64px | Major layout gaps |

### Shadows

```javascript
boxShadow: {
  'sm':   '0 1px 2px 0 rgb(0 0 0 / 0.05)',
  'DEFAULT': '0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1)',
  'md':   '0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1)',
  'lg':   '0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1)',
  'xl':   '0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1)',
  'inner': 'inset 0 2px 4px 0 rgb(0 0 0 / 0.05)',
}
```

| Token | Usage |
|-------|-------|
| `shadow-sm` | Cards at rest, input fields |
| `shadow` | Elevated cards, dropdowns |
| `shadow-md` | Cards on hover, floating toolbars |
| `shadow-lg` | Modals, popovers |
| `shadow-xl` | Toasts, command palette |

### Border Radius

```javascript
borderRadius: {
  'none': '0',
  'sm':   '0.25rem',   // 4px - badges, small elements
  'DEFAULT': '0.375rem', // 6px - buttons, inputs
  'md':   '0.5rem',    // 8px - cards, panels
  'lg':   '0.75rem',   // 12px - modals, large cards
  'xl':   '1rem',      // 16px - feature cards
  '2xl':  '1.5rem',    // 24px - hero sections
  'full': '9999px',    // Pills, avatars
}
```

| Token | Usage |
|-------|-------|
| `rounded-sm` | Badges, tags, small chips |
| `rounded` | Buttons, inputs, form controls |
| `rounded-md` | Cards, panels, dropdowns |
| `rounded-lg` | Modals, dialog boxes |
| `rounded-xl` | Feature cards, hero elements |
| `rounded-full` | Avatars, pill badges, toggles |

---

## Appendix: Design Token CSS Variables (Complete)

```css
:root {
  /* Spacing */
  --space-unit: 4px;
  
  /* Animation */
  --duration-fast: 100ms;
  --duration-normal: 200ms;
  --duration-slow: 300ms;
  --easing-default: cubic-bezier(0.4, 0, 0.2, 1);
  --easing-in: cubic-bezier(0.4, 0, 1, 1);
  --easing-out: cubic-bezier(0, 0, 0.2, 1);
  
  /* Z-Index Scale */
  --z-dropdown: 1000;
  --z-sticky: 1020;
  --z-fixed: 1030;
  --z-modal-backdrop: 1040;
  --z-modal: 1050;
  --z-popover: 1060;
  --z-tooltip: 1070;
  --z-toast: 1080;
  --z-command-palette: 1090;
  
  /* Layout */
  --sidebar-width: 256px;
  --sidebar-collapsed: 64px;
  --topbar-height: 56px;
  --panel-width: 320px;
  --content-max-width: 1280px;
}
```

---

*End of Document*
