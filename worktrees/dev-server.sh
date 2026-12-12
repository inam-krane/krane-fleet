#!/usr/bin/env bash
# Per-worktree dev servers for T3 threads: core (Next) and web (Vite) behind wtN.lvh.me.
#   dev-server.sh start [--slot wtN]   claim a free slot (wt1-wt3; or exactly wtN, failing if it's taken),
#                         point .env.local at it, run core on 301N and web on 518N (foreground)
#   dev-server.sh stop    stop this worktree's server and free its slot (T3 settle action)
#   dev-server.sh status  list slots
# start brings up the shared Caddy proxy (stack/Caddyfile) if it is down. Caddy then runs on its
# own: stopping a slot never stops it. Backends still come from `make up` in platform.
set -euo pipefail
SLOTS=(wt1 wt2 wt3)
STATE="$HOME/work/krane-fleet/var/slots"
HEAP_MB="${WT_HEAP_MB:-2048}"
wt="${T3CODE_WORKTREE_PATH:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
mkdir -p "$STATE"

PROXY_LOG="$HOME/work/krane-fleet/var/logs/caddy.log"

proxy_up() { ss -ltn | grep -q ':8848 '; }

# Start Caddy in its own session, so a slot's stop (which kills its process group) can't take it down.
ensure_proxy() {
  proxy_up && return 0
  echo "Proxy on :8848 is down; starting Caddy (it keeps running after this slot stops)."
  mkdir -p "$(dirname "$PROXY_LOG")"
  setsid caddy run --config "$HOME/work/krane-fleet/stack/Caddyfile" --adapter caddyfile \
    >"$PROXY_LOG" 2>&1 </dev/null &
  for _ in $(seq 20); do proxy_up && return 0; sleep 0.5; done
  echo "Caddy did not come up on :8848. See $PROXY_LOG"; exit 1
}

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
    ensure_proxy
    [ -n "$(docker ps -q 2>/dev/null)" ] || echo "Warning: no Docker containers running. The backends come from \`make up\` in platform; ask Inam."
    want=""
    [ "${2:-}" = --slot ] && want="${3:?usage: dev-server.sh start --slot wt1|wt2|wt3}"
    s=$(slot_of) || true
    if [ -n "$want" ]; then
      case " ${SLOTS[*]} " in *" $want "*) ;; *) echo "No slot named $want (use ${SLOTS[*]})"; exit 2 ;; esac
      [ -n "$s" ] && [ "$s" != "$want" ] && { echo "This worktree already holds $s"; exit 1; }
      f="$STATE/$want"
      if [ -z "$s" ] && [ -f "$f" ] && alive "$(sed -n 's/^pgid=//p' "$f")"; then
        echo "$want is taken by $(sed -n 's/^path=//p' "$f")"; exit 1
      fi
      s=$want
    fi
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
