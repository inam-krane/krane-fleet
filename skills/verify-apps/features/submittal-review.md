# Submittal review

The review screen shows the AI's check of a submittal package against the spec: review items in a rail, findings that point back to the spec page and section, a decision per item, and a draft response the engineer edits and sends.

## Sub-features

- `rev-open` the screen opens from the submittal's Requirements check.
- `rev-items` nav "Review items" lists items; `?item=N` selects one.
- `rev-findings` findings per item, `?finding=N`, "Show" select (`view=findings|all`).
- `rev-revision` "Revision" select switches `?revision=`.
- `rev-decision` radio group "Current decision".
- `rev-sources` each finding links to its spec source (AI shows its work).
- `rev-package` package dialog with tabs "Submitted products" and "Coverage".
- `rev-draft` "Draft response" sheet, "Copy response", "Send to {target}" with a confirm dialog "Send to {target}?" and "Send".

## How to get to it (user POV)

- Submittal record page, "Requirements check" button ("Start review", "Review and send", …).
- Direct: `/home/projects/<projectId>/submittals/<submittalId>/review?rail=open`.
- Back: links "Back to the submittal" and "Submittals".

## Driving it with T3 preview

Preconditions:

- Krane Submittal Review (dev), `c5823fac-f1b9-41b3-b6c7-d07de107b857`. Submittals with a `ready` review run: `d322abae-8006-4788-8d19-e92e948b9b79` and `2ad0674e-be16-4328-9729-1f016c58abaa` ("Automatic Transfer Switches - Product Data"). Check `select submittal_id, status from agent.submittal_review_run where project_id='c5823fac-…' order by created_at desc`.
- A user with the review permission (Olive Owner or Eddie Engineer).
- Not yet driven: strings come from the code survey.

- **Open.** `/home/projects/c5823fac-f1b9-41b3-b6c7-d07de107b857/submittals/2ad0674e-be16-4328-9729-1f016c58abaa/review?flags=consolidated-shell`; wait for nav "Review items".
- **Item and finding.** Click the second item; URL `item=` changes; findings list updates.
- **Source.** Each finding shows its spec section/page; click one and confirm the PDF or source jumps to it.
- **Decision.** Read-only by default: only open the "Current decision" radio group and screenshot. Changing it writes; announce first and restore it after.
- **Draft response.** Open "Draft response"; "Copy response" is safe. Never press "Send to …": it publishes to ACC. Use the confirm dialog only to screenshot, then cancel.
- **Proof.** Screenshot items rail, a finding with its source, the draft sheet.

## Gotchas

- "Send to {target}" publishes to the real ACC project "Krane Submittal Review (dev)" in the shared Krane hub. Irreversible from here: never in a verification run unless Inam asks.
- New reviews need kai-api's `integrations-worker` and the `submittal-review` consumer; a review "in progress" can take minutes. Use existing `ready` runs.
- The core copy at `/core/projects/<id>/submittals/review/<id>` is the old stopgap screen; say which copy you verified.
- A `stale` run means the package changed after review; the screen should say so, not show old findings as current.
