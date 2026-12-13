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
--body-file body.md --attach ... --reviewer ...`. Open a draft only when the user asks, or when
proof is still missing; then tell them what's missing.

If `gh pr create` fails because the GraphQL rate limit is used up, open it through REST:
`gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@body.md`.

Don't post a follow-up comment unless it serves the user's request. Never merge.

## Reviewers

Request `beprajwal` and `kalindu-krane` on every PR. Add one or two people who last changed the
files this PR touches:

```bash
gh api "repos/<owner>/<repo>/commits?path=<file>&per_page=10" --jq '.[].author.login'
```

Skip the PR's author and bots. Never request `benyn`. Pass them with `--reviewer` on
`gh pr create`, or `gh pr edit --add-reviewer` on a PR that's already open.

## Stacked PRs

"Stacked PRs" here means GitHub's stacked pull requests feature: the `gh stack` CLI extension and
the stack shown on GitHub (https://gh.io/stacks). It is not the old manual way of pointing each PR's
base at the branch below it. The user uses both. When you create a stack, use `gh stack`.

- **Track the stack locally:** `gh stack init`, then `gh stack add <branch>` for each new piece.
  For branches that already exist, `gh stack init <bottom> <next> ... <top>`, in stack order. This
  is what lets `gh stack sync` work later.
- **Open the PRs with their real titles.** Write each title and description with `describe-pr`
  first. Then push and open them bottom to top, each based on the branch below it:
  `gh pr create --base <branch below> --head <branch> --title ... --body-file ... --attach ...
  --reviewer ...`. The bottom one's base is `main` or the feature branch.
- **Link them:** `gh stack link <pr> <pr> ...`, bottom to top, turns them into one stack on GitHub.
- **Not `gh stack submit --auto`.** It opens every PR with a generated title first, which fails the
  repo's PR title check, and fixing the titles after starts CI over on every PR.
- **More than one remote:** pass `--remote origin` to `gh stack` commands.
- **One piece per PR.** Each description covers only its own piece. GitHub shows the stack, so
  leave out a "Stacked on #..." line.
- **After a change to a lower branch:** `gh stack sync`, never a hand rebase.

## After it's open

1. **Rename the thread** (T3 Code only). Call `t3_thread_update` with `action: "rename"` and a
   title that says what the work did: `ENG-1234: <what changed>`. For a stack, the parent ticket
   and the work as a whole.
2. **Write the review guide** (T3 Code only), unless the user asked you to babysit the PR: then
   `babysit-pr` writes it once the PR is ready, so it covers the fixes made after review. Call
   `write_pull_request_guides` for the PR, or for every PR in the stack. It runs for a few
   minutes; don't wait for it.
3. **Leave a wrap-up comment on the Linear ticket,** if the work has one. For a stack, on the
   parent. See below. If the user asked you to babysit the PR, `babysit-pr` posts it once the PR
   is ready instead, so it describes the final state.
4. Give the user the PR link (or every link, bottom to top, for a stack), and say which of the
   steps above ran. Outside T3 Code, or when a tool is missing, say that step was skipped. If they
   asked you to watch the PR, or to get it ready, continue with the `babysit-pr` skill.

### The wrap-up comment

Write it for the person who picks up the next ticket, or who comes back in a few months to find
out what happened here. They have never seen this thread. The PR description says what the diff
does and the ticket says what was asked, so don't repeat either. Link them, and write only what
exists nowhere else:

- **Links:** the PR (or each PR in the stack), the spec if the work came from one, and the related
  tickets.
- **What it does now:** one or two sentences, in the words a user would use.
- **Changed from the ticket:** where the work went differently from what the ticket asked, and
  why. Leave it out if nothing changed.
- **Decided on the way:** choices made while building that a later reader would wonder about.
- **Next:** what's left, what the next ticket should know before it starts, and where to begin.

Plain words, short sentences, no jargon and no filler, written through the `unslop` skill. A line
that only restates the PR or the ticket comes out. The team reads Linear, so follow the Krane rule
on keeping my private setup out of team tools; the spec link is the one exception.
