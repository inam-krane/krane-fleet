#!/usr/bin/env bash
# Per-worktree dev servers for T3 threads: core (Next) and web (Vite) behind wtN.lvh.me.
#   dev-server.sh start   claim a free slot (wt1-wt3), point .env.local at it, run core on 301N and web on 518N (foreground)
#   dev-server.sh stop    stop this worktree's server and free its slot (T3 settle action)
#   dev-server.sh status  list slots
# Needs Caddy from ~/work/krane-fleet/stack/up.sh (stack/Caddyfile) and backends from `make up`.
set -euo pipefail
SLOTS=(wt1 wt2 wt3)
STATE="$HOME/work/krane-fleet/var/slots"
HEAP_MB="${WT_HEAP_MB:-2048}"
wt="${T3CODE_WORKTREE_PATH:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
mkdir -p "$STATE"

alive() { [ -n "${1:-}" ] && kill -0 "$1" 2>/dev/null; }
slot_of() { grep -lx "path=$wt" "$STATE"/wt* 2>/dev/null | head -1 | xargs -r basename; }

case "${1:-start}" in
  status)
    for s in "${SLOTS[@]}"; do
      f="$STATE/$s"; [ -f "$f" ] || { echo "$s free"; continue; }
      pg=$(sed -n 's/^pgid=//p' "$f"); p=$(sed -n 's/^path=//p' "$f")
      if alive "$pg"; then echo "$s running $p"; else echo "$s stale $p"; fi
    done ;;
  stop)
    s=$(slot_of) || true
    [ -z "$s" ] && { echo "No slot for $wt"; exit 0; }
    pg=$(sed -n 's/^pgid=//p' "$STATE/$s")
    if alive "$pg"; then kill -TERM -- "-$pg" 2>/dev/null || true; fi
    rm -f "$STATE/$s"; echo "stopped $s" ;;
  start)
    if [ "$(git -C "$wt" rev-parse --git-dir)" = "$(git -C "$wt" rev-parse --git-common-dir)" ]; then
      echo "This is the main checkout, not a worktree. Run it with ~/work/krane-fleet/stack/up.sh instead."
      exit 1
    fi
    s=$(slot_of) || true
    if [ -z "$s" ]; then
      for c in "${SLOTS[@]}"; do
        f="$STATE/$c"
        if [ ! -f "$f" ] || ! alive "$(sed -n 's/^pgid=//p' "$f")"; then s=$c; break; fi
      done
    fi
    [ -z "$s" ] && { echo "All slots busy:"; "$0" status; exit 1; }
    port=$((3010 + ${s#wt}))
    wport=$((5180 + ${s#wt}))
    url="http://$s.lvh.me:8848"
    env="$wt/packages/core/.env.local"
    [ -f "$env" ] || { echo "Missing $env (run the setup action first)"; exit 1; }
    sed -i "s#^NEXT_PUBLIC_BASE_URL=.*#NEXT_PUBLIC_BASE_URL=$url#" "$env"
    printf 'path=%s\npgid=%s\n' "$wt" "$(ps -o pgid= $$ | tr -d ' ')" > "$STATE/$s"
    trap 'rm -f "$STATE/$s"; kill 0 2>/dev/null' EXIT
    export PATH="$HOME/.local/share/fnm:$PATH"; eval "$(fnm env --shell bash)"
    cd "$wt" && fnm use --install-if-missing >/dev/null
    echo "$s -> $url/core/projects (core :$port, heap ${HEAP_MB} MB) and $url/home/ (web :$wport)"
    (cd "$wt/packages/core" && NODE_OPTIONS="${NODE_OPTIONS:-} --max-old-space-size=$HEAP_MB" PORT=$port exec pnpm dev) &
    (cd "$wt/packages/web" && exec pnpm exec vite --port "$wport" --strictPort) &
    wait ;;
  *) echo "usage: dev-server.sh start|stop|status"; exit 2 ;;
esac
