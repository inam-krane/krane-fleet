---
name: babysit-pr
description: Monitor a pull request through review and CI. Use when the user asks to monitor, watch, or babysit a PR.
---

# Babysit PR

Reviews come from teammates and the Codex review bot. Codex is helpful, even if
it isn't always right, and it doesn't review every push.

## Three Codex rounds at most

Codex reviews again after every push you make for it, and can keep finding new
nits. Handle at most three rounds of Codex review: a round is reading its new
comments and pushing fixes for the real ones. After the third, stop asking for
more (no `@codex review`), answer what's left with a reply, and move on.

## Waiting

Never write your own watcher, polling loop, or `sleep` loop. Use one watcher
per PR: `watch_pull_request` in T3 Code, `pr-wait` everywhere else. Never run
both on the same PR. Every watcher on a GitHub account shares one rate limit.

### In T3 Code: `watch_pull_request`

Handle the existing checks and comments first. Then call
`watch_pull_request` and end your turn. T3 Code wakes you with a message when
a check fails, the required checks pass, someone comments or reviews, or the
branch conflicts.

- **Only the thread that owns the PR watches it.** If you are a delegated
  child task (a reviewer, a Sol round, any `delegate_task` child), never call
  `watch_pull_request`. The parent owns the PR. Do not watch PRs you are not
  working on.
- **A wake is news, not a merge decision.** Check the merge gate yourself.
- **Unwatch when you hand off.** A watched thread stays in Working and out of
  the user's inbox. When you stop (ready, blocked, or asking the user a question),
  call `unwatch_pull_request` first. A merge or close ends the watch on its
  own.
- **"Stopped watching, could not read it"** usually means GitHub's rate limit
  is used up. Run `gh api rate_limit --jq .resources.graphql` before you
  watch again. If `remaining` is near 0, wait for `reset` with one background
  command, then watch again. Never watch again in a tight loop.

### Everywhere else: `pr-wait`

Wait with `scripts/pr-wait` from this skill's directory (use its absolute
path).

```bash
pr-wait <pr> [--repo owner/name] [--until ready|green|any-change]
```

It prints one line per real event. It exits 0 when the `--until` condition is
met or the PR merges, 1 when it needs you (a required check failed, conflicts,
unresolved threads, PR closed), and 2 on bad input.

- `ready` (default): checks green, no unresolved threads, and the branch is not
  behind its base. Use this to babysit. It never waits for Codex.
- `green`: checks only.
- `any-change`: exit on the first event.

In Claude Code, run it with the Monitor tool (`timeout_ms: 3600000`), so each
line wakes you. Without a monitor, run it as one long command. It ends on its
own.

Start it again after you push, after you handle an exit 1, and after a resume.
It remembers what it already reported, so nothing that arrived in between is
lost. If it says another pid already watches the PR, do not start a second one.
Kill the old one only if its events do not reach you.

With either watcher: when an event needs no action, end your turn without a
message. Never post or say "still waiting".

## Shell

The shell may be zsh, which doesn't split an unquoted variable into words the way
bash does. Quote variables, and run a script with more than a line or two through
`bash`.

## GitHub rate limits

`gh pr create`, `gh pr view`, and `gh pr checks` use GraphQL. When GraphQL is
used up, the REST limit is separate and usually still has room. Use
`gh api repos/<owner>/<repo>/pulls/<n>` to read a PR, and
`gh api repos/<owner>/<repo>/commits/<sha>/check-runs` for checks.

## Reviews

Only act on checks and comments newer than the latest push. Verify every bot
finding against the source before changing code. Fix real findings and CI
failures, distinguish repository failures from infrastructure flakes, and reply
with a written reason when dismissing false positives.

Codex is advisory. Treat its findings like any other finding, but never wait
for it and never hold a merge for it.

If Codex leaves feedback you believe is not worth addressing, reply with a
written reason and resolve the comment. A teammate's comment is theirs to
resolve: reply, and leave it open.

Codex reviews a normal push on its own, but not a force-push (an amend, a
rebase, a stack sync), and it stops when its usage limit runs out. After a
force-push, comment `@codex review` only if the PR's own diff changed. A PR that
was only rebased has nothing new to review, and every review spends credits. If Codex says it hit its limit or
never reviews the head, tell the user once; don't wait for it.

CI can also post bot comments, such as a risk gate ("needs one human
approval") or a PR-Agent review that rewrites one comment after every push.
`pr-wait` reports each one when it's posted or rewritten. `watch_pull_request`
doesn't, so in T3 Code read them once after each push. The AI review is advice, like Codex.
"Needs one human approval" means a teammate has to approve before it can merge;
ready doesn't mean approved.

Screenshots and videos help as well, when you have a way to upload them.

Keep the PR at the size the user's goal needs. Review loops tend to grow a
PR one cheap-looking fix at a time. Fix real bugs in the intended case.
Decline the rest with a written reason, and list them as follow-ups:
unneeded tests, guards for edge cases that do not matter, extra integration
or compatibility, and small performance costs. Prefer the fix that deletes or
narrows code.

## Base branch and merging

Keep an eye on changes to `main` and rebase when needed. `pr-wait` reports when
new base commits touch this PR's files, and when the PR becomes BEHIND or DIRTY.
`watch_pull_request` reports conflicts only, so check for BEHIND yourself
before you call the PR ready.
If an overlapping PR makes this one obsolete, stop monitoring, report it to the
user, and ask before closing the PR unless closure was explicitly authorized.

If nothing has changed, stay quiet rather than posting filler comments. Stop
when `pr-wait` exits 0, or in T3 Code when the merge gate passes on the latest
head. When it's ready, in T3 Code, call `write_pull_request_guides` for the PR (or every PR in
the stack), so the guide covers the final state, review fixes included. If the work has a Linear ticket, post
the wrap-up comment then too, as the `file-pr` skill describes. Merge only when the user
explicitly requested it; otherwise report that the PR is ready. Right before a merge, run `git fetch` and
check the PR again. Never merge when it is BEHIND or DIRTY, or when base commits
that landed after the last green run touch this PR's files. Rebase, push, and
wait for green again.

## Stacked PRs

"Stacked PRs" here means GitHub's stacked pull requests feature: the `gh stack`
CLI extension and the stack shown on GitHub (https://gh.io/stacks). It is not
the old manual way of pointing each PR's base at the branch below it. The user
uses both; when you create or change a stack, use `gh stack`. If you're unsure
which kind a PR is in, `gh stack view` shows the stack, and the PR page shows it
on GitHub.

- Watch each PR in the stack on its own: one watcher per PR. Its base is the
  branch below it, so "behind" and "base moved" are measured against that.
- When a lower PR changes or merges, run `gh stack sync`. It rebases every
  branch above onto its updated parent and pushes them with
  `--force-with-lease`. Don't rebase stacked branches by hand.
- A sync force-pushes every branch above, so every watcher above wakes at once,
  and Codex reviews none of them on its own. Handle them bottom-up. Comment
  `@codex review` only on the PRs whose own diff changed, not on every PR the
  sync rebased.
- Merge bottom-up, only when the user asked. `gh stack merge <pr>` merges every
  PR up to that one in one all-or-nothing step. Never merge a PR whose base
  hasn't merged.
- If a PR was stacked the old way (its base is another branch, but `gh stack view`
  shows no stack), say so and ask before converting it with `gh stack link`.

