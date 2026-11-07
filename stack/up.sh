#!/usr/bin/env bash
# Starts the dev proxy and the main apps checkout (core and web) on app.lvh.me:8848.
# Worktree slots (wt1-wt3.lvh.me) use the same proxy; start them per thread with worktrees/dev-server.sh.
# Backends (core-api, kai-api, iam, db) come from `make up` in platform as usual.
# Ctrl-C stops everything this script started.
set -euo pipefail

MAIN="$HOME/work/krane/apps"
HERE="$(dirname "$(readlink -f "$0")")"
ROOT="$(dirname "$HERE")"
LOGS="$ROOT/var/logs"
mkdir -p "$LOGS"

# WSL started without a login session leaves no runtime dir, and fnm cannot load node.
if [ ! -d "/run/user/$(id -u)" ]; then
  echo "Missing /run/user/$(id -u). Run: sudo systemctl start user@$(id -u)"
  echo "Permanent fix: sudo loginctl enable-linger $USER"
  exit 1
fi

export PATH="$HOME/.local/share/fnm:$PATH"
eval "$(fnm env --shell bash)"
command -v pnpm >/dev/null || { echo "pnpm not found after loading fnm"; exit 1; }
command -v caddy >/dev/null || { echo "caddy not found on PATH"; exit 1; }

if ss -ltn | grep -q ':8848 '; then
  echo "Port 8848 is already in use. Stop the other proxy (or make up-web) first."
  exit 1
fi

# Next 14 dev memory grows with every route it compiles (4.7 GB seen warm). A heap cap keeps
# one server from starving the others and the backends; past it Next exits with "JavaScript
# heap out of memory" and needs a restart.
MAIN_HEAP_MB="${MAIN_HEAP_MB:-3072}"

pids=()
cleanup() { kill "${pids[@]}" 2>/dev/null || true; }
trap cleanup EXIT INT TERM

caddy run --config "$HERE/Caddyfile" --adapter caddyfile >"$LOGS/caddy.log" 2>&1 &
pids+=($!)

echo "main: http://app.lvh.me:8848/core/projects and /home/  ($MAIN)"
cd "$MAIN" && NODE_OPTIONS="${NODE_OPTIONS:-} --max-old-space-size=$MAIN_HEAP_MB" DEV_PROXY=1 pnpm dev
