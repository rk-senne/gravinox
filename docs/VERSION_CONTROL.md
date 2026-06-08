# Gravinox CMS — Version Control & Git Workflow

**Document Version:** 1.0  
**Date:** 22 May 2026  
**Status:** Approved

---

## Branching Strategy: Trunk-Based Development

We use **trunk-based development** with short-lived feature branches. This keeps `main` always deployable and reduces merge hell.

```
main (always deployable → staging auto-deploy)
 │
 ├── feature/GX-42-page-builder-dnd     (1-3 days max)
 ├── feature/GX-55-media-upload          (1-3 days max)
 ├── fix/GX-60-dashboard-crash           (hours)
 ├── chore/GX-61-update-deps             (hours)
 │
 └── release/1.2.0                       (cut from main for production)
```

### Why Not GitFlow?

| GitFlow | Trunk-Based (our choice) |
|---------|--------------------------|
| Long-lived develop + feature branches | Short-lived branches (< 3 days) |
| Complex merge conflicts | Small, frequent merges |
| Slow release cadence | Deploy multiple times per day |
| Works for packaged software | Works for SaaS (continuous delivery) |

---

## Branch Naming Convention

```
<type>/<ticket>-<short-description>

Examples:
  feature/GX-42-page-builder-dnd
  fix/GX-60-dashboard-null-check
  chore/GX-61-upgrade-tailwind
  docs/GX-70-api-reference
  refactor/GX-80-extract-auth-module
```

| Prefix | Use |
|--------|-----|
| `feature/` | New functionality |
| `fix/` | Bug fixes |
| `chore/` | Maintenance, deps, config |
| `docs/` | Documentation only |
| `refactor/` | Code restructuring (no behavior change) |
| `release/` | Production release branch |
| `hotfix/` | Emergency production fix |

---

## Commit Convention: Conventional Commits

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Examples

```
feat(builder): add drag-and-drop section reordering
fix(media): prevent upload crash on large files
chore(deps): upgrade tailwind to 4.1.8
docs(api): add pagination examples
refactor(auth): extract session logic to module
perf(renderer): cache compiled templates
test(pages): add integration tests for publish flow
```

### Types

| Type | Triggers |
|------|----------|
| `feat` | Minor version bump, appears in changelog |
| `fix` | Patch version bump, appears in changelog |
| `chore` | No version bump |
| `docs` | No version bump |
| `refactor` | No version bump |
| `perf` | Patch version bump |
| `test` | No version bump |
| `ci` | No version bump |

### Breaking Changes

```
feat(api)!: change page response format

BREAKING CHANGE: `page.content` is now `page.sections` array.
Migration: rename field in all API consumers.
```

The `!` or `BREAKING CHANGE` footer triggers a **major** version bump.

---

## Pull Request Workflow

### PR Lifecycle

```
1. Create branch from main
2. Make changes (small, focused)
3. Push + open PR
4. CI runs (lint, test, build, preview deploy)
5. Code review (1 approval minimum)
6. Squash merge to main
7. Branch auto-deleted
8. Staging auto-deploys
```

### PR Template

```markdown
## What
Brief description of the change.

## Why
Link to ticket: GX-42

## How
Technical approach taken.

## Testing
- [ ] Unit tests added/updated
- [ ] Manually tested locally
- [ ] Preview deployment verified

## Screenshots
(if UI change)
```

### PR Rules

| Rule | Enforcement |
|------|-------------|
| At least 1 approval | GitHub branch protection |
| CI must pass (lint + test + build) | Required status checks |
| No direct push to `main` | Branch protection |
| Squash merge only | Merge strategy setting |
| Branch must be up-to-date with main | Require up-to-date |
| PR title follows conventional commits | CI check (commitlint) |

---

## Release Process

### Versioning: Semantic Versioning (SemVer)

```
MAJOR.MINOR.PATCH
  │      │     └── Bug fixes, patches
  │      └──────── New features (backward compatible)
  └─────────────── Breaking changes
```

### Automated with Changesets

