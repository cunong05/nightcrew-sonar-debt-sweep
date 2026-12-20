#!/usr/bin/env bash
# Start NightCrew on a Nebius AI Cloud VM (fresh 6h+ run from zero).
# The Token Factory API key is read from /etc/nightcrew.env (mode 600,
# written by cloud-init from a key the account owner pasted in the Nebius
# console). The key is never printed or committed.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
export NIGHTCREW_MODEL="${NIGHTCREW_MODEL:-moonshotai/Kimi-K3}"
# 18 issues x 21m sleep = 378m of sleep alone, plus per-cycle work time,
# so the unattended run clears 6h with margin instead of landing on it.
export NIGHTCREW_CYCLE_MINUTES="${NIGHTCREW_CYCLE_MINUTES:-21}"
set -a
# shellcheck disable=SC1091
. /etc/nightcrew.env
set +a
: "${NEBIUS_API_KEY:?NEBIUS_API_KEY missing in /etc/nightcrew.env}"
# Small live test call with tools first; key never printed.
python3 - <<'PY'
import json, os, urllib.request
body = json.dumps({
    "model": os.environ["NIGHTCREW_MODEL"],
    "messages": [{"role": "user", "content": "Call the ping tool with value ok."}],
    "tools": [{"type": "function", "function": {"name": "ping", "description": "ping",
               "parameters": {"type": "object", "properties": {"value": {"type": "string"}},
                              "required": ["value"]}}}],
    "max_tokens": 200}).encode()
req = urllib.request.Request(
    "https://api.tokenfactory.nebius.com/v1/chat/completions", data=body,
    headers={"Authorization": "Bearer " + os.environ["NEBIUS_API_KEY"],
             "Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=120) as r:
    print("nebius test", r.status, "tool_calls" in r.read().decode())
PY
omega login nebius --api-key --key "$NEBIUS_API_KEY" >/dev/null
export TIRION_HOME="$HOME/.tirion-nightcrew"
mkdir -p "$TIRION_HOME/config"
cp tirion/user-settings.toml "$TIRION_HOME/config/user-settings.toml"
chmod 700 "$TIRION_HOME"
mkdir -p runs
nohup node agent/run.mjs >> runs/nohup.log 2>&1 &
echo $! > runs/run.pid
echo "NightCrew started pid=$(cat runs/run.pid) model=nebius:$NIGHTCREW_MODEL cycle=${NIGHTCREW_CYCLE_MINUTES}m log=runs/nohup.log"
