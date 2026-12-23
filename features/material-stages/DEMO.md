# Material stages: UAT demo

For CS and product, about 10 minutes. Krane Demo org (UAT `ee915a84-6e23-4a6c-b66c-59e9f9b35a77`,
`material-stages` on) → Sycamore project, at https://app.uat.krane.tech/home.

## Before

- ENG-8001, ENG-8008 and ENG-8018 merged and released to UAT (check the UAT apps and core-api builds,
  not just main), and one hourly cache rebuild after the release (runs at :05 UTC).
- Browser: T3's preview. Open the URL, hand over for Inam to sign in, then take over.

## Rules (Inam, Dec 23)

- **Dry run first**, in the same session, to pick one example material per state. Report anything
  wrong found in the dry run before the live demo; don't paper over it.
- **Put every change back right after it**, on one chosen material: typed date → Use linked records;
  No submittal needed on → off. Note what was changed and restored.
- **Record the live demo** (preview recording) for people who can't attend.

## Flow

1. The problem in one line: HITT's 5 AM approved-but-not-ordered spreadsheet; Sycamore's overdue
   submittals behind "On Track".
2. Material log: Stage column and filter; group by stage with counts; Next milestone column sorted by
   due date, overdue first.
3. A material in Submittals: quick view chip; record with submitted/approved dates from linked
   submittals and their source.
4. An approved, not-ordered material: "Order by" in the log.
5. A delivered material: On site.
6. No submittal needed on a material with nothing linked: stage moves; put it back.
7. Typed date over a derived one, then Use linked records; put it back.
8. Export with Stage and Next milestone matching the screen.
9. What's next: Sourcing as three steps (ENG-8013), the order-date prompt (Q40), V1 agent proposing
   dates.

## After: narrated video

- Cut the live recording into the flow's steps; a short plain-words script per step for CS and
  product; voice per step; captions burned in (works muted); stitch with ffmpeg. Output an MP4 under
  `var/material-stages-demo/`; optionally a private artifact.
- Voice: a local tool (Piper, installed only in a scratch venv, nothing leaves the machine) unless
  Inam gets admin consent for ElevenLabs. Keep it internal: it shows UAT data.

## Dry-run picks

(fill in: material per state, with its number)
