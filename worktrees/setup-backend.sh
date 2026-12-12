#!/usr/bin/env bash
# T3 "setup worktree" action for backend repos (kai-api, core-api, data-pipeline).
# Copies the git-ignored local files a worktree lacks; Python repos also get their venv.
set -euo pipefail
src="${T3CODE_PROJECT_ROOT:?}"
dst="${T3CODE_WORKTREE_PATH:?}"
[ "$src" = "$dst" ] && { echo "Not a worktree, nothing to do."; exit 0; }

case "$(basename "$src")" in
  kai-api)       files=(.env .claude/settings.local.json CLAUDE.local.md); py=1 ;;
  core-api)      files=(.env env/Makefile.override .claude/settings.local.json CLAUDE.local.md); py=0 ;;
  data-pipeline) files=(.env.dagster .env.docintel .env.integrations env/Makefile.override .claude/settings.local.json); py=1 ;;
  *) echo "No setup defined for $(basename "$src")"; exit 0 ;;
esac

for f in "${files[@]}"; do
  if [ -e "$src/$f" ] && [ ! -e "$dst/$f" ]; then
    mkdir -p "$dst/$(dirname "$f")"; cp -r "$src/$f" "$dst/$f"; echo "copied $f"
  fi
done

if [ "$py" = 1 ] && [ -f "$dst/uv.lock" ]; then
  cd "$dst" && uv sync --frozen
fi
echo "worktree ready"
