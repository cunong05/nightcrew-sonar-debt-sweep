#!/usr/bin/env bash
# One-time setup inside a fresh GitHub Codespace (2-core).
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin"
npm config set prefix "$HOME/.local"
node -v
npm install -g @future-agi/omega@1.8.3
omega --version
if ! command -v tirion >/dev/null; then
  curl -fsSL https://raw.githubusercontent.com/tirioncode/tirion/main/install.sh | sh
fi
export PATH="$HOME/.local/bin:$HOME/.tirion/bin:$PATH"
tirion --version
npm test --silent
echo "codespaces setup done"
