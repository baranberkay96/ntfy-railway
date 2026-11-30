# TEMPLATE: ntfy 2.38 Push Notifications (Postgres)

## Services

| Service | Source | Public | Healthcheck | Volume | Restart |
|---|---|---|---|---|---|
| ntfy | repo `baranberkay96/ntfy-railway`, root `/services/ntfy` (`FROM binwiederhier/ntfy:v2.38.3@sha256:874299b2…`, pushed 2026-11-27) | 8080 | `/v1/health`, 600 s | `/var/lib/ntfy` (attachments, Web Push keys) | ALWAYS |
| Postgres | `postgres-ssl:18.6@sha256:4fc833b4…` | no | — | `/var/lib/postgresql/data` | ON_FAILURE |

Generated: `NTFY_ADMIN_PASSWORD` (24), Postgres password. No required inputs.

## Design

- `database-url` (Postgres) replaces the SQLite cache/auth/web-push files (supported since 2.x, enables auth).
- Admin is declarative (`NTFY_AUTH_USERS`, bcrypt hash from `ntfy user hash`), re-applied each start. Password not 12–72 → random hash (locked) + warning, deploy succeeds (8.29/8.40).
- `auth-default-access: deny-all`, `require-login`, sign-up off. Client IP from `X-Real-IP`.
- Web Push keys: `ntfy webpush keys` once, stored 0600 on the volume, exported at start.

## Improvements over market templates

- `5HQY7M` (81 deploys) and the other two: unpinned `binwiederhier/ntfy`, no volume (cache and users lost), **anonymous read-write** (open relay for anyone), no login. This one: pinned, Postgres, private by default with admin, attachments on a volume, Web Push, iOS instant delivery via upstream.

## Resources

| Service | Idle RAM | Typical |
|---|---|---|
| ntfy | ~0.03 GB | 0.05–0.2 GB |
| Postgres | ~0.07 GB | 0.1 GB |

≈ $1–3/month + volumes. Fits Trial/Free.

## Verification checklist

- `/v1/health` → `{"healthy":true}`; anonymous publish → 403; publish with admin basic auth → 200; subscribe (`/alerts/json?poll=1`) with auth returns it; survives redeploy.
- `NTFY_ADMIN_PASSWORD=abc` → SUCCESS, warning, login refused.

## Open questions

- E-mail notifications and SMTP-in need SMTP (Pro). Firebase (Android instant via Google) not configured; the Android app uses its own WebSocket connection to self-hosted servers.
