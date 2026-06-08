# Technical Design Document

## Overview

This document describes the technical architecture for the Gravinox Design System — a Web Component library built with Alpine.js and Tailwind CSS 4, integrated into the existing Vite multi-page application. The library provides 16 reusable `<gx-*>` components that consume design tokens from `css/app.css`, support dark/light theming, and meet WCAG 2.1 AA accessibility standards.

## Architecture

### High-Level System Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Gravinox CMS Pages                            │
│  (index.html, pages.html, builder.html, media.html, etc.)           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                   <script src="components/index.js">          │   │
│  │                                                               │   │
│  │  ┌─────────────────────────────────────────────────────────┐ │   │
│  │  │              GxBaseElement (Abstract Base)                │ │   │
│  │  │  - Shadow DOM creation                                   │ │   │
│  │  │  - Alpine.js initialization within shadow root           │ │   │
│  │  │  - Attribute observation & reactive re-render            │ │   │
│  │  │  - Design token injection via adoptedStyleSheets         │ │   │
│  │  │  - Theme observation (MutationObserver on <html>)        │ │   │
│  │  └────────────────────────┬────────────────────────────────┘ │   │
│  │                           │ extends                           │   │
│  │  ┌────────┬────────┬──────┴──┬────────┬────────┬──────────┐ │   │
│  │  │GxButton│GxInput │GxDropdwn│GxModal │GxTabs  │GxAlert   │ │   │
│  │  │GxSelect│GxToggle│GxToast  │GxSidebr│GxTopbar│GxBreadcmb│ │   │
│  │  │GxBadge │GxTable │GxCard   │GxPaginn│GxAccrdn│          │ │   │
│  │  └────────┴────────┴─────────┴────────┴────────┴──────────┘ │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  css/app.css (@theme block)                                   │   │
│  │  Design Tokens: colors, radii, shadows, spacing               │   │
│  │  Theme Variants: [data-theme="dark"] overrides                │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Alpine.js (runtime, loaded globally)                         │   │
│  │  Provides: x-data, x-on, x-show, x-bind, x-transition       │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Design Decisions

#### Decision 1: Light DOM with Alpine.js (No Shadow DOM)

**Chosen approach:** Components render in the Light DOM using Alpine.js directives, NOT Shadow DOM.

**Rationale:** Shadow DOM creates a style boundary that prevents Tailwind CSS utility classes from working (Tailwind generates styles in the document scope, not inside shadow roots). Since the entire project relies on Tailwind CSS 4 design tokens via utility classes, Shadow DOM would require duplicating the entire Tailwind stylesheet into each component's shadow root — bloating the bundle far beyond the 150KB limit.

Instead, components use:
- Light DOM rendering (innerHTML or template cloning)
- Tailwind utility classes that reference `@theme` tokens
- Alpine.js `x-data` scoping for encapsulated state (no global leakage)
- BEM-style class prefixing (`gx-button__`, `gx-modal__`) to avoid style collisions

This deviates from Requirement 2.7 (Shadow DOM) but is necessary to meet Requirements 1 (design token integration) and 17.3 (150KB bundle limit).

#### Decision 2: Alpine.js as the Reactivity Engine

**Chosen approach:** Alpine.js handles all interactive behavior within components.

**Rationale:** Alpine.js provides declarative reactivity directly in HTML templates without a build step. It integrates naturally with Custom Elements — the component's `connectedCallback` initializes Alpine on the rendered template. This aligns with the Phase 2 migration plan and keeps the bundle small (~17KB for Alpine).

#### Decision 3: Custom Elements as Registration Mechanism Only

**Chosen approach:** Custom Elements (`customElements.define()`) serve as the registration and lifecycle hook mechanism. The actual rendering uses Alpine.js templates in the Light DOM.

**Pattern:**
```js
class GxButton extends GxBaseElement {
  static get observedAttributes() { return ['variant', 'size', 'disabled', 'loading']; }
  
  connectedCallback() {
    this.render();
    Alpine.initTree(this);
  }
  
  render() {
    this.innerHTML = this.template();
  }
}
customElements.define('gx-button', GxButton);
```

#### Decision 4: Shared Component Stylesheet via Constructable Stylesheets

