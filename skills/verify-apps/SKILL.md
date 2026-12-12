---
name: verify-apps
description: Run Krane's apps worktree (web at /home, core at /core) in its wtN.lvh.me:8848 slot, drive a feature in the browser the way a user does with the T3 Code preview tools, and save proof (screenshots, video, checks list) to ~/work/krane-fleet/var/verify/. Use before calling a web or core change done, when asked to verify, test in the browser, screenshot, or prove a change works, or for before/after shots of a visual change. Inam's local setup only; never mention it in PRs, commits or tickets.
---

# Verify apps

Prove a change in `~/work/krane/apps` (or a worktree of it) works in the real running app, against the real local backends and data. Private to Inam's machine: never name this skill, its scripts, slots or paths in anything the team reads. Evidence files are fine to attach to a PR; the paths are not.

Feature recipes live in [`features/`](features/README.md). Read the index, then the feature file, before you drive.

## The command

`verify` sits next to this file. Run it from inside the apps worktree you verify:

```bash
V=~/work/krane-fleet/skills/verify-apps/verify
$V doctor --project "RISE Auburn"     # is this slot worth driving? exit 1 = no
$V start                              # claim a slot (detached), wait for /home/ to answer
$V warm /home/projects/<id>/materials # first-request warm-up
$V evidence eng-1234                  # makes var/verify/eng-1234/ with checks.md, prints the path
$V before start eng-1234              # stop this slot, run origin/main in a temp worktree
$V before stop eng-1234               # remove that worktree, restart this branch's slot
$V rows VERIFY-eng-1234               # test rows still in the DB with that prefix
$V cleanup eng-1234 VERIFY-eng-1234   # stop what verify started, drop temp worktree, check test rows
```

It wraps `~/work/krane-fleet/worktrees/dev-server.sh`; it does not replace it.

## Hard rules

- **Never the main checkout.** `~/work/krane/apps` runs on `app.lvh.me:8848` from Inam's own stack. Never start, stop or `git switch` it. `verify` refuses to run there.
- **Never stop** `stack/up.sh`, Caddy, Docker or backend containers. If a backend is down, say so and stop; don't start it. `dev-server.sh start` may start Caddy when 8848 is down, and Caddy stays up after.
- **Never a raw port.** Always `http://wtN.lvh.me:8848`. Ports 518N/301N skip the proxy, so sign-in and API calls break and the result is wrong.
- **Never run** web's visual-diff suite or a whole e2e suite locally (memory). A single targeted Playwright spec is the most, and only for states local data can't produce.
- **Read-only by default.** If a check has to write, tell Inam what it will write before writing. Name every row `VERIFY-<id> …` and remove it through the app in cleanup.
- **Credentials.** `~/work/krane-fleet/.env.verify` (`VERIFY_EMAIL`, `VERIFY_PASSWORD`) holds the super admin. Don't rename them to `USERNAME`: in zsh that's a built-in that always holds the logged-in user. Source it in a shell, never `cat` it, never print it, never let it reach a screenshot, video, message, PR or tool argument you can avoid.

## Launch

1. `cd` into the worktree. `$V doctor --project "<project>"`. On a fresh worktree the slot FAILs are expected.
2. `$V start`. It runs `dev-server.sh start` under `setsid`, logs to `var/verify/.runs/<branch>.devserver.log`, and prints the slot URL. It is idempotent: if the worktree already holds a live slot it reuses it and records nothing, so cleanup will leave that slot running.
3. `$V doctor --project "<project>"` again. Ready means every line is `ok`. The first run takes up to 3 minutes because the core probe waits for Next's first compile. If only the core line fails and you verify web, you may go on; say so in checks.md.
4. `$V warm <route paths>`. Then the first browser load of a route still compiles chunks: wait up to 60 s for its heading (cold FCP ~7 s seen).

Slots are `wt1`-`wt3`; all busy means stop and tell Inam (`dev-server.sh status` lists holders). Missing `.env.local`, `.env.development.local` or `node_modules`: run `T3CODE_PROJECT_ROOT=~/work/krane/apps T3CODE_WORKTREE_PATH=$PWD ~/work/krane-fleet/worktrees/setup-apps.sh`.

## Doctor

`$V doctor [--project <name substring>]`, read-only, exit 1 on any FAIL. Checks: Caddy owns :8848; this worktree holds a slot whose process group is alive; the slot answers `/home/` (and serves Vite dev) and `/core`; core's `NEXT_PUBLIC_BASE_URL` matches the slot; `packages/web/.env.development.local` has `VITE_AUTH_ENABLED=true`; deps installed; iam, core-api, kai-api, procurement healthy through the proxy (and, if not, whether they are up on their direct port, which means a proxy problem); every platform migration file is applied in `public.migrations`; the project has data (materials, submittals, data connections, AutoLog runs, review runs). Run it first whenever anything looks off.

## Sign in and act as a role

The browser profile matters. The T3 preview's **default profile shares cookies with Inam's own browsing of `*.lvh.me`**: a sign-in or impersonation there replaces Inam's session on the main stack too. So:

