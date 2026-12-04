#!/usr/bin/env bash
# Prometheus + Grafana-г асаана.
# WSL доторх Docker Engine-д host.docker.internal нь Windows руу заадаггүй тул
# Windows хостын IP-г (default gateway) HOST_IP болгон дамжуулна.
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f .env ]; then
  echo "monitoring/.env алга. .env.example-ийг хуулж GRAFANA_ADMIN_PASSWORD-оо тохируулна уу." >&2
  exit 1
fi

if grep -qi microsoft /proc/version 2>/dev/null; then
  HOST_IP="$(ip route show default | awk '{print $3; exit}')"
  export HOST_IP
  echo "WSL илэрлээ: Windows хост = $HOST_IP"
fi

docker compose up -d "$@"
echo "Prometheus: http://localhost:9090   Grafana: http://localhost:3001"