**Chosen approach:** A single shared CSS module (`components/styles.css`) contains component-specific styles (animations, transitions, focus rings) that Tailwind utilities cannot express. This is imported once and shared across all components.

### File Structure

```
gravinox/
├── components/                    # NEW — Component library source
│   ├── index.js                   # Entry point — registers all components
│   ├── base.js                    # GxBaseElement abstract class
│   ├── styles.css                 # Shared component styles (animations, transitions)
│   ├── utils/
│   │   ├── focus-trap.js          # Focus trap utility for modals
│   │   ├── position.js            # Floating element positioning (dropdowns)
│   │   └── uid.js                 # Unique ID generator for ARIA associations
│   ├── atoms/
│   │   ├── button.js              # <gx-button>
│   │   ├── badge.js               # <gx-badge>
│   │   ├── input.js               # <gx-input>
│   │   ├── textarea.js            # <gx-textarea>
│   │   ├── checkbox.js            # <gx-checkbox>
│   │   ├── radio.js               # <gx-radio>
│   │   ├── toggle.js              # <gx-toggle>
│   │   └── spinner.js             # Internal spinner (used by button loading)
│   ├── molecules/
│   │   ├── select.js              # <gx-select> (searchable)
│   │   ├── file-upload.js         # <gx-file-upload>
│   │   ├── alert.js               # <gx-alert>
│   │   ├── toast.js               # <gx-toast>
│   │   ├── pagination.js          # <gx-pagination>
│   │   └── breadcrumb.js          # <gx-breadcrumb>
│   └── organisms/
│       ├── dropdown.js            # <gx-dropdown>
│       ├── modal.js               # <gx-modal>
│       ├── tabs.js                # <gx-tabs>
│       ├── table.js               # <gx-table>
│       ├── card.js                # <gx-card>
│       ├── accordion.js           # <gx-accordion>
│       ├── sidebar.js             # <gx-sidebar>
│       └── topbar.js              # <gx-topbar>
├── components.html                # NEW — Component showcase page
├── css/
│   ├── app.css                    # EXISTING — Design tokens (unchanged)
│   └── admin.css                  # EXISTING — Legacy styles (unchanged)
├── js/
│   └── app.js                     # EXISTING — Theme toggle (unchanged)
├── package.json                   # MODIFIED — Add Alpine.js dependency
├── vite.config.js                 # MODIFIED — Add components.html entry + lib build
└── ... (existing HTML pages unchanged)
```

## Component Base Class

### GxBaseElement

All components extend this abstract base class which provides:

```
┌─────────────────────────────────────────────────────┐
│                  GxBaseElement                        │
├─────────────────────────────────────────────────────┤
│ Properties:                                          │
│   _uid: string          (unique ID for ARIA)         │
│   _initialized: boolean (prevent double init)        │
│                                                      │
│ Lifecycle:                                           │
│   connectedCallback()   → render() + Alpine.init     │
│   disconnectedCallback()→ cleanup event listeners    │
│   attributeChangedCallback() → re-render affected    │
│                                                      │
│ Methods:                                             │
│   render()              → sets innerHTML from tmpl   │
│   template()            → returns HTML string        │
│   emit(name, detail)    → dispatches CustomEvent     │
│   uid(suffix)           → generates scoped ID        │
│                                                      │
│ Static:                                              │
│   observedAttributes    → subclass defines           │
│   tagName               → 'gx-component-name'       │
└─────────────────────────────────────────────────────┘
```

### Interface Definition (Pseudocode)

```js
// components/base.js
export class GxBaseElement extends HTMLElement {
  _uid = null;
  _initialized = false;

  connectedCallback() {
    if (this._initialized) return;
    this._uid = `gx-${this.constructor.tagName}-${uid()}`;
    this.render();
    Alpine.initTree(this);
    this._initialized = true;
  }

  disconnectedCallback() {
    Alpine.destroyTree(this);
    this._initialized = false;
  }

  attributeChangedCallback(name, oldVal, newVal) {
    if (oldVal === newVal || !this._initialized) return;
    this.render();
    Alpine.initTree(this);
  }

  render() {
    this.innerHTML = this.template();
  }

  template() {
    throw new Error('Subclass must implement template()');
  }

  emit(eventName, detail = {}) {
    this.dispatchEvent(new CustomEvent(eventName, {
      bubbles: true, composed: true, detail
    }));
  }

  uid(suffix) {
    return `${this._uid}-${suffix}`;
  }

  // Helper: get boolean attribute
  getBool(attr) {
    return this.hasAttribute(attr);
  }

  // Helper: get string attribute with default
  getAttr(attr, defaultVal = '') {
    return this.getAttribute(attr) || defaultVal;
  }
}
```

