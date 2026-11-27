#!/usr/bin/env bash
# Salin config nginx ke VM lalu reload.  Pakai:  ./deploy/nginx.sh  (atau `make nginx`).
# Asumsi sama seperti undangan: nginx jalan di Docker dari /root/nginx, conf di /root/nginx/config/conf.d (di-mount read-only).
# Kalau path/nama container nginx-mu beda, ubah NGINX_DIR / NGINX_CONTAINER di bawah.
set -euo pipefail

HOST="${VM_HOST:-root@31.59.119.251}"
PORT="${VM_PORT:-21149}"
NGINX_DIR="${NGINX_DIR:-/root/nginx/config/conf.d}"
NGINX_CONTAINER="${NGINX_CONTAINER:-nginx}"
CONF="fitshop-bgcipta-web-id.conf"

SSH=(ssh -p "$PORT" -o StrictHostKeyChecking=accept-new)
SCP=(scp -P "$PORT" -o StrictHostKeyChecking=accept-new)
if [[ -n "${SSHPASS:-}" ]]; then SSH=(sshpass -e "${SSH[@]}"); SCP=(sshpass -e "${SCP[@]}"); fi

cd "$(dirname "$0")"
"${SCP[@]}" "$CONF" "$HOST:$NGINX_DIR/$CONF"
"${SSH[@]}" "$HOST" "docker exec '$NGINX_CONTAINER' nginx -t && docker exec '$NGINX_CONTAINER' nginx -s reload"

echo "✓ nginx reload — https://fitshop.bgcipta.web.id/"
