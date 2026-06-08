# Gravinox CMS — Decision Log

Record every significant decision as you build. Keep entries short (2-3 sentences + rationale).

---

## Format

```
### YYYY-MM-DD — Decision Title
**Context:** What situation prompted this decision?
**Decision:** What did you choose?
**Rationale:** Why?
```

---

### 2026-05-22 — Use Tailwind CSS 4 over Bootstrap
**Context:** Need a styling system that maps to the Figma Bootstrap 5 kit but gives utility-first flexibility.  
**Decision:** Tailwind CSS 4 with custom design tokens extracted from the Figma kit.  
**Rationale:** Utility-first scales better for component libraries, JIT compilation keeps bundles tiny, and `@theme` directive makes token management clean.

### 2026-05-22 — Static HTML first, framework later
**Context:** Could start with SvelteKit/Next.js immediately but adds complexity before we know what we're building.  
**Decision:** Start with static HTML + Vite + Alpine.js. Migrate to SvelteKit in Phase 2.  
**Rationale:** Faster iteration, no framework lock-in during exploration, easy to extract patterns into framework components later.

### 2026-05-22 — Trunk-based development over GitFlow
**Context:** Need a branching strategy that supports continuous delivery.  
**Decision:** Trunk-based with short-lived feature branches (< 3 days).  
**Rationale:** Simpler, fewer merge conflicts, always-deployable main branch. GitFlow is for packaged software, not SaaS.

---

*Add entries here as you make decisions. Review monthly to see if any need revisiting.*
