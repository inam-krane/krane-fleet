# krane-fleet

My Krane-specific agent and local-dev setup. It sits on top of my personal fleet
(`~/personal/fleet`), whose `install.sh` links `skills/` and `hooks/` from here into Claude Code and Codex.

## Layout

| Folder | What it holds |
|---|---|
| `stack/` | The shared local stack: `up.sh` (Caddy + the main apps checkout on app.lvh.me), `sync-stack.sh` (keep the main checkouts current), `Caddyfile` (app host + worktree slots) |
| `worktrees/` | Scripts T3 project actions run per thread: `setup-apps.sh`, `setup-backend.sh`, `dev-server.sh` (wt1-wt3 slots), `backend.sh` (restart, logs, use, restore) |
| `skills/` | Krane's PR workflow: `file-pr` (open a PR or a `gh stack`), `describe-pr` (title and description), `babysit-pr` (watch review and CI; `scripts/pr-wait`) |
| `hooks/` | Claude Code hooks that only speak in Krane repos |
| `var/` | Runtime only, git-ignored: `logs/`, `slots/` |

## A normal day

1. Backends: `cd ~/work/krane/platform && make up`
2. Proxy and main checkout: `~/work/krane-fleet/stack/up.sh`
3. Keep main checkouts current: T3 platform action **Sync stack** (or **Sync stack (report)** first)
4. Work in T3 worktree threads. **Dev server** gives each worktree a slot: `wtN.lvh.me:8848` serves `/core` and `/home`.
5. Testing a backend change end to end: **Use this backend** in the kai-api or core-api thread, then **Restore main backend**.

## Ports

| Host | core (Next) | web (Vite) |
|---|---|---|
| app.lvh.me:8848 | 3000 | 5173 |
| wt1 / wt2 / wt3.lvh.me:8848 | 3011 / 3012 / 3013 | 5181 / 5182 / 5183 |

Local `.env` settings these depend on: iam and kai list wt1-wt3 in `ALLOWED_ORIGINS`; procurement's
`packages/api/.env` sets `ALLOWED_ORIGIN_REGEX=^http://wt[1-3]\.lvh\.me:8848$`.
