# AutoLog

AutoLog reads uploaded specs and drawings and proposes material and submittal log rows; the engineer reviews each row on a canvas, marks it ready or rejects it, and adds ready rows to the project log.

## Sub-features

- `al-home` home screen: hidden h1 "Build your material and submittal logs", card "New run" with "Specifications" and "Drawings" upload slots, "History".
- `al-runs` run list linking to each run.
- `al-agent` agent screen for a run in progress (`/autolog/agent?thread=<id>`).
- `al-canvas` review canvas, region "Autolog canvas", tabs "Materials {n}, {k} to review" / "Submittals …", sections "Needs attention", "In progress", "Done".
- `al-row` row actions "Mark ready", "Mark not ready", "Reject", "Restore to review".
- `al-bulk` bulk bar "Bulk actions", "Clear selection".
- `al-add` "Add to project log" / "Add {n} to project log" (code calls it promote; never on screen).
- `al-export` export menu (`autolog-run-export` flag).

## How to get to it (user POV)

- Sidebar "Autolog" under the project.
- Direct: `/home/projects/<projectId>/autolog`, run review `/home/projects/<projectId>/autolog/review?run=<runId>`.

## Driving it with T3 preview

Preconditions:

- Danny Jones (`068413ce-8ac0-40e7-ad15-dce21e12c638`): 3 runs `in_review` (`485d3c5f-91f1-4788-b8b6-356994ab93fd`, `6ca8ad86-513a-4f04-9dd1-aafe25cbe6a7`, `8abd9df3-59d6-47bc-bb22-f3bca126db99`). Check `select autolog_run_id, status from agent.autolog_run where project_id='068413ce-…'`.
- kai-api healthy (doctor). Not yet driven: strings come from the code survey.

- **Home.** Open `/home/projects/068413ce-8ac0-40e7-ad15-dce21e12c638/autolog?flags=consolidated-shell`; wait for "New run"; the run list shows the 3 runs.
- **Canvas.** Open a run; wait for region "Autolog canvas"; read tab names (counts) with `preview_evaluate`.
- **Row actions (writes).** Mark ready / Reject change the run in kai-api. Announce first, act on one row, screenshot, then undo with "Mark not ready" / "Restore to review" and confirm the counts return.
- **Add to project log (writes, hard to undo).** Creates materials or submittals in the project log. Only when the change under test is this step and Inam agreed; afterwards delete the created rows in the procurement log and confirm with `verify rows` / a DB count.
- **New run (writes, slow, costs model calls).** Uploads documents and starts extraction ("Starting extraction"). Only on request.
- **Proof.** Screenshot home, canvas, the row before and after the action; video of the action.

## Gotchas

- RISE Auburn has no AutoLog runs; don't use it for AutoLog.
- "Rejected" shows on screen; the wire value is `excluded`. "Use section level" is `tracked` in code.
- `materials-review-autolog` switches review into a dialog; locally all non-shell flags read ON, so you see the dialog variant.
- The core copy lives at `/core/projects/<id>/autolog`; both copies exist.
- Runs `in_progress` in Krane Submittal Review (dev) may never finish locally if docintel workers are idle; use Danny Jones' `in_review` runs.
