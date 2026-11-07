#!/usr/bin/env bash
# Keeps the local stack (the main checkouts under ~/work/krane) current.
#   sync-stack.sh --dry-run   fetch only; report what would change and what would run
#   sync-stack.sh             fast-forward clean main checkouts, then run what the changes need:
#                             platform migrations, image rebuilds for changed dependencies,
#                             pnpm install for apps
# Skips any repo that is not on its default branch or has modified tracked files.
set -uo pipefail
KRANE="$HOME/work/krane"
REPOS=(platform kai-api core-api iam-service procurement apps)
DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1
declare -A NEED            # repo -> space-separated triggers
SUMMARY=()

note() { SUMMARY+=("$(printf '%-12s %s' "$1" "$2")"); }
has() { grep -qE "$2" <<<"$1"; }

for r in "${REPOS[@]}"; do
  d="$KRANE/$r"; [ -d "$d/.git" ] || { note "$r" "missing, skipped"; continue; }
  def=$(git -C "$d" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##'); def=${def:-main}
  git -C "$d" fetch --quiet origin || { note "$r" "fetch failed"; continue; }
  cur=$(git -C "$d" branch --show-current)
  if [ "$cur" != "$def" ]; then
    note "$r" "on '$cur', not '$def'. Skipped. origin/$def is $(git -C "$d" rev-list --count "$def..origin/$def" 2>/dev/null || echo '?') ahead of local $def"
    continue
  fi
  if [ -n "$(git -C "$d" status --porcelain --untracked-files=no)" ]; then
    note "$r" "has modified tracked files. Skipped"; continue
  fi
  n=$(git -C "$d" rev-list --count "HEAD..origin/$def")
  [ "$n" = 0 ] && { note "$r" "up to date"; continue; }
  changed=$(git -C "$d" diff --name-only "HEAD..origin/$def")
  t=""
  case "$r" in
    platform)
      has "$changed" '^packages/db/(migrations|seeds)/' && t+=" migrate"
      has "$changed" '^(package\.json|pnpm-lock\.yaml|packages/db/package\.json|Dockerfile)' && t+=" rebuild-migration"
      has "$changed" '^dev/docker-compose\.yml' && t+=" compose-changed" ;;
    kai-api)     has "$changed" '^(pyproject\.toml|uv\.lock|Dockerfile|docker-compose\.yml)' && t+=" rebuild" ;;
    core-api)    has "$changed" '^(go\.mod|go\.sum|Dockerfile|docker-compose\.yml)' && t+=" rebuild" ;;
    iam-service) has "$changed" '^(package\.json|bun\.lockb?|bunfig\.toml|pnpm-lock\.yaml|package-lock\.json|Dockerfile|docker-compose\.yml)' && t+=" rebuild" ;;
    procurement) has "$changed" '^packages/api/(pyproject\.toml|uv\.lock|Dockerfile)|^docker-compose.*\.yml' && t+=" rebuild" ;;
    apps)        has "$changed" '(^|/)pnpm-lock\.yaml$' && t+=" install" ;;
  esac
  NEED[$r]="$t"
  verb="pulled"; [ $DRY = 1 ] && verb="would pull"
  if [ -n "$t" ]; then note "$r" "$verb $n commit(s). Needs:$t"; else note "$r" "$verb $n commit(s). Code only, hot reload covers it."; fi
  [ $DRY = 0 ] && { git -C "$d" merge --ff-only --quiet "origin/$def" || note "$r" "fast-forward FAILED"; }
  # New env keys: added to .env.example by these commits and not set in the local .env.
  if has "$changed" '(^|/)\.env\.example$' && [ -f "$d/.env" ]; then
    keys() { sed -n 's/^\([A-Z0-9_]*\)=.*/\1/p' | sort -u; }
    added=$(comm -13 <(git -C "$d" show "HEAD:.env.example" 2>/dev/null | keys) \
                     <(git -C "$d" show "origin/$def:.env.example" 2>/dev/null | keys))
    missing=$(comm -23 <(echo "$added" | grep . ) <(keys < "$d/.env") | tr '\n' ' ')
    [ -n "$missing" ] && note "$r" "new keys in .env.example, not in your .env: $missing"
  fi
done

run() { echo "+ $*"; if [ $DRY = 1 ]; then return 0; fi; "$@" || note "error" "failed: $*"; }

if [ $DRY = 0 ]; then
  if [[ "${NEED[platform]:-}" == *migrate* || "${NEED[platform]:-}" == *rebuild-migration* ]]; then
    b=""; [[ "${NEED[platform]}" == *rebuild-migration* ]] && b="--build"
    (cd "$KRANE/platform" && run docker compose --env-file dev/.env -f dev/docker-compose.yml \
       up $b --no-deps --exit-code-from migration migration) && note "platform" "migrations ran"
  fi
  if [[ "${NEED[kai-api]:-}" == *rebuild* ]]; then
    (cd "$KRANE/kai-api" && GITHUB_TOKEN="$(gh auth token --user inam-krane)" run docker compose build kai-api docintel-worker docintel-worker-heavy \
       && run docker compose up -d kai-api docintel-worker docintel-worker-heavy) && note "kai-api" "image rebuilt and restarted"
  fi
  if [[ "${NEED[core-api]:-}" == *rebuild* ]]; then
    (cd "$KRANE/core-api" && run docker compose -f docker-compose.yml up -d --build) && note "core-api" "image rebuilt and restarted"
  fi
  if [[ "${NEED[iam-service]:-}" == *rebuild* ]]; then
    (cd "$KRANE/iam-service" && run docker compose up -d --build --no-deps iam-service) && note "iam-service" "image rebuilt and restarted"
  fi
  if [[ "${NEED[procurement]:-}" == *rebuild* ]] && docker ps --format '{{.Names}}' | grep -q '^procurement'; then
    (cd "$KRANE/procurement" && run docker compose -f docker-compose.yml -f docker-compose.platform.yml up -d --build api) && note "procurement" "image rebuilt and restarted"
  fi
  if [[ "${NEED[apps]:-}" == *install* ]]; then
    export PATH="$HOME/.local/share/fnm:$PATH"; eval "$(fnm env --shell bash)"
    (cd "$KRANE/apps" && fnm use --install-if-missing >/dev/null && run pnpm install --frozen-lockfile --prefer-offline) \
      && note "apps" "pnpm install done. Restart ~/work/krane-fleet/stack/up.sh to pick it up"
  fi
  [[ "${NEED[platform]:-}" == *compose-changed* ]] && note "platform" "dev/docker-compose.yml changed. Consider 'make up' to apply"
fi

echo; echo "Sync stack $( [ $DRY = 1 ] && echo '(dry run)' ) $(date '+%Y-%m-%d %H:%M')"
printf '  %s\n' "${SUMMARY[@]}"
