#!/usr/bin/env bash
# T3 "setup worktree" action for the krane-fleet project (the home repo).
# A home thread's worktree folder is laid out like ~/work: krane-fleet/ plus krane/<repo>/ for each
# repo the thread was given. This runs the matching per-repo setup on each of those worktrees.
#   setup-home.sh            set up the worktree T3 just made (uses T3CODE_WORKTREE_PATH)
#   setup-home.sh <folder>   set up the repos under a thread folder by hand
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
if [ $# -gt 0 ]; then
  root="$1"
else
  wt="${T3CODE_WORKTREE_PATH:?}"
  [ "$wt" = "${T3CODE_PROJECT_ROOT:-}" ] && { echo "Not a worktree, nothing to do."; exit 0; }
  root="$(dirname "$wt")"
fi

found=0
for dst in "$root"/krane/*/; do
  dst="${dst%/}"
  name="$(basename "$dst")"
  [ -e "$dst/.git" ] || continue
  src="$HOME/work/krane/$name"
  [ -d "$src" ] || { echo "skip $name: no main checkout at $src"; continue; }
  found=1
  echo "== $name"
  case "$name" in
    apps) T3CODE_PROJECT_ROOT="$src" T3CODE_WORKTREE_PATH="$dst" bash "$here/setup-apps.sh" ;;
    *)    T3CODE_PROJECT_ROOT="$src" T3CODE_WORKTREE_PATH="$dst" bash "$here/setup-backend.sh" ;;
  esac
done
[ "$found" = 1 ] || echo "No repo worktrees under $root/krane, nothing to do."