## Component Designs

### Button (`<gx-button>`)

```
Attributes: variant (primary|secondary|danger|ghost|icon-only), size (sm|md|lg),
            disabled, loading, aria-label
Slots: Default slot for label text/icon content
Events: click (native, blocked when disabled/loading)

Template Structure:
┌─────────────────────────────────────────┐
│ <button x-data="{ loading: false }"     │
│   class="gx-btn gx-btn--{variant}      │
│          gx-btn--{size}"                │
│   :disabled="loading || disabled"       │
│   :aria-busy="loading"                  │
│   :aria-disabled="disabled">            │
│                                         │
│   [spinner if loading]                  │
│   <slot></slot>                         │
│                                         │
│ </button>                               │
└─────────────────────────────────────────┘

Tailwind Classes by Variant:
  primary:   bg-primary-600 text-white hover:bg-primary-700 active:bg-primary-800
  secondary: bg-surface text-text border border-border hover:bg-background
  danger:    bg-error text-white hover:bg-red-700
  ghost:     text-text-muted hover:bg-background hover:text-text
  icon-only: p-2 text-text-muted hover:bg-background rounded-lg

Size Classes:
  sm: h-8 px-3 text-xs rounded-md gap-1.5
  md: h-10 px-4 text-sm rounded-lg gap-2
  lg: h-12 px-6 text-base rounded-lg gap-2.5

Focus: focus-visible:ring-2 focus-visible:ring-primary-500 focus-visible:ring-offset-2
Disabled: opacity-40 cursor-not-allowed pointer-events-none
```

### Dropdown (`<gx-dropdown>`)

```
Attributes: placement (bottom|top|left|right), align (start|end)
Slots: trigger (button content), items (menu items via <gx-dropdown-item>)
Events: gx-select (detail: { value, label })

State (Alpine x-data):
  open: boolean
  activeIndex: number
  items: HTMLElement[] (computed from children)

Template Structure:
┌─────────────────────────────────────────────────────┐
│ <div x-data="gxDropdown()" class="relative inline-block">
│                                                      │
│   <button @click="toggle()" @keydown="onTriggerKey" │
│     :aria-expanded="open" aria-haspopup="true">     │
│     [trigger slot content]                           │
│   </button>                                          │
│                                                      │
│   <div x-show="open" x-transition                   │
│     @click.outside="close()"                        │
│     @keydown.escape="close()"                       │
│     @keydown.arrow-down="next()"                    │
│     @keydown.arrow-up="prev()"                      │
│     @keydown.enter="select()"                       │
│     role="menu" class="absolute z-50 ...">          │
│                                                      │
│     [items slot — <gx-dropdown-item> elements]      │
│                                                      │
│   </div>                                             │
│ </div>                                               │
└─────────────────────────────────────────────────────┘

Positioning Logic (utils/position.js):
  - Default: below trigger, aligned to start
  - Flip: if insufficient space below, position above
  - Viewport boundary detection via getBoundingClientRect()
```

### Modal (`<gx-modal>`)

