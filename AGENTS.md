# krane-fleet

My personal Krane overlay on top of `~/personal/fleet`: my Krane agent instructions, Krane-only
hooks, and the scripts behind my local stack and my T3 Code project actions. The Krane team
does not use this repo.

## Commands

- `stack/sync-stack.sh --dry-run`: shows what syncing the main checkouts would do.
- `worktrees/dev-server.sh status`: lists which worktree holds which slot.
- `worktrees/backend.sh kai which` (or `core which`): shows which folder the shared backend
  container serves.
- `worktrees/report.py`: read-only table of every worktree under `~/work/krane` and here, grouped
  as safe to delete, needs a look, or in use. It changes nothing.
- `~/personal/fleet/install.sh`: shows what installing `hooks/` would link. Apply only when I
  say so.

## Things you would get wrong

- `AGENTS.md` (this file) is for working in this repo. `krane/instructions.md` and
  `projects/<repo>/instructions.md` are loaded by a SessionStart hook into sessions in Krane
  repos. Edit them as content, do not follow them here.
- `hooks/krane-context.sh` loads the Krane files into sessions. It is registered for Claude in
  `claude-hooks.json` and for Codex in `codex/hooks.json`. Codex skips a changed hook until I
  trust it again with `/hooks`, so tell me when you change the script or `codex/hooks.json`.
- T3 Code runs the scripts in `stack/` and `worktrees/` by path. Before moving or renaming one,
  list the T3 actions that call it. T3 stores each action twice in
  `~/.t3/userdata/settings.json` (`projectScriptOverrides` and
  `projectSettingsOverrides.<id>.defaultProjectScripts`), so a path change rewrites both, with
  T3 closed and the file backed up.
- The scripts in `stack/` and `worktrees/` run the stack I'm using right now. Testing a change
  to them can restart Caddy, `up.sh`, a slot server or a backend container, and every open
  thread loses it for a moment. Before such a test, say what will restart and wait for my OK.
- The agent shell is zsh, which does not split `$VAR` into words. Loop over lists in a bash
  script or `bash -c`.
- Scripts use plain `gh` and `gh auth token`, so the active gh account must be inam-krane. Never
  use `gh auth token --user ...`: on WSL it waits on the system keyring and times out. Check with
  `gh api user --jq .login`.

## Rules

- Never commit `.env*`, `var/` or `backups/`.

## Words

- main checkout: the clone at `~/work/krane/<repo>`, not the `main` branch.
- slot: wt1 to wt3, a worktree's own `wtN.lvh.me:8848` host (core on 301N, web on 518N).
- backend swap: "Use this backend" points the shared kai-api or core-api container at a
  worktree; "Restore main backend" points it back.
