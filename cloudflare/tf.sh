#!/usr/bin/env bash
# terraform on the server, run as root
set -euo pipefail
cd "$(dirname "$0")"

state=/etc/salon/terraform
install -d -m 700 "$state"
plugins=/var/cache/terraform-plugins # optional, see README
mkdir -p "$plugins"

if [ -z "${CLOUDFLARE_API_TOKEN:-}" ] && [ "${1:-}" != init ] && [ "${1:-}" != output ]; then
  read -rsp "cloudflare api token: " CLOUDFLARE_API_TOKEN
  echo >&2
fi
export CLOUDFLARE_API_TOKEN="${CLOUDFLARE_API_TOKEN:-}"

tty=()
[ -t 0 ] && [ -t 1 ] && tty=(-it)
exec docker run --rm "${tty[@]}" \
  -e CLOUDFLARE_API_TOKEN \
  -v "$PWD:/tf" -w /tf \
  -v "$state:/state" \
  -v "$plugins:/root/.terraform.d/plugins:ro" \
  hashicorp/terraform:1.17.3@sha256:6d6999dfef9c3b8c2e2b34bd13cd8c5f856b17565933d505c62add4893891a0f "$@"
