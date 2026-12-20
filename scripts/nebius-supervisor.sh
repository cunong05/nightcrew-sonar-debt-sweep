#!/usr/bin/env bash
# NightCrew supervisor for the Nebius AI Cloud VM: auto-restart the run if
# it dies, resume from runs/state.json checkpoint (run.mjs skips accepted
# and rejected issues). Heartbeat every 15s in runs/heartbeat.json.
# Exits when the Morning Report exists.
set -u
cd "$(dirname "$0")/.."
mkdir -p runs
exec 9>runs/supervisor.lock
if ! flock -n 9; then
  echo "[$(date -u +%FT%TZ)] supervisor already running, exiting" >> runs/supervisor.log
  exit 0
fi
echo $$ > runs/supervisor.pid
log() { echo "[$(date -u +%FT%TZ)] $*" >> runs/supervisor.log; }
log "supervisor start pid=$$"
last_restart=0
while true; do
  run_pid="$(cat runs/run.pid 2>/dev/null || echo '')"
  done_count="$(python3 -c 'import json;print(len(json.load(open("runs/state.json"))["done"]))' 2>/dev/null || echo 0)"
  alive=false
  if [ -n "$run_pid" ] && kill -0 "$run_pid" 2>/dev/null; then alive=true; fi
  printf '{"ts":"%s","supervisor_pid":%s,"run_pid":%s,"run_alive":%s,"done":%s}\n' \
    "$(date -u +%FT%TZ)" "$$" "${run_pid:-null}" "$alive" "${done_count:-0}" \
    > runs/heartbeat.json.tmp && mv runs/heartbeat.json.tmp runs/heartbeat.json
  if [ -f runs/MORNING-REPORT.md ]; then
    log "Morning Report exists, run finished; supervisor exiting"
    rm -f runs/supervisor.pid
    exit 0
  fi
  if [ "$alive" = false ]; then
    now=$(date +%s)
    if [ $((now - last_restart)) -lt 60 ]; then
      log "run dead but last restart <60s ago, waiting to avoid credit burn loop"
    else
      log "run pid=${run_pid:-none} dead, done=$done_count; restarting via nebius-start.sh (resume from checkpoint)"
      last_restart=$now
      if bash scripts/nebius-start.sh >> runs/supervisor.log 2>&1; then
        log "restart ok new run.pid=$(cat runs/run.pid 2>/dev/null)"
      else
        log "restart FAILED, will retry after backoff"
        last_restart=$((now + 240))
      fi
    fi
  fi
  sleep 15
done
