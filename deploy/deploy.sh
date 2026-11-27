#!/usr/bin/env bash
# Update FitShop linktree di VM: git clone (pertama kali) / git pull + build ulang container.
# Pakai:  ./deploy/deploy.sh   (atau `make deploy`).  Pastikan sudah di-push ke GitHub dulu.
# Login: SSH key, atau set SSHPASS=... (butuh sshpass) agar tidak ditanya password.
set -euo pipefail

HOST="${VM_HOST:-root@31.59.119.251}"
PORT="${VM_PORT:-21149}"
APP_DIR="/root/fitshop-link-profile"
REPO="https://github.com/mashbens/fitshop-link-profile.git"

SSH=(ssh -p "$PORT" -o StrictHostKeyChecking=accept-new)
[[ -n "${SSHPASS:-}" ]] && SSH=(sshpass -e "${SSH[@]}")

"${SSH[@]}" "$HOST" "
  set -e
  if [ ! -d '$APP_DIR/.git' ]; then git clone '$REPO' '$APP_DIR'; fi
  cd '$APP_DIR'
  git pull --ff-only
  docker compose up -d --build
  docker image prune -f >/dev/null
"

echo "✓ https://fitshop.bgcipta.web.id/"
