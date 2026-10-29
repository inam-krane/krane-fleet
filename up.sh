#!/usr/bin/env bash
# Starts both frontends behind one proxy:
#   app.lvh.me:8848     main checkout   (~/work/krane/apps)
#   review.lvh.me:8848  review worktree (default ~/work/krane/apps-review, or pass a path)
# Backends (core-api, kai-api, iam, db) come from `make up` in platform as usual.
# Ctrl-C stops everything this script started.
set -euo pipefail

MAIN="$HOME/work/krane/apps"
REVIEW="${1:-$HOME/work/krane/apps-review}"
HERE="$(cd "$(dirname "$0")" && pwd)"
LOGS="$HERE/logs"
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
# heap out of memory" and needs a restart. Applied only to the dev servers started below.
MAIN_HEAP_MB="${MAIN_HEAP_MB:-3072}"
REVIEW_HEAP_MB="${REVIEW_HEAP_MB:-2048}"

pids=()
cleanup() { kill "${pids[@]}" 2>/dev/null || true; }
trap cleanup EXIT INT TERM

caddy run --config "$HERE/Caddyfile.worktrees" --adapter caddyfile >"$LOGS/caddy.log" 2>&1 &
pids+=($!)

if [ -d "$REVIEW/packages/core" ]; then
  (cd "$REVIEW/packages/core" && NODE_OPTIONS="${NODE_OPTIONS:-} --max-old-space-size=$REVIEW_HEAP_MB" PORT="${REVIEW_CORE_PORT:-3010}" pnpm dev) >"$LOGS/review-core.log" 2>&1 &
  pids+=($!)
  echo "review: http://review.lvh.me:8848/core/projects  ($REVIEW, log: $LOGS/review-core.log)"
else
  echo "No review worktree at $REVIEW, starting the main checkout only."
fi

echo "main:   http://app.lvh.me:8848/core/projects  ($MAIN)"
cd "$MAIN" && NODE_OPTIONS="${NODE_OPTIONS:-} --max-old-space-size=$MAIN_HEAP_MB" DEV_PROXY=1 pnpm dev
