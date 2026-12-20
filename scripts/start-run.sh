#!/usr/bin/env bash
# Start the 6h+ unattended NightCrew run. Requires FIREWORKS_API_KEY in env.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"
if [ -z "${FIREWORKS_API_KEY:-}" ]; then
  echo "BLOCKER: FIREWORKS_API_KEY not set" >&2; exit 2
fi
# Small live test call first (1 token-ish), key never printed.
curl -fsS https://api.fireworks.ai/inference/v1/chat/completions \
  -H "Authorization: Bearer $FIREWORKS_API_KEY" -H "Content-Type: application/json" \
  -d "{\"model\":\"${NIGHTCREW_MODEL:-accounts/fireworks/models/kimi-k2-instruct}\",\"messages\":[{\"role\":\"user\",\"content\":\"ping\"}],\"max_tokens\":5}" \
  | head -c 300; echo
omega login fireworks --api-key --key "$FIREWORKS_API_KEY" >/dev/null
nohup node agent/run.mjs >> runs/nohup.log 2>&1 &
echo "NightCrew started pid=$! log=runs/nohup.log"
