# Submittal Review, without the slop

Source: [Submittal Review PRD](https://linear.app/krane-tech/document/submittal-review-prd-043ee0907064)
(Ben, last edited Nov 16), plus its comment threads. Marks: **[vague]**, **[contradiction]**,
**[missing]**.

## What it is

Krane reads a sub's submittal package against the project's Contract Documents before the PE
opens it. The PE gets three things:

1. A short list of items that need their judgment.
2. A statement of what was checked and what wasn't.
3. A draft response they can send back to Procore or Autodesk.

The AI drafts. Only the PE decides and sends. Procore and Autodesk stay the system of record.

Procore and Autodesk already ship a reviewer agent. The PRD's bet is better output, a quieter
review, and ordering by what each submittal gates in Krane's procurement data.

## Users

| Who | What they do in it |
| --- | --- |
| PE (primary) | Works the log daily. Reviews, decides items, sends the response. |
| APM / PM | Reads the log and summaries. Gets escalations and routed procurement items. |
| Superintendent / MEP coordinator | Gets routed field items. Comments on them. |
| Sub | Gets a "you're missing X" note at submission (v3). Never uses Krane. |
| A/E or owner's engineer | Reads the GC's response in Procore or Autodesk. Never uses Krane. |

**[missing]** Permissions. Nothing says who can view a review, decide items or Send. Pamoda is
adding separate permissions in ENG-7516.

## The model (four axes, never one score)

- **Outcome** per check: Conforms, Deviation, Not provided, Conflict (the Contract Documents
  disagree with each other, so it drives an RFI), Not applicable.
- **Coverage**: Reviewed, or Not reviewed with a reason (unreadable page, ambiguous
  requirement, item match uncertain, needs field check, cited authority not in the basis).
  Not reviewed never counts as conforming.
- **Class**: the review action this finding alone would drive. Revise & Resubmit, Correct as
  noted, Note.
- **Urgency**: days to Submit By or Approve By, critical path, long-lead. From the existing date
  engine. No new date math.
- **Review action** (the PE's call, per submittal): Reviewed, Reviewed as Noted, Revise &
  Resubmit, Rejected. Wording set per customer.
- **Confidence**: never a number. A shaky finding says why ("value read from a scanned table").

**Autonomy** per check type: Observe (recorded, hidden), Suggest (shown as needing judgment),
Act (written into the draft without asking). Revise & Resubmit findings and Conflicts never
drop below Suggest. **In v1 every check is Observe or Suggest** (Ben's reply on the "evaluation
doc" thread, and the v1 milestone description).
So the "already in the draft" Act group in the sketches is empty in v1.

Principles that bind the UI: every finding cites both documents or it is Not reviewed; clean
looks clean; one problem shows once; a decided issue never comes back unless its evidence,
requirement or authority changed.

## Flows

1. **A submittal arrives.** A 5-minute poll picks up a new submittal or revision. Krane pulls
   every attachment, assembles the review basis (spec section with addenda applied, Division 01
   if the project went through AutoLog, drawing schedules for the named tags, the log entry,
   procurement context), splits the package into products, and runs. Target: ready 15 minutes
   after it reaches the platform. While running, show what's done and what's pending.
   Re-runs on a new revision or a changed basis. Decided issues stay decided.
2. **The submittal log.** v1: a review status on every row (Ready (n to correct), Needs
   judgment (n), Not reviewed (n), Running). v2: a sort by consequence with a one-line reason,
   and filters. The sort is opt-in. Nobody's default changes.
3. **Reviewing one submittal.** Review summary on top. Issue list beside the document, ordered
   by class then urgency. Conforming checks collapse to a count. Requirement and evidence side
   by side, each highlighted in its source. Sparse markers on the PDF. A submitted-product
   panel (manufacturer, model, options, key values, each with its page; editable, an edit goes
   to the AI eval platform as a correction). Per-issue actions, keyboard first: Include, Drop
   (wrong / not needed), Accept deviation, RFI (copy-only in v1), Route, Waive (reason
   required).
4. **Responding.** The draft is built from the issues: Revise & Resubmit items first, then
   Correct as noted, deviations called out, completeness gaps in one paragraph, a recommended
   review action. The PE picks the action. Send shows what it will post and where ball in court
   will move, then posts once, attributed to the PE, and reports exactly what landed.
5. **A resubmittal arrives.** v1: re-run with decisions carried. v2: open on what changed
   (pages, values old to new, added and removed documents), and check each prior comment as
   Resolved, Not resolved or Changed without mention.
6. **Shop drawings.** v1: viewer, markers, comments, route to the superintendent. v2: page-level
   change detection and consistency checks. Never geometry or clash review.
7. **Teaching it your way.** v1: project configuration (approved lists, owner standards,
   jurisdiction rule packs, review-action wording). v2: attention rules per check type and
   self-demotion. v3: customer skills.
8. **EPC checks.** v1: exact-model checks against the approved equipment list, design basis as
   an input. v3: computed checks shown with every input, and evidence checklists.
9. **Caught at submission (v3).** A completeness-only note to the sub through the platform,
   once per revision. Per project, default PE only.

How they connect: 1 feeds 2 and 3. 3 feeds 4. 4's decisions become memory that 1 and 5 read.
7 changes what 1 checks and how loudly 3 shows it. 6, 8 and 9 are variants of 1 and 3.

## Constraints that shape the front end

- Dense, keyboard-first text rows, not cards. Works on a 14" laptop and on dual monitors.
- No numeric confidence. No verdict words the stamp wouldn't use.
- Send never posts twice. If the submittal changed in the platform while the PE drafted, Send
  waits until the PE has seen the change. Whatever didn't land stays in Krane.
- Autodesk has no comment endpoint. The response goes in `responseComment` or as an attached
  PDF. Procore writes land on the PE's approver row.
- Must not break: submittal sync, the date engine, material readiness rollups, procurement gates.

## Rollout

| Release | Scope | Done when |
| --- | --- | --- |
| v1 (Dec 4, one ACC building project) | Intake and basis, re-runs with carried decisions, status on log rows, the review screen, draft and Send, shop-drawing viewer and routing, project configuration, EPC exact-model checks | PEs review and send from Krane without re-entering anything |
| v2 (Feb 12, tentative) | Ranked log and filters, RFIs and ASIs in the basis, ask-the-documents and margin notes, compliance summary, resubmittal changes view, shop-drawing change detection, attention rules | A resubmittal opens on what changed; the team tunes what interrupts them |
| v3 (Mar 12, tentative) | Submission check, customer skills, computed EPC checks, evidence checklists | Subs hear within minutes on opted-in projects |

## What's weak

- **[contradiction]** "Correct as noted" is a finding class and "Reviewed as Noted" is a review
  action. "Revise & Resubmit" is both. Two axes share words, so the screen has to show which
  one it means.
- **[contradiction]** The sketches show an "already in the draft" Act group, but v1 runs every
  check at Observe or Suggest. The v1 screen has no Act group.
- **[contradiction]** Include is the default for Suggest items, so a PE can send without opening
  one. The "judgment skipped" metric then counts exactly that as a failure.
- **[vague]** "Editing the draft records decisions." The draft is free text. How a reworded or
  merged paragraph maps back to its issue is not defined. Draft editing (ENG-7425) is in Backlog.
- **[vague]** The interrupt budget is "a handful", tuned later.
- **[vague]** Waive and Accept deviation overlap. Both need a reason and carry forward. The
  difference is only that Accept deviation is called out to the A/E.
- **[missing]** Route: to whom, through what? Krane has no notification channel named for the
  superintendent or MEP coordinator, and they may not be Krane users.
- **[missing]** A "couldn't review" state on the log row (the run failed, or no spec section to
  match). The PRD lists Running and Not reviewed only. Today's code has "couldn't review".
- **[missing]** A "sent" state on the row, and what the review screen looks like after Send.
- **[missing]** "basis changed after review" notifies the PE and the material owner. No
  notification system is named.
- **[missing]** The keymap. The PRD names actions, not keys.
- **[missing]** Empty, loading, error and no-access states, beyond "never a bare spinner".
- **Two names for one thing:** issue and finding. Autodesk, ACC and Forma. Review status (PRD)
  and Requirements check (current code and tickets).
