#!/usr/bin/env bash
# Create .env from .env.example with freshly generated secrets.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
  echo ".env already exists, leaving it untouched." >&2
  exit 0
fi

secret_key=$(openssl rand -base64 64 | tr -d '\n=' | tr '+/' '-_')
db_password=$(openssl rand -hex 24)

sed -e "s|^PENPOT_SECRET_KEY=.*|PENPOT_SECRET_KEY=${secret_key}|" \
    -e "s|^PENPOT_DB_PASSWORD=.*|PENPOT_DB_PASSWORD=${db_password}|" \
    .env.example > .env
chmod 600 .env
echo "Created .env with generated secrets."
