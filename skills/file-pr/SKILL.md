---
name: file-pr
description: "Open or update a pull request end to end: check the branch, write the title and description with describe-pr, attach screenshots, and open it, or a whole stack of them with GitHub's stacked PRs (gh stack). Use when asked to file, open, create, ship or put up a PR, to put a branch up for review, or to open a stack of PRs."
---

# File PR

Adapted from `file-pr` in github.com/t3dotgg/tstack (MIT).

## Before you open it

1. Check whether a PR for this branch already exists: `gh pr view --json url,state`. If it does,
   update that one instead of opening another.
2. Read the diff against the base (`origin/main`, the feature branch, or the branch below in a
   stack). Make sure it matches the goal and holds nothing unrelated. If it holds two changes, say
   so; it may be two PRs.
3. Commit what's left, following the repo's commit rule (its `AGENTS.md`, contributing guide or
   commit lint config). Don't skip hooks unless the user says so.
4. Push the branch.

## Title and description

Write both with the `describe-pr` skill. Take the screenshots or video it asks for before you open
the PR, so the proof is there when reviewers first look.

Attach images and video with `gh pr create --attach <file>` or `gh pr edit --attach <file>`. If an
`![alt](./path.png)` in the body names the same file, gh points it at the upload. Never commit
screenshots.

Before you submit, check the title, description and attachments for secrets and private details.

## Opening it

Open a real PR, not a draft, so CI and the review bots run on it: `gh pr create --title ...
--body-file body.md --attach ...`. Open a draft only when the user asks, or when proof is still
missing; then tell them what's missing.

If `gh pr create` fails because the GraphQL rate limit is used up, open it through REST:
`gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@body.md`.

Don't post a follow-up comment unless it serves the user's request. Never merge.

## Stacked PRs

"Stacked PRs" here means GitHub's stacked pull requests feature: the `gh stack` CLI extension and
the stack shown on GitHub (https://gh.io/stacks). It is not the old manual way of pointing each PR's
base at the branch below it. The user uses both. When you create a stack, use `gh stack`.

- **New stack:** `gh stack init`, then `gh stack add <branch>` for each piece, bottom to top.
- **Branches that already exist:** `gh stack init <bottom> <next> ... <top>`, in stack order.
- **Open the PRs:** `gh stack submit --auto --open`. Without a terminal it can't open its editor,
  so `--auto` gives each PR a generated title, and `--open` keeps them out of draft. Then set each
  PR's real title and description with `describe-pr` and `gh pr edit <n> --title ...
  --body-file ... --attach ...`, bottom to top.
- **One piece per PR.** Each description covers only its own piece. GitHub shows the stack, so
  leave out a "Stacked on #..." line.
- **PRs that already exist but aren't stacked:** `gh stack link <pr> <pr> ...`, bottom to top.
- **After a change to a lower branch:** `gh stack sync`, never a hand rebase.

## After it's open

Give the user the PR link (or every link, bottom to top, for a stack). If they asked you to watch
it, or to get it ready, continue with the `babysit-pr` skill.