```bash
# Developer adds a changeset when making a change
npx changeset
# → Prompts: which packages? major/minor/patch? description?
# → Creates .changeset/fuzzy-dogs-dance.md

# On merge to main, CI opens a "Version Packages" PR
# When that PR is merged:
#   → Versions bumped in package.json
#   → CHANGELOG.md updated
#   → Git tag created (v1.2.0)
#   → Release published
```

### Release Flow

```
main (continuous) ──────────────────────────────────────►
  │                                          │
  └── release/1.2.0 (cut when ready) ──────►│──► production
                                             │
                        hotfix/1.2.1 ────────┘──► production
```

**Regular release:**
1. Changesets PR merged → version bumped → tag created
2. CI builds production Docker image tagged `v1.2.0`
3. Manual approval → deploy to production (blue-green)

**Hotfix:**
1. Branch from latest release tag
2. Fix + test
3. Merge to `main` AND deploy directly to production
4. Patch version bump (v1.2.1)

---

## Monorepo Versioning

Since Gravinox will become a monorepo (Turborepo), packages are versioned independently:

```
packages/
├── @gravinox/ui          v1.3.0   (component library)
├── @gravinox/sdk         v2.1.0   (client SDK)
├── @gravinox/types       v1.0.5   (shared types)
└── @gravinox/config      v1.0.2   (shared config)

apps/
├── web                   v1.8.0   (admin app)
├── api                   v1.6.0   (backend)
└── renderer              v1.2.0   (site renderer)
```

Changesets handles cross-package dependency bumps automatically.

---

## Git Hooks (Husky + lint-staged)

```json
// package.json
{
  "lint-staged": {
    "*.{js,ts,svelte}": ["eslint --fix", "prettier --write"],
    "*.css": ["prettier --write"],
    "*.md": ["prettier --write"]
  }
}
```

### Hooks

| Hook | Action |
|------|--------|
| `pre-commit` | lint-staged (format + lint changed files) |
| `commit-msg` | commitlint (enforce conventional commits) |
| `pre-push` | Run unit tests for changed packages |

---

## Code Review Guidelines

### Reviewer Checklist

- [ ] Does it solve the stated problem?
- [ ] Are there tests for new behavior?
- [ ] Is the code readable without excessive comments?
- [ ] Are there any security concerns?
- [ ] Does it follow existing patterns in the codebase?
- [ ] Is the PR small enough to review effectively (< 400 lines)?

### Response Time SLA

| PR Size | Expected Review Time |
|---------|---------------------|
| Small (< 100 lines) | Same day |
| Medium (100-400 lines) | Within 24 hours |
| Large (400+ lines) | Should be split; review within 48 hours |

### Review Labels

| Label | Meaning |
|-------|---------|
| `needs-review` | Ready for review |
| `changes-requested` | Reviewer wants changes |
| `approved` | Ready to merge |
| `blocked` | Waiting on external dependency |
| `wip` | Work in progress, don't review yet |

---

## Protected Branches

| Branch | Rules |
|--------|-------|
| `main` | No direct push, 1 approval, CI pass, squash merge only |
| `release/*` | No direct push, 2 approvals, CI pass, merge commit allowed |

---

## Git Configuration

```bash
# Recommended global config for team
git config --global pull.rebase true          # Rebase on pull (clean history)
git config --global fetch.prune true          # Auto-prune deleted remote branches
git config --global init.defaultBranch main   # Default branch name
git config --global rerere.enabled true       # Remember conflict resolutions
```

### .gitignore (project)

```
node_modules/
dist/
.env
.env.local
.env.*.local
.DS_Store
*.log
.turbo/
coverage/
.svelte-kit/
```

---

## Disaster Recovery

### Accidental Force Push
- Branch protection prevents force push to `main` and `release/*`
- All other branches: `git reflog` to recover

### Accidental Merge of Bad Code
- Revert commit on `main` (never reset/force-push)
- `git revert <merge-commit> -m 1`
- Deploy revert immediately

### Lost Work
- All branches pushed to remote daily (even WIP)
- Stash is local-only — prefer commits on feature branch

---

*This workflow scales from solo developer to 50+ person team without changing the fundamentals.*
