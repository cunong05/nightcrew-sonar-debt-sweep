#!/usr/bin/env bash
# Single-issue Fixer smoke test (NC-01 only, no 21m sleep, no Morning
# Report). Run AFTER codespaces-reset.sh and BEFORE the clean 6h start.
# Success = log shows ACCEPTED NC-01. Then reset again before starting.
set -uo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$HOME/.tirion/bin:$PATH"
export NIGHTCREW_MODEL="${NIGHTCREW_MODEL:-moonshotai/Kimi-K3}"
export NIGHTCREW_CYCLE_MINUTES=0
export NIGHTCREW_ONLY=NC-01
: "${NEBIUS_API_KEY:?NEBIUS_API_KEY secret missing}"
command -v omega >/dev/null || { echo "omega missing, run scripts/codespaces-setup.sh"; exit 1; }
command -v tirion >/dev/null || { echo "tirion missing, run scripts/codespaces-setup.sh"; exit 1; }
tirion --version
omega login nebius --api-key --key "$NEBIUS_API_KEY" >/dev/null
export TIRION_HOME="$HOME/.tirion-nightcrew"
mkdir -p "$TIRION_HOME/config" runs
cp tirion/user-settings.toml "$TIRION_HOME/config/user-settings.toml"
chmod 700 "$TIRION_HOME"
node agent/run.mjs 2>&1 | tee -a runs/nohup.log
echo "--- smoke test finished: look for ACCEPTED NC-01 above ---"
