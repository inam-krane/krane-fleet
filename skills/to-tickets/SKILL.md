---
name: to-tickets
description: Break a spec, plan, or the current conversation into tracer-bullet tickets with blocking edges, published to Linear (team ENG) under one or more parent issues, each linking the private spec when there is one.
disable-model-invocation: true
---

# To Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

Tickets are public: the whole team reads them. Write them so they stand on their own, and follow
the Krane rule on keeping my private setup out of team tools. The one exception: when the tickets
come from a spec made by `to-spec`, every ticket links it, for the agent that picks it up. With no
spec, there's no link.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

### 2. Explore the codebase (optional)

If you have not already explored the code, do so to understand its current state. Ticket titles and descriptions should use the words in `~/work/krane-fleet/GLOSSARY.md`, and respect the ADRs in `~/work/krane-fleet/docs/adr/` for the area you're touching. Don't name either file in a ticket.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Quiz the user

Each ticket changes exactly one repo. Title it `<repo>: <outcome>`, with the repo as one of
`apps/web`, `apps/core`, `kai-api`, `core-api`, `platform`, `data-pipeline`, for example
`core-api: data connections return their synced submittal count`. Split apps by package, since a
bare "core" reads like core-api. Parent titles have no prefix, just the outcome.

Then group the tickets under parent issues:

1. **A single ticket:** no parent.
2. **2 to 6 tickets:** one parent holds them all.
3. **More than 6:** one parent per user-visible outcome ("Card shows the truth", "Edit settings
   without the wizard"), each holding 6 tickets or fewer.
4. **A slice that crosses repos** (a core-api change plus the web change that uses it) becomes its
   own parent, with one sub-ticket per repo, the backend one blocking the frontend one.

Blocking edges can cross parents.

Present the proposed breakdown as a numbered list, grouped by parent when there are several. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?
- When there are several parents: is the grouping right?

Iterate until the user approves the breakdown.

### 5. Publish the tickets to Linear

Publish the approved tickets in Linear, team ENG:

1. **Parent issue first,** one per group when there are several, none for a single ticket. Unless I name an existing parent, create it: a plain title for the
   work, and a short description that stands on its own (the problem, what we'll do, what's out
   of scope). If there's a spec, add it as a link attachment (`links`, title "Spec").
2. **One sub-issue per ticket,** in dependency order (blockers first), with `parentId` set to its
   parent. Set blocking edges natively with `blockedBy`, so each ticket references real
   identifiers. If there's a spec, add its link to each one too.
3. No labels, assignee, cycle or estimate unless I ask.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Don't change an existing parent issue's title or description.

<issue-template>

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not layer-by-layer implementation.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

</issue-template>

Avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