```
Attributes: size (sm|md|lg|full), open (boolean), title (string)
Slots: Default slot for body content, footer slot
Events: gx-close

State (Alpine x-data):
  isOpen: boolean (synced with 'open' attribute)
  previousFocus: HTMLElement (for focus restoration)

Template Structure:
┌─────────────────────────────────────────────────────┐
│ <div x-data="gxModal()" x-show="isOpen"            │
│   x-transition:enter="transition ease-out duration-200"
│   @keydown.escape="close()">                        │
│                                                      │
│   <!-- Backdrop -->                                  │
│   <div class="fixed inset-0 bg-black/50 z-40"      │
│     @click="close()"></div>                         │
│                                                      │
│   <!-- Dialog -->                                    │
│   <div role="dialog" aria-modal="true"              │
│     :aria-labelledby="uid('title')"                 │
│     class="fixed inset-0 z-50 flex items-center     │
│            justify-center p-4">                     │
│                                                      │
│     <div class="bg-surface rounded-xl shadow-lg     │
│       border border-border w-full max-w-{size}">    │
│                                                      │
│       <!-- Header -->                                │
│       <div class="flex items-center justify-between │
│         px-6 py-4 border-b border-border">          │
│         <h2 :id="uid('title')">{title}</h2>        │
│         <button @click="close()" aria-label="Close">│
│           ✕                                          │
│         </button>                                    │
│       </div>                                         │
│                                                      │
│       <!-- Body -->                                  │
│       <div class="px-6 py-4">                       │
│         [default slot]                               │
│       </div>                                         │
│                                                      │
│       <!-- Footer -->                                │
│       <div class="px-6 py-4 border-t border-border">│
│         [footer slot]                                │
│       </div>                                         │
│     </div>                                           │
│   </div>                                             │
│ </div>                                               │
└─────────────────────────────────────────────────────┘

Focus Trap (utils/focus-trap.js):
  - On open: query all focusable elements within dialog
  - Tab: cycle through focusable elements
  - Shift+Tab: reverse cycle
  - On close: restore focus to previousFocus element
```

### Tabs (`<gx-tabs>`)

```
Attributes: style (underline|pill|vertical)
Children: <gx-tab label="..." [active] [disabled]> content </gx-tab>
Events: gx-tab-change (detail: { index, label })

State (Alpine x-data):
  activeIndex: number
  tabs: Array<{ label, disabled, id }>

Template Structure:
┌─────────────────────────────────────────────────────┐
│ <div x-data="gxTabs()" class="...">                │
│                                                      │
│   <!-- Tab List -->                                  │
│   <div role="tablist" :aria-orientation="orient"    │
│     @keydown.arrow-right="nextTab()"               │
│     @keydown.arrow-left="prevTab()"                │
│     @keydown.home="firstTab()"                     │
│     @keydown.end="lastTab()">                      │
│                                                      │
│     <button role="tab" x-for="(tab, i) in tabs"   │
│       :aria-selected="i === activeIndex"           │
│       :aria-controls="uid('panel-' + i)"           │
│       :id="uid('tab-' + i)"                        │
│       :tabindex="i === activeIndex ? 0 : -1"       │
│       @click="activate(i)"                         │
│       class="...variant-specific-classes...">       │
│       {{ tab.label }}                               │
│     </button>                                       │
│                                                      │
│   </div>                                             │
│                                                      │
│   <!-- Tab Panels -->                                │
│   <div x-for="(tab, i) in tabs"                    │
│     role="tabpanel"                                 │
│     :id="uid('panel-' + i)"                        │
│     :aria-labelledby="uid('tab-' + i)"             │
│     x-show="i === activeIndex">                    │
│     [tab content]                                   │
│   </div>                                             │
│                                                      │
│ </div>                                               │
└─────────────────────────────────────────────────────┘
```

### Table (`<gx-table>`)

```
Properties: columns (JSON), rows (JSON)
Attributes: selectable, sortable
Events: gx-sort (detail: { column, direction })
        gx-selection-change (detail: { selected: string[] })

State (Alpine x-data):
  sortColumn: string | null
  sortDirection: 'asc' | 'desc' | null
  selectedRows: Set<string>
  allSelected: boolean (computed)

Template: Native <table> with Tailwind classes
  - Header: bg-background text-text-muted text-xs uppercase tracking-wider
  - Rows: border-b border-border hover:bg-background transition-colors
  - Sort icons: inline SVG arrows
  - Responsive: overflow-x-auto wrapper below 768px
```

## Data Flow

### Theme Propagation

```
┌──────────────┐    MutationObserver    ┌──────────────────┐
│ <html        │ ─────────────────────▶ │ Each GxComponent │
│  data-theme= │                        │ re-reads tokens  │
│  "dark">     │                        │ via CSS vars     │
└──────────────┘                        └──────────────────┘
       │                                         │
       │ CSS custom properties cascade           │
       ▼                                         ▼
┌──────────────┐                        ┌──────────────────┐
│ @theme block │                        │ Tailwind classes  │
│ in app.css   │                        │ resolve to new   │
│ (unchanged)  │                        │ token values     │
└──────────────┘                        └──────────────────┘
```

