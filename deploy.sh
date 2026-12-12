#!/usr/bin/env bash
# verify, pull, start. run as root
set -euo pipefail
cd "$(dirname "$0")"

image=$(docker compose config --images)
if [[ $image != ghcr.io/travi107/ravithapa.com*@sha256:* ]]; then
  echo "not pinned by digest: $image" >&2
  exit 1
fi

echo "verifying $image"
cosign verify -t 10m \
  --certificate-identity "https://github.com/TRavi107/ravithapa.com/.github/workflows/image.yml@refs/heads/main" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  "$image" >/dev/null

docker compose pull --quiet
docker compose up -d --wait --wait-timeout 120
docker compose ps
