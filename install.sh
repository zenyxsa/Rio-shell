#!/usr/bin/env bash
# Rio Shell — one-line installer
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/zenyxsa/Rio-shell/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/zenyxsa/Rio-shell/main/install.sh | bash -s -- --skip-deps
set -euo pipefail

REPO_URL="${RIO_REPO_URL:-https://github.com/zenyxsa/Rio-shell.git}"
BRANCH="${RIO_BRANCH:-main}"
INSTALL_DIR="${RIO_INSTALL_DIR:-$HOME/.local/src/Rio-shell}"

say() { printf '\033[1;36m[Rio]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[Rio]\033[0m %s\n' "$*" >&2; }

if ! command -v git >/dev/null 2>&1; then
    err "git is required. Install git and re-run this command."
    exit 1
fi

mkdir -p "$(dirname "$INSTALL_DIR")"

if [[ -d "$INSTALL_DIR/.git" ]]; then
    say "Updating existing checkout at $INSTALL_DIR..."
    git -C "$INSTALL_DIR" fetch --depth 1 origin "$BRANCH"
    git -C "$INSTALL_DIR" reset --hard "origin/$BRANCH"
else
    say "Cloning Rio Shell into $INSTALL_DIR..."
    git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$INSTALL_DIR"
fi

chmod +x "$INSTALL_DIR/setup" "$INSTALL_DIR/scripts/rio" 2>/dev/null || true

say "Launching installer..."
cd "$INSTALL_DIR"
exec bash ./setup install "$@"
