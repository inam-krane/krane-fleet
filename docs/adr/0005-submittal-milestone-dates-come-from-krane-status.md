# A material's submittal milestones come from Krane's submittal status and its own status history

Status: Accepted.

Whether a material's submittals are submitted or approved is read only from Krane's own submittal
status (bucket and outcome), which every connected tool is already mapped to through its data
connection. When it happened comes from a status history Krane records itself: kai-api's submittal
sync writes a dated row every time a submittal's Krane status changes, using the tool's own date
when it gives one and the time it noticed otherwise. Each tool names and fills its date columns
differently (Procore's `returned_date` is the first approver's return, ACC never sets it,
ProjectSight has its own), so any rule that picks a tool's column breaks for some tool, today or
the next one we add. Until the history exists, the dates come from `sent_date` and the sync's
"resolved on" date.

## Considered Options

- **Pick a date column per tool in core-api.** Rejected: every new tool needs core-api changes, and
  the columns already mean different things.
- **Use "resolved on" alone.** Kept only as the interim and the fallback: it is written once, at the
  first close, so a submittal reopened and later approved keeps its first close date.

## Consequences

History starts on the day recording ships; older changes fall back to the interim dates. Material
stages roll out to Procore and ProjectSight organizations first, and to ACC-heavy ones after the
history ships. The same history later feeds the material's stage history.
