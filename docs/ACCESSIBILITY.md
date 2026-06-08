# Gravinox CMS — Accessibility Plan

**Date:** 22 May 2026 | **Status:** Draft | **Standard:** WCAG 2.1 AA

---

## Commitment

Gravinox is accessible by default. Both the admin CMS and all published sites must meet WCAG 2.1 Level AA. This is non-negotiable — it's a legal requirement in many jurisdictions and the right thing to do.

---

## Scope

| Surface | Standard | Responsibility |
|---------|----------|---------------|
| Admin CMS (all pages) | WCAG 2.1 AA | Gravinox team |
| Page builder interactions | WCAG 2.1 AA | Gravinox team |
| Published site output | WCAG 2.1 AA | Components enforce it |
| Third-party plugins | WCAG 2.1 AA | Plugin review process |

---

## Key Requirements

### Perceivable
| Requirement | Implementation |
|-------------|---------------|
| Text alternatives | All `<img>` require `alt` (enforced in media library) |
| Captions | Video components include caption upload |
| Color contrast | 4.5:1 minimum (enforced in theme system) |
| Resize to 200% | All layouts use relative units, no overflow |
| No color-only meaning | Icons + text labels, patterns + colors |

### Operable
| Requirement | Implementation |
|-------------|---------------|
| Keyboard accessible | All interactions work without mouse |
| No keyboard traps | Escape closes modals/drawers, focus returns |
| Skip navigation | Skip-to-content link on every page |
| Focus visible | Custom focus ring (2px solid, offset) |
| Timing | No time limits, auto-save prevents data loss |
| Motion | `prefers-reduced-motion` disables animations |

### Understandable
| Requirement | Implementation |
|-------------|---------------|
| Language declared | `<html lang="en">` (dynamic per locale) |
| Consistent navigation | Same sidebar/topbar on all pages |
| Error identification | Inline errors with `aria-describedby` |
| Labels | All form fields have visible `<label>` |
| Predictable | No unexpected context changes |

### Robust
| Requirement | Implementation |
|-------------|---------------|
| Valid HTML | Semantic elements, no div soup |
| ARIA where needed | Roles, states, properties for custom widgets |
| Name, Role, Value | All interactive elements properly announced |

---

## Component Accessibility Checklist

Every component must pass:

- [ ] Keyboard operable (Tab, Enter, Space, Escape, Arrows)
- [ ] Focus indicator visible (light and dark mode)
- [ ] Screen reader announces purpose and state
- [ ] Color contrast meets 4.5:1 (text) / 3:1 (UI elements)
- [ ] Works at 200% zoom without horizontal scroll
- [ ] Respects `prefers-reduced-motion`
- [ ] No ARIA misuse (prefer semantic HTML)
- [ ] Tested with VoiceOver (macOS) and NVDA (Windows)

---

## Tooling

| Tool | Purpose | When |
|------|---------|------|
| axe-core | Automated a11y testing | Every component test |
| Playwright + axe | Page-level a11y scan | E2E tests |
| Lighthouse | Accessibility score | CI gate (score > 95) |
| VoiceOver | Manual screen reader testing | Per sprint |
| WAVE | Browser extension for visual check | Development |
| Colour Contrast Analyser | Manual contrast verification | Design review |
| eslint-plugin-jsx-a11y | Lint-time a11y checks | Every save |

---

## Audit Schedule

| Activity | Frequency | Scope |
|----------|-----------|-------|
| Automated scan (axe) | Every PR | Changed components |
| Lighthouse a11y score | Every PR | Full page |
| Manual keyboard test | Per sprint | New features |
| Screen reader test | Per sprint | New interactions |
| Full WCAG audit | Quarterly | Entire admin + published output |
| External audit | Annually | Third-party firm (Phase 3+) |

---

## Page Builder Accessibility

The drag-and-drop builder must be fully keyboard accessible:

| Action | Mouse | Keyboard |
|--------|-------|----------|
| Select component | Click | Tab + Enter |
| Move component | Drag | Ctrl+Arrow keys |
| Open properties | Double-click | Enter on selected |
| Delete component | Drag to trash | Delete key |
| Reorder sections | Drag handle | Ctrl+Shift+Arrow |
| Add component | Drag from panel | Enter on panel item |

Live region announces: "Section moved to position 3 of 5"

---

*Accessibility is tested, not assumed. If it can't be used with a keyboard, it's a bug.*
