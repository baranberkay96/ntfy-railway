# Deploy and Host ntfy with Railway

ntfy is an open-source publish/subscribe notification service: send a message with a simple HTTP `PUT`/`POST` (curl, scripts, cron jobs, CI, home automation) and receive it instantly on your phone (Android, iOS) or desktop browser. This community template runs ntfy 2.38 with Postgres, private by default.

## About Hosting ntfy

ntfy is a single Go server. Clients subscribe to topics and publishers post to `https://{your-domain}/{topic}`. Running your own server keeps topic names and message content private and lets you lock topics behind users and access tokens. This template stores messages, users, tokens and Web Push subscriptions in Postgres, keeps attachments on a volume, creates an admin user from generated variables, denies anonymous access by default and creates Web Push keys on the first start so the web app can show browser notifications. Through `upstream-base-url` it relays poll requests via ntfy.sh, so the official iOS app gets instant pushes from your server.

## Common Use Cases

- Alerts from scripts, cron jobs, backups and CI pipelines (`curl -d "Backup done" ...`)
- Notifications from monitoring tools (Uptime Kuma, Gatus, Grafana, Home Assistant, Healthchecks)
- Private phone notifications without a third-party service seeing the content
- Lightweight pub/sub between your own services over HTTP or WebSockets

## Dependencies for ntfy Hosting

- Postgres 18 (Railway's `postgres-ssl` image)
- A Railway volume for attachments

### Deployment Dependencies

- ntfy: https://ntfy.sh
- Documentation: https://docs.ntfy.sh
- Server configuration: https://docs.ntfy.sh/config/
- Source code: https://github.com/binwiederhier/ntfy

### Implementation Details

| Service | What it does |
|---|---|
| ntfy | HTTP/WebSocket server and web app on port 8080, health `/v1/health`, volume `/var/lib/ntfy` |
| Postgres | Messages, users, access tokens, Web Push subscriptions |

**First login:** open the public URL and sign in as `admin` with the password in `NTFY_ADMIN_PASSWORD`. In the phone app, add your server URL and the same login (Settings > Manage users).

**Publishing:** `curl -u admin:{password} -d "Hello" https://{your-domain}/alerts`. Better: create an access token in the web app (Account > Access tokens) and use `-H "Authorization: Bearer {token}"`.

**Access control:** `NTFY_AUTH_DEFAULT_ACCESS=deny-all` keeps every topic private. Use `read-write` for a public server, or grant single topics with `ntfy access` / `NTFY_AUTH_ACCESS`. Extra users can be listed in `NTFY_EXTRA_AUTH_USERS`. The admin password is re-applied on every start; an invalid one never fails the deploy but locks the admin login with a warning in the logs.

**Custom domain:** change `NTFY_BASE_URL` to `https://{your-domain}`.

**Upgrades:** the version is pinned in `services/ntfy/Dockerfile` (tag and digest). Change both and redeploy.

**E-mail notifications** need SMTP (`NTFY_SMTP_SENDER_*`), which on Railway requires the Pro plan.

### Why Deploy ntfy on Railway?

Railway gives ntfy a public HTTPS endpoint, a managed Postgres and a volume in one project, with generated credentials and no servers to maintain. It idles at well under 0.2 GB RAM, so a private push server costs very little.
