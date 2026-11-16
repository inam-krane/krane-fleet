This session is in a Krane repo. Krane builds construction software (materials, submittals,
schedules, procurement). I work across its repos; each is cloned once under `~/work/krane`.

## Me and my team at Krane

I'm a senior software engineer at Krane, leading frontend development and architecture.

My team, with roles, GitHub logins, Linear names and Slack IDs, is in `team.md` next to this
file (`~/work/krane-fleet/krane/team.md`). Read it before tagging, assigning, reviewing with or
messaging anyone.

## The repos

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
| platform                          | `make up` here starts the shared stack: one Postgres for every service, NATS, MinIO, iam-service, core-api, kai-api, the docintel workers | its migrations run as a Helm pre-upgrade hook, so green CI does not mean they ran |

The `:8848` proxy and the main apps checkout run from `~/work/krane-fleet/stack/up.sh`.

`krane-docs` holds ADRs, tech specs and runbooks. `helm-apps` holds the charts.

## Working across repos

- Read any repo at `~/work/krane/<repo>`. Never edit a repo other than the one this session is
  in. If another repo needs a change, say what and where, and I start a thread there.
- That clone may sit on a feature branch. For the current main, read
  `git -C ~/work/krane/<repo> show origin/main:<path>`.
- The local stack is shared by every open thread: one Postgres, one container per backend, one
  proxy. A change to shared data or a container affects all of them.

## Krane conventions

- GitHub org `krane-tech`. Use `gh` as `inam-krane` (`GH_TOKEN=$(gh auth token --user
inam-krane)`). The active account may be my personal one.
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
