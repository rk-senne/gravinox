# Gravinox CMS — Security Policy

**Date:** 22 May 2026 | **Status:** Draft

---

## Threat Model

### Attack Surface

| Surface | Threats | Mitigations |
|---------|---------|-------------|
| Auth endpoints | Brute force, credential stuffing | Rate limiting (10/min), bcrypt, account lockout after 5 failures |
| File upload | Malicious files, path traversal | Type validation, size limits, virus scan, random filenames |
| API inputs | SQL injection, XSS, SSRF | Parameterized queries, Zod validation, URL allowlisting |
| Admin UI | XSS, CSRF, clickjacking | CSP headers, CSRF tokens, X-Frame-Options |
| Content delivery | DDoS, cache poisoning | Cloudflare WAF, cache key normalization |
| Dependencies | Supply chain attacks | Snyk scanning, lockfile pinning, audit in CI |
| Secrets | Exposure in logs/code | Vault/Secrets Manager, env vars only, no secrets in images |

---

## Authentication Flows

### Email/Password
```
Register → bcrypt hash (cost 12) → store → send verification email
Login → verify hash → create session (Redis, 7-day TTL) → set HttpOnly cookie
```

### OAuth2 (Google, GitHub)
```
Redirect → Provider auth → Callback with code → Exchange for token →
Fetch profile → Link/create account → Create session
```

### Session Security
- `HttpOnly`, `Secure`, `SameSite=Lax` cookies
- Session ID: 256-bit random (crypto.randomBytes)
- Sliding expiration: 7 days, refreshed on activity
- Absolute expiration: 30 days max
- Concurrent session limit: 5 per user

### API Keys
- Prefixed: `gx_live_` (production), `gx_test_` (staging)
- Hashed in database (SHA-256), only shown once on creation
- Scoped permissions (read-only, read-write, admin)
- Revocable instantly

---

## Authorization (RBAC)

| Role | Pages | Media | Menu | Settings | Users |
|------|-------|-------|------|----------|-------|
| Viewer | Read | Read | Read | — | — |
| Author | Create/Edit own | Upload | — | — | — |
| Editor | Create/Edit/Publish all | Full | Edit | — | — |
| Admin | Full | Full | Full | Full | Manage |
| Owner | Full | Full | Full | Full | Full + Billing |

---

## Data Protection

### Encryption
- **At rest:** AES-256 (RDS encryption, S3 SSE-S3)
- **In transit:** TLS 1.3 (HSTS, min TLS 1.2)
- **Application-level:** API keys, OAuth tokens encrypted before storage

### Data Classification
| Level | Examples | Handling |
|-------|----------|----------|
| Public | Published pages, media | CDN cached, no auth |
| Internal | Draft content, settings | Auth required, logged access |
| Confidential | User emails, passwords | Encrypted, minimal access |
| Restricted | API keys, OAuth secrets | Vault-stored, never logged |

---

## Security Headers

```
Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; connect-src 'self' https://api.gravinox.dev
Strict-Transport-Security: max-age=31536000; includeSubDomains; preload
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 0
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=()
```

---

## Incident Response Plan

### Severity Levels
| Level | Definition | Response Time | Example |
|-------|-----------|---------------|---------|
| P1 Critical | Data breach, service down | 15 minutes | Database exposed, auth bypass |
| P2 High | Security vulnerability exploitable | 1 hour | XSS in admin, privilege escalation |
| P3 Medium | Vulnerability found, not exploited | 24 hours | Dependency CVE, misconfiguration |
| P4 Low | Hardening opportunity | 1 week | Missing header, verbose error |

### Response Steps
1. **Detect** — Monitoring alert, bug report, or pen test finding
2. **Contain** — Isolate affected system, revoke compromised credentials
3. **Assess** — Determine scope, affected users, data exposure
4. **Remediate** — Deploy fix, patch vulnerability
5. **Notify** — Inform affected users within 72 hours (GDPR requirement)
6. **Review** — Post-mortem, update threat model, improve detection

---

## Compliance

| Standard | Phase | Key Requirements |
|----------|-------|-----------------|
| GDPR | 1 | Consent, data export, right to deletion, DPA |
| POPIA | 1 | SA data protection, processing agreements |
| SOC 2 Type II | 4 | Security controls audited over 6 months |
| PCI DSS | 5 | If handling payments (delegate to Stripe) |

---

## Security Testing Schedule

| Activity | Frequency | Tool/Method |
|----------|-----------|-------------|
| Dependency audit | Every CI run | `npm audit` + Snyk |
| SAST (static analysis) | Every PR | ESLint security rules, Semgrep |
| DAST (dynamic testing) | Weekly | OWASP ZAP automated scan |
| Penetration test | Quarterly | External firm (Phase 3+) |
| Secret scanning | Every commit | GitHub secret scanning + truffleHog |
| Access review | Monthly | Review user roles and API keys |

---

*Security is everyone's responsibility. Report vulnerabilities to security@gravinox.dev.*
