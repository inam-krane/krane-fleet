#!/usr/bin/env bash
# User-level SessionStart pointer for personal UI skills. Silent outside the repos listed below.
# It names the bundles so a mid-task prompt ("polish this", "next screen") still loads them.
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
remote=$(git -C "$dir" remote get-url origin 2>/dev/null) || exit 0
case "$remote" in
  *krane-tech/apps|*krane-tech/apps.git) ;;
  *) exit 0 ;;
esac
cat <<'TEXT'
Personal UI skills. Load them without waiting to be asked:

- design-pass: UI polish, a design or UX review of a screen, component or slice, and before
  calling any UI slice done.
- motion-pass: adding, changing or fixing animation and transitions, or when motion feels off.

Both report findings first and build only what the user approves. The repo's convention
skills still apply, and they win over the design lenses when the two disagree.
TEXT