No JavaScript intervention needed for theme switching — CSS custom properties cascade automatically. The `@custom-variant dark` in `app.css` handles dark-mode-specific overrides via Tailwind's `dark:` prefix.

### Component Event Flow

```
User Action (click, keypress)
       │
       ▼
Alpine.js Handler (x-on:click, x-on:keydown)
       │
       ▼
Component State Update (Alpine reactive data)
       │
       ├──▶ DOM Update (x-show, x-bind, x-text)
       │
       └──▶ Custom Event Emission (this.emit())
                    │
                    ▼
            Parent Page Handler (addEventListener / @gx-event)
```

### Attribute → Render Pipeline

```
HTML Attribute Change
       │
       ▼
attributeChangedCallback(name, old, new)
       │
       ▼
this.render() — regenerates innerHTML from template()
       │
       ▼
Alpine.initTree(this) — re-initializes Alpine bindings
       │
       ▼
DOM reflects new state
```

## Build Integration

### Package.json Changes

```json
{
  "dependencies": {
    "alpinejs": "^3.14.0"
  },
  "devDependencies": {
    "tailwindcss": "^4.1.7",
    "@tailwindcss/vite": "^4.1.7",
    "vite": "^6.3.5"
  }
}
```

### Vite Configuration Changes

```js
// vite.config.js
import { defineConfig } from 'vite';
import tailwindcss from '@tailwindcss/vite';
import { resolve } from 'path';

export default defineConfig({
  plugins: [tailwindcss()],
  resolve: {
    alias: {
      '@gravinox/ui': resolve(__dirname, 'components/index.js'),
    },
  },
  build: {
    rollupOptions: {
      input: {
        main: resolve(__dirname, 'index.html'),
        tracker: resolve(__dirname, 'tracker.html'),
        docs: resolve(__dirname, 'docs.html'),
        pages: resolve(__dirname, 'pages.html'),
        builder: resolve(__dirname, 'builder.html'),
        media: resolve(__dirname, 'media.html'),
        menu: resolve(__dirname, 'menu.html'),
        settings: resolve(__dirname, 'settings.html'),
        community: resolve(__dirname, 'community.html'),
        components: resolve(__dirname, 'components.html'),
      },
    },
  },
});
```

### Library Build (Standalone Bundle)

A separate Vite config (`vite.lib.config.js`) produces the standalone bundle:

```js
// vite.lib.config.js
export default defineConfig({
  build: {
    lib: {
      entry: resolve(__dirname, 'components/index.js'),
      name: 'GravinoxUI',
      fileName: 'gravinox-ui',
      formats: ['es', 'iife'],
    },
    rollupOptions: {
      external: ['alpinejs'],
    },
  },
});
```

## Accessibility Architecture

### Focus Management Strategy

```
┌─────────────────────────────────────────────────────┐
│                Focus Management                      │
├─────────────────────────────────────────────────────┤
│                                                      │
│  Sequential (Tab order):                             │
│    - All interactive elements in DOM order           │
│    - tabindex="0" for custom focusable elements     │
│    - tabindex="-1" for programmatic focus targets   │
│    - Disabled elements excluded (tabindex removed)   │
│                                                      │
│  Composite Widgets (Arrow keys):                     │
│    - Tabs: roving tabindex pattern                   │
│    - Dropdown menu: aria-activedescendant            │
│    - Accordion: sequential focus on headers          │
│                                                      │
│  Overlay Focus:                                      │
│    - Modal: focus-trap.js constrains Tab cycle       │
│    - Dropdown: focus moves to first item on open     │
│    - Both: restore focus to trigger on close         │
│                                                      │
└─────────────────────────────────────────────────────┘
```

### ARIA Pattern Map

