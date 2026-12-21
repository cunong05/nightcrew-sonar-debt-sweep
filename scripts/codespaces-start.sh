#!/usr/bin/env bash
# Foreground NightCrew run for GitHub Codespaces.
# Keep this terminal open: the 60s heartbeat print is terminal output,
# which resets the Codespaces idle timeout. Session cap is 12h, so a
# 6h+ run fits. The key comes from the Codespaces user secret
# NEBIUS_API_KEY and is never printed or committed.
set -uo pipefail
cd "$(dirname "$0")/.."
# Anti-double-run lock: a second start in another terminal exits here.
mkdir -p runs
exec 9>"runs/.codespaces-start.lock"
if ! flock -n 9; then
  echo "ERROR: NightCrew already running in another terminal. Not starting a second run." >&2
  exit 1
fi
export PATH="$HOME/.local/bin:$HOME/.tirion/bin:$PATH"
export NIGHTCREW_MODEL="${NIGHTCREW_MODEL:-moonshotai/Kimi-K3}"
# 18 issues x 21m sleep = 378m of sleep alone, plus per-cycle work,
# so the unattended run clears 6h with margin.
export NIGHTCREW_CYCLE_MINUTES="${NIGHTCREW_CYCLE_MINUTES:-21}"
: "${NEBIUS_API_KEY:?NEBIUS_API_KEY secret missing - add it in GitHub Settings > Codespaces > Secrets}"
command -v omega >/dev/null || { echo "omega missing, run scripts/codespaces-setup.sh"; exit 1; }
command -v tirion >/dev/null || { echo "tirion missing, run scripts/codespaces-setup.sh"; exit 1; }
omega login nebius --api-key --key "$NEBIUS_API_KEY" >/dev/null
export TIRION_HOME="$HOME/.tirion-nightcrew"
mkdir -p "$TIRION_HOME/config" runs
cp tirion/user-settings.toml "$TIRION_HOME/config/user-settings.toml"
chmod 700 "$TIRION_HOME"
# Heartbeat ticker: terminal output every 60s keeps the codespace awake
# and proves liveness in the log.
( while true; do echo "[$(date -u +%FT%TZ)] heartbeat codespace alive"; sleep 60; done ) &
TICKER=$!
trap 'kill $TICKER 2>/dev/null || true' EXIT
echo "[$(date -u +%FT%TZ)] NightCrew codespaces run start cycle=${NIGHTCREW_CYCLE_MINUTES}m"
while [ ! -f runs/MORNING-REPORT.md ]; do
  node agent/run.mjs 2>&1 | tee -a runs/nohup.log
  [ -f runs/MORNING-REPORT.md ] && break
  echo "[$(date -u +%FT%TZ)] run exited before Morning Report, resuming from checkpoint in 30s"
  sleep 30
done
echo "[$(date -u +%FT%TZ)] NightCrew finished"
cat runs/MORNING-REPORT.md
