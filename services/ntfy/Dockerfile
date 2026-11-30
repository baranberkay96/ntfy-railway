# syntax=docker/dockerfile:1
#
# ntfy 2.38.3 for Railway.
#
# Base: the official image binwiederhier/ntfy:v2.38.3 (Alpine, pushed
# 2026-11-27), pinned by digest. To upgrade, change tag and digest together.
# railway-start.sh hashes the admin password, creates the Web Push keys once
# (kept on the volume) and starts `ntfy serve`.
FROM binwiederhier/ntfy:v2.38.3@sha256:874299b207a9815e7a0cf551b3a094241db7604fa2d274bbd86f569154b6ea51
COPY --chmod=0755 railway-start.sh /usr/local/bin/railway-start.sh
ENV PORT=8080
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/railway-start.sh"]
