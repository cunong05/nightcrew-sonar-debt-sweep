#!/usr/bin/env bash
# One-time setup inside a fresh GitHub Codespace (2-core).
# Tirion is PINNED to 0.5.0.983, the build proven in the local run that
# accepted 10 issues. The official installer takes --version with the
# four-part release number (verified in tirioncode/tirion install.sh).
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$HOME/.tirion/bin:$PATH"
mkdir -p "$HOME/.local/bin"
npm config set prefix "$HOME/.local"
node -v
npm install -g @future-agi/omega@1.8.3
omega --version
TIRION_PIN="0.5.0.983"
current="$(tirion --version 2>/dev/null || true)"
case "$current" in
  *"$TIRION_PIN"*) echo "tirion already pinned: $current" ;;
  *)
    echo "installing tirion $TIRION_PIN (was: ${current:-none})"
    curl -fsSL https://raw.githubusercontent.com/tirioncode/tirion/main/install.sh \
      | sh -s -- --version "$TIRION_PIN" --no-app --no-shell-update
    ;;
esac
export PATH="$HOME/.local/bin:$HOME/.tirion/bin:$PATH"
installed="$(tirion --version)"
echo "tirion version: $installed"
case "$installed" in
  *"$TIRION_PIN"*) ;;
  *) echo "ERROR: tirion $TIRION_PIN required, got $installed" >&2; exit 1 ;;
esac
npm test --silent
echo "codespaces setup done"
