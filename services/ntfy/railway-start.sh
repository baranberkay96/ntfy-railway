#!/bin/sh
# Railway start script for ntfy.
set -u
log() { echo "railway-start: $*"; }
DATA=/var/lib/ntfy
STATE=$DATA/.railway
mkdir -p "$DATA/attachments" "$STATE"
rm -rf "$DATA/lost+found"
chmod 0700 "$STATE"

export NTFY_LISTEN_HTTP=":${PORT:-8080}"
export NTFY_ATTACHMENT_CACHE_DIR="${NTFY_ATTACHMENT_CACHE_DIR:-$DATA/attachments}"

# Admin user (declarative: ntfy re-applies it on every start).
user="${NTFY_ADMIN_USER:-admin}"
case "$user" in ''|*[!A-Za-z0-9_.-]*) log "NTFY_ADMIN_USER is invalid, using 'admin'"; user=admin;; esac
pw="${NTFY_ADMIN_PASSWORD:-}"
len=$(printf '%s' "$pw" | wc -c)
if [ "$len" -lt 12 ] || [ "$len" -gt 72 ]; then
  log "WARNING: NTFY_ADMIN_PASSWORD must be 12-72 characters; the admin login is locked with a random password."
  log "Set a valid NTFY_ADMIN_PASSWORD and redeploy."
  pw=$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32)
fi
hash=$(printf '%s\n%s\n' "$pw" "$pw" | ntfy user hash 2>/dev/null | grep '^\$2' | tail -1)
unset pw NTFY_ADMIN_PASSWORD
if [ -z "$hash" ]; then
  log "could not hash the admin password; the admin user is not provisioned"
else
  extra="${NTFY_EXTRA_AUTH_USERS:-}"
  export NTFY_AUTH_USERS="$user:$hash:admin${extra:+,$extra}"
fi

# Web Push keys (browser notifications from the web app): created once, kept on the volume.
if [ -z "${NTFY_WEB_PUSH_PUBLIC_KEY:-}" ]; then
  if [ ! -s "$STATE/webpush.env" ]; then
    out=$(ntfy webpush keys 2>&1)
    pub=$(printf '%s\n' "$out" | sed -n 's/.*web-push-public-key: *//p' | head -1)
    priv=$(printf '%s\n' "$out" | sed -n 's/.*web-push-private-key: *//p' | head -1)
    if [ -n "$pub" ] && [ -n "$priv" ]; then
      ( umask 077; printf 'NTFY_WEB_PUSH_PUBLIC_KEY=%s\nNTFY_WEB_PUSH_PRIVATE_KEY=%s\n' "$pub" "$priv" > "$STATE/webpush.env" )
      log "Web Push keys created"
    else
      log "could not create Web Push keys; browser push stays off"
    fi
  fi
  if [ -s "$STATE/webpush.env" ]; then
    export NTFY_WEB_PUSH_PUBLIC_KEY="$(sed -n 's/^NTFY_WEB_PUSH_PUBLIC_KEY=//p' "$STATE/webpush.env")"
    export NTFY_WEB_PUSH_PRIVATE_KEY="$(sed -n 's/^NTFY_WEB_PUSH_PRIVATE_KEY=//p' "$STATE/webpush.env")"
    export NTFY_WEB_PUSH_EMAIL_ADDRESS="${NTFY_WEB_PUSH_EMAIL_ADDRESS:-admin@example.com}"
  fi
fi

# Wait for Postgres (bounded attempts, STANDARD 8.44).
if [ -n "${NTFY_DATABASE_URL:-}" ]; then
  hp=$(printf '%s' "$NTFY_DATABASE_URL" | sed -E 's#^[a-z]+://[^@]*@([^/?]+).*#\1#')
  host=${hp%:*}; port=${hp##*:}; [ "$port" = "$hp" ] && port=5432
  i=0
  until timeout 3 nc -z "$host" "$port" 2>/dev/null; do
    i=$((i + 1)); [ $i -ge 200 ] && break
    [ $((i % 10)) -eq 1 ] && log "waiting for Postgres at $host:$port"
    sleep 3
  done
fi

exec ntfy serve