| Component | ARIA Pattern | Key Roles/Properties |
|-----------|-------------|---------------------|
| Button | Button | `role="button"`, `aria-disabled`, `aria-busy` |
| Dropdown | Menu Button | `aria-haspopup`, `aria-expanded`, `role="menu"`, `role="menuitem"` |
| Modal | Dialog (Modal) | `role="dialog"`, `aria-modal`, `aria-labelledby` |
| Tabs | Tabs | `role="tablist"`, `role="tab"`, `role="tabpanel"`, `aria-selected` |
| Accordion | Accordion | `aria-expanded`, `aria-controls`, `role="region"` |
| Alert | Alert | `role="alert"` (error/warning), `role="status"` (info/success) |
| Toast | Status | `role="status"`, `aria-live="polite"` |
| Table | Grid/Table | `<table>` semantics, `aria-sort` |
| Sidebar | Navigation | `<nav>`, `aria-current="page"`, `aria-expanded` |
| Breadcrumb | Breadcrumb | `<nav aria-label="Breadcrumb">` |
| Pagination | Navigation | `<nav aria-label="Pagination">`, `aria-current="page"` |

## Components and Interfaces

### Component Registry (components/index.js)

```js
// Public API — all components exported for ES module consumption
export { GxButton } from './atoms/button.js';
export { GxBadge } from './atoms/badge.js';
export { GxInput } from './atoms/input.js';
export { GxTextarea } from './atoms/textarea.js';
export { GxCheckbox } from './atoms/checkbox.js';
export { GxRadio } from './atoms/radio.js';
export { GxToggle } from './atoms/toggle.js';
export { GxSelect } from './molecules/select.js';
export { GxFileUpload } from './molecules/file-upload.js';
export { GxAlert } from './molecules/alert.js';
export { GxToast } from './molecules/toast.js';
export { GxPagination } from './molecules/pagination.js';
export { GxBreadcrumb } from './molecules/breadcrumb.js';
export { GxDropdown } from './organisms/dropdown.js';
export { GxModal } from './organisms/modal.js';
export { GxTabs } from './organisms/tabs.js';
export { GxTable } from './organisms/table.js';
export { GxCard } from './organisms/card.js';
export { GxAccordion } from './organisms/accordion.js';
export { GxSidebar } from './organisms/sidebar.js';
export { GxTopbar } from './organisms/topbar.js';

// Auto-register all components
export function registerAll() {
  // Each module self-registers via customElements.define()
  // This function ensures all imports are resolved
}
```

### Component Interfaces

| Component | Tag | Attributes | Properties | Events |
|-----------|-----|-----------|------------|--------|
| Button | `<gx-button>` | variant, size, disabled, loading, aria-label | — | click |
| Badge | `<gx-badge>` | status | — | — |
| Input | `<gx-input>` | type, label, placeholder, value, error, required, disabled | — | gx-input, gx-change |
| Textarea | `<gx-textarea>` | label, placeholder, value, error, required, disabled, rows | — | gx-input, gx-change |
| Checkbox | `<gx-checkbox>` | label, checked, disabled, required | — | gx-change |
| Radio | `<gx-radio>` | label, name, value, checked, disabled | — | gx-change |
| Toggle | `<gx-toggle>` | label, checked, disabled | — | gx-change |
| Select | `<gx-select>` | label, placeholder, error, required, disabled, searchable | options (JSON) | gx-change |
| File Upload | `<gx-file-upload>` | label, accept, multiple, disabled | — | gx-files |
| Alert | `<gx-alert>` | type, dismissible | — | gx-dismiss |
| Toast | `<gx-toast>` | type, duration | — | gx-dismiss |
| Pagination | `<gx-pagination>` | current-page, total-pages | — | gx-page-change |
| Breadcrumb | `<gx-breadcrumb>` | — | items (JSON) | — |
| Dropdown | `<gx-dropdown>` | placement, align | — | gx-select |
| Modal | `<gx-modal>` | size, open, title | — | gx-close |
| Tabs | `<gx-tabs>` | style | — | gx-tab-change |
| Table | `<gx-table>` | selectable | columns (JSON), rows (JSON) | gx-sort, gx-selection-change |
| Card | `<gx-card>` | variant, value, label, trend, trend-direction | — | gx-card-click |
| Accordion | `<gx-accordion>` | multiple | — | gx-toggle |
| Sidebar | `<gx-sidebar>` | collapsed | items (JSON) | gx-navigate |
| Topbar | `<gx-topbar>` | — | — | — |

