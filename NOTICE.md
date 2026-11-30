# NOTICE

- **ntfy** (https://github.com/binwiederhier/ntfy), dual-licensed Apache-2.0 and GPL-2.0, © Philipp C. Heckel. Used unmodified as the official image `binwiederhier/ntfy:v2.38.3`. Checked against `server/server.yml`, `cmd/serve.go`, `cmd/user.go` and `cmd/webpush.go` at tag v2.38.3 on 2026-11-30.
- **Postgres** service from Railway's `postgres-ssl` template.
- `services/ntfy/*` were written for this template. Marketplace templates were read for comparison only.
- Not affiliated with or endorsed by the ntfy project. The `upstream-base-url` default relays only poll requests (message IDs, no content) through ntfy.sh, as documented upstream.