- Read-only check as whoever is already signed in: the default profile is fine. Record that user in checks.md (account menu button: `"<Org>, <Name>, account menu"`).
- Anything that signs in, impersonates, or writes: open the tab with `profileId: "incognito"`.

Intended flow (incognito): open the slot URL, web redirects to `http://iam.lvh.me:8848/login?redirectUrl=…`, sign in as the super admin, go to IAM admin `http://iam.lvh.me:8848/admin/users`, open the user, press **Impersonate** (the "Impersonate user" row; IAM refuses admin targets), then navigate back to the slot URL yourself (IAM's own redirect goes to `app.lvh.me`, the main checkout). Core shows a banner "You are impersonating {name}…" with **End Impersonation**; web shows no banner, so confirm the name in the account menu. End it with core's **End Impersonation** or by closing the incognito tab.

**Status Dec 12, 2026: this flow is blocked.** See Gotchas in `features/README.md`. Until fixed, verify read-only as the default profile's user and write "not impersonated" in checks.md.

Local people (org Juneau Construction Company): Olive Owner, Manny Manager, Eddie Engineer, Suzy Superintendent, Vicky Viewonly (view only), sub foremen named by company (Airo Foreman, Concrete Foreman, …), Kone Rep and Tindall Rep (suppliers). For "can't do it" checks use Vicky Viewonly: hidden, not disabled, is the rule.

## Drive

Use the T3 Code preview tools. Load them with ToolSearch: `preview_open, preview_wait_for, preview_act, preview_snapshot, preview_evaluate, preview_recording_start, preview_recording_stop, preview_set_appearance, preview_resize, t3_preview_close`.

- `preview_open` with `reuseExistingTab: false`; keep the returned `tabId` and pass it to every call.
- Most features need `?flags=consolidated-shell` on the first URL. It is stored in localStorage after that; `?flags=` clears it. No other flag works this way; locally every other flag reads ON (`VITE_FEATURE_FLAGS_DEFAULT_ENABLED=true`), so you cannot verify a flag-off state through the URL.
- Wait on something a user sees: `preview_wait_for` with `text` and/or `urlIncludes`, never a fixed sleep.
- Act by role and name: `preview_act` with `selector: 'text=<visible text>'` or `input[aria-label="Search materials"]`, or `locator: 'aria-ref=<ref>'` from a fresh snapshot. The features use almost no `data-testid`.
- `preview_snapshot` without `includeImage` returns the accessibility tree, console and network, but is large (~20 KB). For a targeted read (a count, a URL, row texts) prefer `preview_evaluate`.
- Prove data against the DB as well as the screen: `psql -h localhost -p 8001 -U postgres -d krane` (password `postgres`, local only). Materials: `core.material` (`description` is the display name), submittals `core.submittal` (`title`), projects `core.project` (`project_name`).
- Window: leave the tab at the default 1280x800 unless the check is about size; before/after must use the same size.

## Evidence

`$V evidence <ticket or branch>` creates `~/work/krane-fleet/var/verify/<id>/checks.md`. Fill it in, and add:

- Screenshots of each action and its result: `preview_snapshot` with `save: true` returns `screenshotPath`; `cp` it into the folder with a numbered name (`01-search.png`). Look at each before you keep it, and make sure no credential or token is visible.
- One short video per interaction: `preview_recording_start` before the first action, `preview_recording_stop` after the result; `cp` the returned path in as `journey.mp4`.
- Dark mode when colors change: `preview_set_appearance` `dark`, shoot again with a `-dark` suffix, then set `system`.
- Console errors: the `consoleEntries` of a snapshot taken at the end; paste errors and warnings into checks.md, or write "None".
- Side effects: for a write, a second read (DB query or reload) that shows the stored value.

Proof standards: drive the real user path (no internal setters, no test-only endpoints, no `__TEST_AUTH_TOKEN`); capture the action and the result, not only the final screen; say which user and role; a skipped entry point is "not checked", never "checked another way". `var/verify/` is git-ignored and survives cleanup.

## Before and after (visual changes only)

1. Shoot "after" on the branch, note route and window size.
2. `$V before start <id>`: fetches `origin/main`, makes a detached worktree in `var/verify/.worktrees/<id>-main`, runs `setup-apps.sh` there (copies env files, `pnpm install`), stops this slot and starts main in a slot.
3. Re-run `$V warm`, open the same route at the same size in a fresh tab, shoot "before" (`before-*.png`).
4. `$V before stop <id>`: stops main, removes the temp worktree, restarts the branch slot.

Main runs in the same slot the branch had (`dev-server.sh start --slot wtN`), so before and after share a host and route. Not yet exercised end to end; watch memory (two installs, one Next compile).

## Cleanup

1. Remove any `VERIFY-<id>` rows through the app as the user who made them.
2. `t3_preview_close` every tab this run opened.
3. `$V cleanup <id> VERIFY-<id>`: stops main's temp slot and removes its worktree; stops the branch slot only if `verify start` started it; prunes worktrees; fails if test rows remain; prints the kept evidence folder.
4. Leave Caddy and everything else running.

After a failed attempt, still run cleanup before retrying.
