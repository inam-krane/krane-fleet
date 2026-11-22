#!/usr/bin/env bash
# SessionStart hook: adds my Krane instructions to sessions in krane-tech repos and in
# krane-fleet itself, the home repo I plan from. Silent everywhere else. Works in T3 worktrees
# too, because they share the origin remote.
#   krane/instructions.md            -> every krane-tech repo
#   projects/<repo>/instructions.md  -> that repo only, when the file exists
# Claude Code adds whatever a SessionStart hook prints to the session's context.
FLEET="$HOME/work/krane-fleet"
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
remote=$(git -C "$dir" remote get-url origin 2>/dev/null) || exit 0
case "$remote" in
  *[:/]krane-tech/*|*[:/]inam-krane/krane-fleet*) ;;
  *) exit 0 ;;
esac
repo="${remote##*/}"; repo="${repo%.git}"
echo "# My Krane instructions (from $FLEET/krane/instructions.md)"
echo
cat "$FLEET/krane/instructions.md"
if [ -f "$FLEET/projects/$repo/instructions.md" ]; then
  echo
  echo "# My instructions for $repo (from $FLEET/projects/$repo/instructions.md)"
  echo
  cat "$FLEET/projects/$repo/instructions.md"
fi
