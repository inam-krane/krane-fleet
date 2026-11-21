---
name: describe-pr
description: "Write a pull request title and description in plain words a reviewer can act on in a minute: why, what changed, how to see it working (before and after screenshots or video), and what it could break. Use whenever you open or edit a PR, run `gh pr create` or `gh pr edit`, write up a branch for review, or are asked to write, fix or shorten a PR description, in any repo, frontend or backend. If the repo has its own PR description skill, use that one instead, unless the file-pr skill or Inam asks for describe-pr."
---

# PR description

A reviewer should know in about a minute what changed, why, how to see it working and what it could
break. Write only what helps them approve, question or test. Plain words, short sentences.

## Title

Follow the repo's own rule if it has one (`AGENTS.md`, contributing guide, commit lint config).
Otherwise `type(TICKET-123): what changed, in plain words`. Say the outcome, not the mechanism. If the
title needs "and" to join two changes, it's probably two PRs.

> ❌ perf(server): negotiate permessage-deflate on the websocket
>
> ✅ perf(server): cut websocket frame size by 70% with compression

## Template

Keep the parts you need, in this order. The smallest PR is a ticket link, one sentence and the proof.
Use bold labels, not headings.

```markdown
[TICKET-123](link) · Stacked on #120 · Merge after api#88

<Why: the problem or the ask, in the words of the person who asked.>
<What: what a user or caller sees or can do after this PR.>

| Before | After |
| --- | --- |
| ![Before: <screen>](...) | ![After: <screen>](...) |

**Try it**
1. <Setup: environment, flag, account or seed data, migration to run.> Expect <state>.
2. <Action.> Expect <result>.

**Could break** <What outside the diff this touches, and the one fact that makes it safe.>

**Not in this PR** <Scope cut, deferred or changed from the ticket, with the follow-up. States you
didn't check, like "Not checked: Safari".>

**Review** `the/file/that/matters`. Skip <generated / moved / mechanical files>.
```

## Proof

Every PR that changes behavior shows it, as a screenshot or a video, before and after.

| Change | Proof |
| --- | --- |
| UI | The same screen with the same data and theme, on the base branch and on yours. Video for motion or a multi-step flow. |
| API or backend | The request and response, or the log line, before and after. |
| CLI, script, CI | The terminal output or the CI run that shows it working. |
| No behavior change (refactor, dependency bump, docs) | Say "no behavior change" and what shows it: the tests, typecheck or build that pass. |

Capture it with whatever the repo and session have. Get "before" by running the same steps on the
base branch in a temporary worktree. Attach images with `gh pr create --attach` if your gh has it,
or drag them into the description on GitHub. Never commit them.

A test that failed before and passes now supports the proof. It doesn't replace it.

## Try it and Could break

- **Try it** steps are what a reviewer, QA or product does in the running app or terminal. Run each
  one first. Each ends in what they should see. Step 1 covers setup.
- **Review** names the file that matters. When most of the diff is moved code, tell reviewers how to
  see it only moved, like `git diff --color-moved`.
- **Could break** looks past the diff: another repo that calls this, stored data, a feature flag, a
  wire format, a shared environment, deploy order, new load such as polling or extra requests. Name the one fact the change is safe because of,
  and check it by running something if you can. Say how to undo it if a revert isn't enough. Leave it
  out for a small change that a revert fully undoes.

## Leave out

- Anything the ticket or the diff already says. No summary that repeats the title, no walkthrough of
  the code.
- Review history, and links to chats or agent sessions.
- Problems with your own setup, like "no browser on this machine". Tell Inam instead. Gaps in the
  change itself go under **Not in this PR**.

Check the title, text and images for secrets and private details before you hand it back.

## Example

```markdown
[ENG-7320](https://linear.app/acme/issue/ENG-7320)

Checks in dropdown menus sat on the right, far from the label they mark. They now sit in a left
gutter beside the label.

| Before | After |
| --- | --- |
| ![Before: View menu](...) | ![After: View menu](...) |

**Try it**
1. Open Projects with `?flags=new-shell`, then View. Expect the check left of "Default".
2. Hover Columns. Expect each column's check on the left.

**Not in this PR** The mobile action sheet keeps its right-side checks (ENG-7321).

**Review** `components/ui/dropdown-menu.tsx`. `context-menu.tsx` mirrors it.
```
