#!/usr/bin/env bash
# One-time setup on a fresh Nebius AI Cloud Ubuntu 24.04 CPU VM.
# Run as the cloud-init user (nightcrew) after /etc/nightcrew.env exists.
# Installs Node 24, Omega, Tirion, clones this repo fresh (sample-app
# pristine, run from zero), installs a systemd service for the supervisor,
# and starts the 6h+ unattended run.
set -euo pipefail
exec >> /tmp/nightcrew-setup.log 2>&1
echo "[$(date -u +%FT%TZ)] setup start"
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -y
sudo apt-get install -y git curl gnupg python3 xz-utils ca-certificates
# Node 24 tarball (Ubuntu apt nodejs is too old for Omega, needs >=22.18)
if ! node -v 2>/dev/null | grep -q '^v24'; then
  curl -fsSL https://nodejs.org/dist/v24.11.1/node-v24.11.1-linux-x64.tar.xz -o /tmp/node.tar.xz
  sudo tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1
fi
node -v; npm -v
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
npm config set prefix "$HOME/.local"
npm install -g @future-agi/omega@1.8.3
omega --version
if ! command -v tirion >/dev/null; then
  curl -fsSL https://raw.githubusercontent.com/tirioncode/tirion/main/install.sh | sh
fi
tirion --version
cd "$HOME"
if [ ! -d nightcrew-sonar-debt-sweep ]; then
  git clone https://github.com/cunong05/nightcrew-sonar-debt-sweep.git
fi
cd nightcrew-sonar-debt-sweep
npm test --silent
# systemd service: supervisor survives reboots, resumes from checkpoint
sudo tee /etc/systemd/system/nightcrew.service >/dev/null <<EOF
[Unit]
Description=NightCrew supervisor (6h unattended run)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$HOME/nightcrew-sonar-debt-sweep
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
ExecStart=/bin/bash scripts/nebius-supervisor.sh
Restart=always
RestartSec=30

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable nightcrew.service
sudo systemctl start nightcrew.service
sleep 20
cat runs/heartbeat.json || true
tail -5 runs/nohup.log || true
echo "[$(date -u +%FT%TZ)] setup done, run started under systemd nightcrew.service"
