#!/usr/bin/env bash
# One-shot demo deploy. Run on a server with Docker + compose:  bash deploy.sh
set -e
[ -f .env ] || cat > .env <<ENV
POSTGRES_PASSWORD=$(python3 -c "import secrets;print(secrets.token_urlsafe(24))")
BLOODLINE_SECRET_KEY=$(python3 -c "import secrets;print(secrets.token_urlsafe(48))")
ALLOWED_ORIGINS=*
ENV
docker compose up -d --build
echo "Waiting for API..."; for i in $(seq 1 40); do curl -sf localhost:8000/health >/dev/null && break; sleep 3; done
docker compose exec -T api python -m app.seed
echo; echo "DONE -> open http://<SERVER_IP>:8080  (allow ports 8080 and 8000 in the firewall)"
