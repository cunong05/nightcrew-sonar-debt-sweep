#!/usr/bin/env bash
# Start the 6h+ unattended NightCrew run on Nebius Token Factory.
# The API key lives in Secure Vault (custom.nebius); this script fetches a
# fresh hsurr surrogate from authd. The real key is never printed or stored.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"
export NIGHTCREW_MODEL="${NIGHTCREW_MODEL:-moonshotai/Kimi-K3}"
export NIGHTCREW_CYCLE_MINUTES="${NIGHTCREW_CYCLE_MINUTES:-20}"
NEBIUS_API_KEY="$(python3 - <<'PY'
import sys
sys.path.insert(0, "/opt/muse/skills/custom-connector-setup/bin")
from dynamic_credentials import dynamic_credential_entry
print(dynamic_credential_entry("custom.nebius")["surrogate"])
PY
)"
export NEBIUS_API_KEY
# Small live test call with tools first; key never printed.
python3 - <<'PY'
import os, requests
h = {"Authorization": "Bearer " + os.environ["NEBIUS_API_KEY"], "Content-Type": "application/json"}
body = {"model": os.environ["NIGHTCREW_MODEL"],
        "messages": [{"role": "user", "content": "Call the ping tool with value ok."}],
        "tools": [{"type": "function", "function": {"name": "ping", "description": "ping",
                   "parameters": {"type": "object", "properties": {"value": {"type": "string"}}, "required": ["value"]}}}],
        "max_tokens": 200}
r = requests.post("https://api.tokenfactory.nebius.com/v1/chat/completions", headers=h, json=body, timeout=120)
print("nebius test", r.status_code, "tool_calls" in r.text)
r.raise_for_status()
PY
omega login nebius --api-key --key "$NEBIUS_API_KEY" >/dev/null
# Tirion refuses a group-writable home; keep its home in /tmp, config from repo.
export TIRION_HOME=/tmp/tirion-home-nightcrew
mkdir -p "$TIRION_HOME/config"
cp tirion/user-settings.toml "$TIRION_HOME/config/user-settings.toml"
chmod 700 "$TIRION_HOME"
mkdir -p runs
nohup node agent/run.mjs >> runs/nohup.log 2>&1 &
echo $! > runs/run.pid
echo "NightCrew started pid=$(cat runs/run.pid) model=nebius:$NIGHTCREW_MODEL log=runs/nohup.log"
