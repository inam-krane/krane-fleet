# Krane apps verification map

The maintained recipes for verifying what users do in Krane's web app (`/home`). Read this index, then the feature file. Each recipe drives the real app in a `wtN.lvh.me:8848` slot with the T3 Code preview tools, per `../SKILL.md`.

## Baseline preconditions

- `verify doctor --project "<project>"` is all `ok` for the worktree under test.
- The tab opened with `?flags=consolidated-shell` at least once (stored in localStorage). Without it, materials, submittals, the review screen and AutoLog show "Page not found" inside the shell.
- Signed in (see Sign in in `../SKILL.md`). Record the user and role.
- Local data, all in org Juneau Construction Company, time zone America/Chicago (west of UTC):

| Project | id | Has |
|---|---|---|
| RISE Auburn Student Housing | `0b37150f-ee5c-452a-96b7-f97f1227e1bf` | 643 materials, 240 submittals (Procore source, local seed, no sync), 1 placeholder Procore connection |
| Danny Jones Middle School Addition and Renovations | `068413ce-8ac0-40e7-ad15-dce21e12c638` | 2 data connections ("Danny Procore", "Danny AutoDesk"), 3 AutoLog runs in review |
| Krane Submittal Review (dev) | `c5823fac-f1b9-41b3-b6c7-d07de107b857` | 11 ACC submittals, "ACC dev" connection, review runs, 2 AutoLog runs in progress |

Counts change; trust `verify doctor --project` over this table.

## Driving conventions

- URLs are `http://wtN.lvh.me:8848/home/...`. Never the raw Vite port.
- Wait for visible text or a URL change, not a sleep. The first load of a route on a cold slot can take a minute.
- Act by visible text or accessible name. Quote names exactly as the feature file gives them.
- Prefer `preview_evaluate` for reading counts and row text; full snapshots are big.
- Confirm every count or value you claim against the DB (`../SKILL.md`, Drive).
- Writes: announce first, prefix `VERIFY-<id>`, remove in cleanup.

## Proof and skip reporting

- Screenshot the action and the result; one video per interaction.
- checks.md names the user, role, project, flags, and each step with what was seen.
- A step that couldn't run goes under "Not checked, and why", with the URL tried and the missing precondition.

## Gotchas that apply everywhere

- **IAM auth UI lives on disk, not in the image (fixed Dec 14, 2026).** The container mounts `~/work/krane/iam-service/web/dist`. "Auth UI assets missing" means that folder is stale: `cd ~/work/krane/iam-service/web && bun install --frozen-lockfile && bun run build` (an old root-owned `dist` needs `sudo rm -rf dist` first). An image rebuild does not fix it.
- **Signing in without exposing the login.** `.env.verify` now holds an email and works. Serve it once from a 127.0.0.1 helper with CORS for `http://iam.lvh.me:8848`, and have the incognito tab on `iam.lvh.me` fetch it and POST `/api/v1/auth/sign-in/email`, so the values never enter a message or tool argument.
- **Impersonation needs a fresh web token.** IAM's Impersonate switches its session, but web keeps the old user in the `krane-iam.access_token` cookie. In the incognito tab, expire that cookie (`Max-Age=0; path=/; domain=.lvh.me`) and reload; the account menu then names the impersonated user. Stop with `POST /api/v1/auth/admin/stop-impersonating` from an `iam.lvh.me/api/...` page (`/login` redirects a signed-in tab away).
- **Default profile = Inam's session.** Signing in or impersonating there swaps the `.lvh.me` cookies for every app Inam has open. Use `profileId: "incognito"` for anything but read-only checks.
- **Dates are in America/Chicago.** For a date bug, compare against the project time zone, not the laptop's (Asia/Colombo).
- **Two copies.** Materials, submittals, AutoLog, submittal review and data connections also exist in core (`/core/projects/<id>/...`). A bug fixed in one copy is usually in the other; say which copy you verified.

## Feature entry contract

Each file: an H1, one paragraph of user-visible behavior, then exactly `Sub-features`, `How to get to it (user POV)`, `Driving it with T3 preview`, `Gotchas`.

## Features

- [Material log](./material-log.md): procurement log table, search, risk filters, grouping, saved views, quick view, record page. **Proven Dec 12, 2026.**
- [Submittals](./submittals.md): submittal log tabs, search, quick view and record page, requirements check entry.
- [Submittal review](./submittal-review.md): the AI review screen, findings, decisions, draft response.
- [AutoLog](./autolog.md): run list, run review canvas, Mark ready / Reject, Add to project log.
- [Data connections](./data-connections.md): project settings, connection cards, sync status, setup menu.
