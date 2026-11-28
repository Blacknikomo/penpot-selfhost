#!/usr/bin/env bash
# Refresh docker-compose.yaml from the official Penpot repository and show the diff.
set -euo pipefail
cd "$(dirname "$0")/.."

url=https://raw.githubusercontent.com/penpot/penpot/main/docker/images/docker-compose.yaml
curl -fsSL -o docker-compose.yaml "$url"
git --no-pager diff --stat -- docker-compose.yaml || true
echo "Review with 'git diff docker-compose.yaml', then 'make config' to validate."