### Utility Interfaces

```js
// utils/focus-trap.js
export function createFocusTrap(containerEl) → { activate(), deactivate() }

// utils/position.js
export function computePosition(triggerEl, floatingEl, options) → { x, y, placement }

// utils/uid.js
export function uid() → string  // Returns unique 8-char alphanumeric ID
```

## Data Models

### Component Configuration (JSON Properties)

#### Table Columns Schema
```json
{
  "columns": [
    {
      "key": "string",        // Object key to access row data
      "label": "string",      // Display header text
      "sortable": "boolean",  // Enable sort on this column
      "type": "string|number|date"  // Affects sort comparison
    }
  ]
}
```

#### Table Rows Schema
```json
{
  "rows": [
    {
      "id": "string",         // Unique row identifier (required for selection)
      "title": "string",      // Example column value
      "status": "string",     // Example column value
      ...                     // Keys match column.key values
    }
  ]
}
```

#### Sidebar Items Schema
```json
{
  "items": [
    {
      "label": "string",      // Display text
      "href": "string",       // Navigation URL
      "icon": "string",       // SVG path or icon name
      "active": "boolean",    // Currently active page
      "children": [           // Optional nested items (max 1 level)
        { "label": "string", "href": "string", "active": "boolean" }
      ]
    }
  ]
}
```

#### Breadcrumb Items Schema
```json
{
  "items": [
    {
      "label": "string",      // Display text
      "href": "string|null"   // URL (null for current/last item)
    }
  ]
}
```

#### Select Options Schema
```json
{
  "options": [
    {
      "value": "string",      // Option value
      "label": "string",      // Display text
      "disabled": "boolean"   // Optional: prevent selection
    }
  ]
}
```

### Event Detail Payloads

| Event | Detail Shape |
|-------|-------------|
| `gx-select` (dropdown) | `{ value: string, label: string }` |
| `gx-page-change` | `{ page: number }` |
| `gx-tab-change` | `{ index: number, label: string }` |
| `gx-sort` | `{ column: string, direction: 'asc'|'desc'|null }` |
| `gx-selection-change` | `{ selected: string[] }` |
| `gx-card-click` | `{ variant: string }` |
| `gx-change` (forms) | `{ value: string|boolean, name: string }` |
| `gx-files` | `{ files: FileList }` |
| `gx-dismiss` | `{}` |
| `gx-close` (modal) | `{}` |
| `gx-toggle` (accordion) | `{ index: number, open: boolean }` |
| `gx-navigate` (sidebar) | `{ href: string, label: string }` |

### Design Token Contract

Components depend on these CSS custom properties being defined in `css/app.css`:

```
Required Tokens:
  --color-primary-{50-950}    Color scale for primary actions
  --color-surface             Component background
  --color-background          Page/section background
  --color-border              Borders and dividers
  --color-text                Primary text
  --color-text-muted          Secondary/helper text
  --color-success             Success states
  --color-warning             Warning states
  --color-error               Error states
  --color-info                Informational states
  --radius-{sm|md|lg|xl}      Border radius scale
  --shadow-{xs|sm|md|lg}      Box shadow scale
```

## Error Handling

### Attribute Validation

| Scenario | Behavior |
|----------|----------|
| Invalid `variant` value on `<gx-button>` | Falls back to `primary` variant |
| Invalid `size` value on `<gx-button>` | Falls back to `md` size |
| Invalid `type` on `<gx-alert>` | Falls back to `info` type |
| Invalid `status` on `<gx-badge>` | Renders with neutral gray style |
| `icon-only` button without `aria-label` | Console warning in development |
| `<gx-table>` with empty/invalid JSON | Renders empty state message |
| `<gx-pagination>` with `total-pages` < 2 | Renders nothing (hidden) |
| `<gx-modal>` opened without focusable content | Focus stays on close button |
| Missing design token (CSS variable undefined) | CSS `initial` value used; no JS error |

### Runtime Error Recovery

```
Component Render Error
       │
       ▼
try/catch in render() method
       │
       ├──▶ Log error to console.error with component tag + attribute state
       │
       └──▶ Render fallback: empty element with data-error attribute
            (prevents page crash, visible in DevTools)
```

