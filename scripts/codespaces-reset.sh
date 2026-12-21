#!/usr/bin/env bash
# Reset NightCrew to a clean slate inside the codespace.
# Archives the old runs/ checkpoint, restores sample-app to the repo
# state, and leaves secrets/config untouched. Refuses to run while a
# NightCrew run process is alive.
set -euo pipefail
cd "$(dirname "$0")/.."
if pgrep -f "agent/run.mjs" >/dev/null 2>&1 || pgrep -f "codespaces-start.sh" >/dev/null 2>&1; then
  echo "ERROR: NightCrew run still alive. Stop it with Ctrl+C first." >&2
  exit 1
fi
ts="$(date -u +%Y%m%dT%H%M%SZ)"
if [ -d runs ] && [ -n "$(ls -A runs 2>/dev/null)" ]; then
  mkdir -p "runs-archive-$ts"
  # Move checkpoint/log files, keep the runs/ dir itself.
  find runs -mindepth 1 -maxdepth 1 -exec mv {} "runs-archive-$ts/" \;
  echo "archived old runs/ to runs-archive-$ts/"
fi
mkdir -p runs
touch runs/.gitkeep
git checkout -- sample-app 2>/dev/null || true
echo "reset done: checkpoint cleared, sample-app restored"
