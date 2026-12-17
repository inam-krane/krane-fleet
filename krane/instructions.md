This session is in a Krane repo. Krane builds construction software (materials, submittals,
schedules, procurement). I work across its repos; each is cloned once under `~/work/krane`.

## Me and my team at Krane

I'm a senior software engineer at Krane, leading frontend development and architecture.

My team, with roles, GitHub logins, Linear names and Slack IDs, is in `team.md` next to this
file (`~/work/krane-fleet/krane/team.md`). Read it before tagging, assigning, reviewing with or
messaging anyone.

## The repos

Each repo lives at `~/work/krane/<repo>`. If one is missing, clone it from `krane-tech/<repo>`.
Before you change a repo, or decide how a change should work in it, read its rules file. In apps,
also read the `AGENTS.md` of each package on your path.

- **apps** (the frontend: `core` on Next.js, `web` on Vite): `~/work/krane/apps`. Rules:
  `AGENTS.md`, plus one per package.
- **core-api** (Go, the API behind core): `~/work/krane/core-api`. Rules: `AGENTS.md`.
- **kai-api** (Python, the AI side: AutoLog, submittal review, the agent):
  `~/work/krane/kai-api`. Rules: `AGENTS.md`.
- **iam-service** (Bun, sign-in and permissions): `~/work/krane/iam-service`. Rules: `AGENTS.md`.
- **procurement** (Python, the API behind web's procurement): `~/work/krane/procurement`. Rules:
  `CLAUDE.md`; it has no `AGENTS.md`.
- **data-pipeline** (Dagster, the integration jobs): `~/work/krane/data-pipeline`. Rules:
  `AGENTS.md`.
- **platform** (the shared local stack and the database migrations): `~/work/krane/platform`.
  Rules: `AGENTS.md`.
- **krane-docs** (ADRs, tech specs, runbooks; the remote is `krane-tech/docs`):
  `~/work/krane/krane-docs`. Rules: `AGENTS.md`.
- **helm-apps** (the deploy charts): `~/work/krane/helm-apps`. No rules file.

The team's map of what each repo does and its stack is
`~/work/krane/krane-docs/platform/repository-overview.md`. Read it before working across repos.
It dates from July 2026, so trust the code where they disagree. The facts it lacks:

| Repo                              | Runs locally as                                                                                                                           | Deploys through                                                                   |
| --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| apps (`core` Next.js, `web` Vite) | `app.lvh.me:8848` (`/core`, `/home`), or a worktree slot `wtN.lvh.me:8848`                                                                | SST on AWS: PR previews `pr-<n>`, `uat`, `production`                             |
| core-api (Go)                     | `core.lvh.me:8848`, container `core-api-api-1`                                                                                            | Helm chart in `helm-apps`, synced by Argo CD                                      |
| kai-api (Python)                  | `kai.lvh.me:8848`, container `kai-api`                                                                                                    | Helm chart in `helm-apps`, synced by Argo CD                                      |
| iam-service (Bun)                 | `iam.lvh.me:8848`                                                                                                                         | Helm chart in `helm-apps`, synced by Argo CD                                      |
| procurement (Python API)          | `proc.lvh.me:8848`, only after `make up-procurement` in platform                                                                          | Helm chart in `helm-apps`, synced by Argo CD                                      |
| data-pipeline (Dagster)           | only on demand: `make up-integrations` in platform                                                                                        | `helm-apps/data-pipeline`                                                         |
| platform                          | `make up` here starts the shared stack: one Postgres for every service, NATS, MinIO, iam-service, core-api, kai-api, the docintel workers. I run `make up-db up-events up-storage up-core-services` instead: docintel is switched off in every environment and nothing needs it | its migrations run as a Helm pre-upgrade hook, so green CI does not mean they ran |

The `:8848` proxy and the main apps checkout run from `~/work/krane-fleet/stack/up.sh`.

## Working across repos

- **In a repo's own thread**, change only that repo. If another repo needs a change, say what and
  where, and I start a thread there.
- **In a krane-fleet thread**, the home repo, plan across every repo, and change only the repos
  the thread was given. Each one has its own worktree, branch and PR.
- A clone may sit on a feature branch. For the current main, read
  `git -C ~/work/krane/<repo> show origin/main:<path>`.
- My glossary and ADRs are private, at the krane-fleet root: `GLOSSARY.md` and `docs/adr/`.
  Never create a `GLOSSARY.md` or `docs/adr/` inside a Krane repo. The team's ADRs are a
  separate set, in `krane-docs/adr/`.
- Learning a Krane topic with `/teach` (how the work runs in real life, materials vs
  procurement): the workspace is `~/work/krane-fleet/learn/<topic>/`, and its glossary is the
  krane-fleet `GLOSSARY.md`, not a new one per topic.
- Never mention my private setup in anything the team sees: PRs, commits, Linear tickets and
  comments, Slack, code comments, and docs in team repos. That covers my skills, fleet and
  krane-fleet, the glossary, ADRs, local scripts and slots, and any path under `~/work/krane-fleet`
  or `~/personal`. Write as if they don't exist. The one exception: tickets made from my private
  spec in Linear, and my wrap-up comments on them, link it, for whoever picks up the work.
- The local stack is shared by every open thread: one Postgres, one container per backend, one
  proxy. A change to shared data or a container affects all of them.

## Local tools

These scripts are what my T3 buttons run. Run them yourself; you don't need the buttons. Each one
works from inside the checkout or worktree it acts on.

**Safe, they touch only your own thread:**

- `~/work/krane-fleet/worktrees/dev-server.sh start`: claims a free slot (wt1 to wt3) and runs
  your apps worktree's core and web on `wtN.lvh.me:8848`. It runs in the foreground, so start it
  as a background command. If the proxy on 8848 is down, it starts it first; leave the proxy
  running. `dev-server.sh stop` frees the slot when you're done. `dev-server.sh status` lists
  who holds which slot.
- Screenshots and previews only from your slot URL, `wtN.lvh.me:8848`. Never fall back to the raw
  Vite or Next port (518N, 301N): without the proxy, sign-in and API calls break and the
  screenshots are wrong. If the slot URL fails, stop and tell me.
- `~/work/krane-fleet/worktrees/backend.sh <kai|core> which`: says which folder the shared
  kai-api or core-api container serves.
- `~/work/krane-fleet/worktrees/backend.sh <kai|core> logs`: follows that container's logs.
- `~/work/krane-fleet/stack/sync-stack.sh --dry-run`: reports what syncing the main checkouts
  would change. It only fetches.
- `~/work/krane-fleet/worktrees/setup-apps.sh`, `setup-backend.sh`, `setup-home.sh`: set up a new
  worktree's local files and dependencies. T3 runs them when it makes a worktree. If a worktree is
  missing its `.env` or `node_modules`, run `setup-home.sh <thread folder>` for a home thread, or
  the repo's script with `T3CODE_PROJECT_ROOT=<main checkout>` and
  `T3CODE_WORKTREE_PATH=<worktree>` set.

**Shared, they change things every thread uses. Ask me first, every time:**

- `backend.sh <kai|core> use`: points the shared container at your worktree's code, so every
  frontend talks to it. `backend.sh <kai|core> restore` points it back at the main checkout.
- `backend.sh <kai|core> restart`: restarts the shared container.
- `stack/sync-stack.sh`: fast-forwards the main checkouts and runs what the changes need
  (migrations, image rebuilds, `pnpm install`).
- `stack/up.sh` (the main apps checkout) and `make up` in platform (the backends). If they're
  down, tell me instead of starting or restarting them. The proxy is the one exception:
  `dev-server.sh start` brings it up on its own.

## Krane conventions

- GitHub org `krane-tech`. Use plain `gh`; its active account is `inam-krane`. Check with
  `gh api user --jq .login`, and if it says anything else, run `gh auth switch --user inam-krane`.
  Never `gh auth token --user ...` or `gh auth status`: on WSL both stall on the system keyring.
- Tickets are in Linear (`ENG-`, `PLAT-` and other team keys). My branches are
  `inam/eng-<id>`, with a suffix for a second branch on the same ticket.
- Commit messages and PR titles are one conventional-commit line with the ticket:
  `feat(ENG-1234): add the submittal filter`. No body, no Co-Authored-By.
- Work branches from main. Releases go main, then UAT, then production.

## Krane blast radius

- Production and UAT (`*.uat.krane.tech`) are shared with customers and the team. E2E runs
  against UAT write real test data there.
- PostHog feature flags change what live users see.
- In Linear, never rewrite someone else's ticket. Put asks in a comment and @-mention them.
- Don't stop `up.sh`, Caddy or the backend containers. Other threads are using them.