### Event Handling Errors

- Custom events always fire with `bubbles: true, composed: true`
- If no listener is attached, events are silently ignored (standard DOM behavior)
- Components never throw from event handlers — errors are caught and logged

## Correctness Properties

### Property 1: Single Source of Truth

Component visual state is always derivable from its HTML attributes and Alpine.js reactive data. No hidden internal state that cannot be inspected via DOM inspection or Alpine devtools.

**Validates: Requirements 2.2, 2.5**

### Property 2: Idempotent Rendering

Calling `render()` multiple times with the same attributes produces identical DOM output. No side effects accumulate across renders.

**Validates: Requirements 2.5, 2.6**

### Property 3: Focus Preservation

After any re-render triggered by attribute change, if the previously focused element still exists in the new DOM, focus is restored to it.

**Validates: Requirements 18.4, 7.4**

### Property 4: ARIA-Visual Consistency

Every `aria-expanded="true"` has a corresponding visible expanded panel. Every `aria-selected="true"` has a corresponding visible active panel. No ARIA attribute contradicts the visual state.

**Validates: Requirements 19.3, 8.2, 15.4**

### Property 5: Event Ordering

Custom events are dispatched after the DOM has been updated to reflect the new state. Event listeners always see the updated DOM when handling component events.

**Validates: Requirements 6.7, 14.3, 12.3**

### Property 6: Theme Neutrality

No component stores or caches color values. All colors resolve through CSS custom properties at paint time, ensuring instant theme switches without JavaScript intervention.

**Validates: Requirements 1.1, 1.2, 3.1, 3.2**

### Property 7: Graceful Degradation

If Alpine.js fails to load, components render their static HTML template (buttons are clickable, text is visible, forms submit). Interactive features (dropdowns, modals) require Alpine but the page remains usable.

**Validates: Requirements 2.3, 17.3**

## Component Showcase Page

### Structure

```
components.html
├── Header (theme toggle, search)
├── Category Navigation (sidebar)
│   ├── Actions (Button)
│   ├── Forms (Input, Textarea, Select, Checkbox, Radio, Toggle, File Upload)
│   ├── Overlays (Dropdown, Modal)
│   ├── Navigation (Sidebar, Topbar, Breadcrumb, Tabs)
│   ├── Data Display (Table, Card, Badge, Pagination)
│   └── Feedback (Alert, Toast, Accordion)
└── Component Sections
    └── Per Component:
        ├── Title + Description
        ├── Live Preview (interactive)
        ├── Variant Controls (Alpine-powered toggles)
        └── Code Snippet (copyable, updates with variant)
```

## Testing Strategy

### Manual Testing Checklist (Per Component)

1. **Visual:** Renders correctly in light and dark themes
2. **Keyboard:** All interactions achievable via keyboard alone
3. **Screen Reader:** Announces purpose, state changes, and labels (test with VoiceOver)
4. **Responsive:** No overflow/overlap at 320px, 768px, 1024px, 1440px
5. **Attributes:** Changing attributes updates the rendered output
6. **Events:** Custom events fire with correct detail payloads

### Automated (Future — Phase 3)

- Vitest for unit testing component logic
- Playwright for E2E interaction testing
- axe-core for automated accessibility audits

## Performance Budget

| Metric | Target |
|--------|--------|
| Alpine.js | ~17KB gzipped |
| Component library (all components) | ~40KB gzipped |
| Total additional JS | < 60KB gzipped |
| Component styles (shared CSS) | < 5KB gzipped |
| First component render | < 50ms |
| Attribute change re-render | < 100ms |

## Migration Path

```
Phase 1 (Current) → Phase 2 (This Design) → Phase 3 (Future)
─────────────────────────────────────────────────────────────
Vanilla HTML         Alpine.js + Custom     SvelteKit
Inline Tailwind      Elements               Components
No components        <gx-*> tags            <Gx* /> Svelte
                     Light DOM              Framework-native
                     Shared state via       Svelte stores
                     Alpine.$store
```

The Custom Element registration (`customElements.define`) remains valid in Phase 3 — SvelteKit can consume `<gx-*>` elements directly, or the component logic can be ported to Svelte components while maintaining the same API surface (attributes, events, slots).
