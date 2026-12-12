#!/usr/bin/env bash
# T3 "setup worktree" action for apps. Runs once when T3 creates a worktree for a new thread.
# Copies the git-ignored local files a worktree lacks, then installs dependencies.
set -euo pipefail
src="${T3CODE_PROJECT_ROOT:?}"
dst="${T3CODE_WORKTREE_PATH:?}"
[ "$src" = "$dst" ] && { echo "Not a worktree, nothing to do."; exit 0; }

for f in packages/core/.env.local packages/core/.env.e2e.local packages/core/e2e/.env \
         packages/core/e2e/.auth packages/web/.env.development.local .claude/settings.local.json \
         CLAUDE.local.md; do
  if [ -e "$src/$f" ] && [ ! -e "$dst/$f" ]; then
    mkdir -p "$dst/$(dirname "$f")"
    cp -r "$src/$f" "$dst/$f"
    echo "copied $f"
  fi
done

export PATH="$HOME/.local/share/fnm:$PATH"
eval "$(fnm env --shell bash)"
cd "$dst"
# Uses the version the worktree pins in .nvmrc, and installs it first if it is missing.
fnm use --install-if-missing
pnpm install --frozen-lockfile --prefer-offline
echo "worktree ready"
