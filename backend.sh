#!/usr/bin/env bash
# Backend actions for T3 projects kai-api and core-api.
#   backend.sh <kai|core> restart   restart the running container
#   backend.sh <kai|core> logs      follow its logs
#   backend.sh <kai|core> use       serve this thread's worktree code from the shared container (swap)
#   backend.sh <kai|core> restore   serve the main checkout's code again
#   backend.sh <kai|core> which     show which folder the container serves
# One container per service: "use" recreates it with the worktree mounted, so every frontend
# (app.lvh.me and the wtN slots) talks to that code until "restore" or the next "use".
set -euo pipefail
case "${1:-}" in
  kai)  repo=kai-api;  project=kai-api;  service=kai-api; container=kai-api; deps='^(pyproject\.toml|uv\.lock|Dockerfile)$' ;;
  core) repo=core-api; project=core-api; service=api;     container=core-api-api-1; deps='^(go\.mod|go\.sum|Dockerfile)$' ;;
  *) echo "usage: backend.sh <kai|core> <restart|logs|use|restore|which>"; exit 2 ;;
esac
main="$HOME/work/krane/$repo"
here="${T3CODE_WORKTREE_PATH:-$(git rev-parse --show-toplevel 2>/dev/null || echo "$main")}"

serving() { docker inspect "$container" --format '{{range .Mounts}}{{.Source}} {{end}}' 2>/dev/null | tr ' ' '\n' | grep -m1 "/$repo\|/worktrees/" || echo "unknown"; }

recreate_from() {   # $1 = folder whose code and .env the container should use
  local dir="$1" build=""
  [ -f "$dir/.env" ] || { echo "Missing $dir/.env (run the setup action first)"; exit 1; }
  if [ "$dir" != "$main" ] && git -C "$dir" diff --name-only "$(git -C "$main" rev-parse HEAD)" HEAD | grep -qE "$deps"; then
    echo "Dependencies differ from main: rebuilding the image first (kai-api can take ~10 min)."
    build="--build"
  fi
  local token=""; [ "$repo" = kai-api ] && token="$(gh auth token --user inam-krane 2>/dev/null || true)"
  (cd "$dir" && GITHUB_TOKEN="$token" docker compose -p "$project" -f docker-compose.yml \
     up -d --no-deps --force-recreate $build "$service")
  echo "$container now serves: $(serving)"
}

case "${2:-}" in
  restart) docker restart "$container" >/dev/null && echo "restarted $container (serving $(serving))" ;;
  logs)    docker logs -f --tail 200 "$container" ;;
  which)   echo "$container serves: $(serving)" ;;
  use)
    [ "$here" = "$main" ] && { echo "This is the main checkout. Use 'restore' to serve main."; exit 1; }
    recreate_from "$here" ;;
  restore) recreate_from "$main" ;;
  *) echo "usage: backend.sh <kai|core> <restart|logs|use|restore|which>"; exit 2 ;;
esac
