# Material stages: open questions

Grilled with Inam on Dec 22. Decision records: ADRs 0003, 0004 and 0005.

## Product

- **Q38 (Tyler): How are the Sourcing steps' due dates worked out?** ENG-8013 splits a package
  material's Sourcing next milestone into RFP issued by, Award by and PO issued by, from Vitalii's
  solicitation, award and PO records. Open: what goes in the backwards chain from Order by (a bid
  period and an evaluation time as project settings, defaults, or the solicitation's own response
  deadline), and whether the material follows the package's computed stage one to one. Blocks:
  ENG-8013, not the MVP.

- **Q40 (Tyler): Should Krane prompt for the order date when a PO is marked Issued?** Production
  (Metabase, Dec 23, 43 orgs, 30,849 materials): 2,774 of 2,815 Issued POs (98.5%) have no ordered
  date; 1,321 of 1,345 received materials (98%) were received by status alone, no delivered date. The stage doesn't need it (ENG-8016 counts
  Issued as ordered), but arrival estimates do (order date + lead time, ENG-6782). Proposal: when PO
  status switches to Issued, show the ordered date inline prefilled with today; never block the
  save; a quiet "Add the order date" hint on the record; let Procurement POs, supplier outreach and
  (V1) the agent fill it. Small follow-up, not MVP.

## Answered

- **Q1: Is the stage always derived, never set by hand?** Answered: yes. People edit the facts,
  never the stage. ADR 0003.
- **Q2: Do linked submittals fill the material's submitted and approved dates?** Answered: yes. A
  typed date overrides.
- **Q3: What stage does a new material start in?** Answered: computed on creation (AutoLog, import,
  by hand), no hardcoded default.
- **Q4: How does Krane know a material skips Sourcing?** Answered: Sourcing applies only to
  materials in a procurement package. ADR 0003.
- **Q5 (Product): Which stages does the MVP show?** Answered: only what Krane can fill: Sourcing,
  Submittals, Delivery, then On site. The rest come as they get inputs.
- **Q6 (Product): Where does stage show?** Answered: web only. Material log column and filter,
  chip on quick view and record. No new permission.
- **Q7: Does the MVP leave risk as it is?** Answered: no, then superseded (Dec 22, PRD round):
  risk is out of this work. Schedule Alerts Part 1 (ENG-6782, ENG-7446) already changes risk for
  ordered materials, with fuller rules.
- **Q8: Where does the AI come in?** Answered: MVP none. V1: outreach and document evidence
  propose milestone dates through the harness, a person confirms. V2: watch for slips.
- **Q9 (Product): Stage or next milestone first?** Answered: the column leads with the next
  milestone and its due date; stage groups and filters.
- **Q10: A material with no linked submittal?** Answered: stays in Submittals with next milestone
  "Link a submittal"; a PE can mark it No submittal needed, which moves it past Submittals.
- **Q11: When do linked submittals count?** Answered: all linked, voids ignored. Submitted when
  every one reached In review (date of the last). Approved when every one closed as Approved,
  Approved as noted or For record only (date of the last). Revise and resubmit or Rejected clears
  Approved. The spec picks the date columns.
- **Q12: Typed vs derived dates?** Answered: every milestone date shows its source; a typed date
  wins; "Use linked records" goes back. Same for ordered and delivered dates.
- **Q13 (Product): "Order by" for a sub-bought material?** Answered: after approval it goes to
  Delivery; next milestone "Order by …" until ordered, then "Needed on site …". Fabrication in V1.
- **Q14: Risk once ordered?** Superseded: risk is Schedule Alerts' (ENG-6782), not this work.
- **Q15: Who edits the inputs?** Answered: the existing material date-edit permission; hidden for
  roles without it.
- **Q16: Core changes?** Answered (revised during the spec): no core code changes, but core-api
  changes the meaning of fields core already shows (risk, submitted and approved dates), so both
  apps get the fixes. Everything new is web-only. ADR 0004.
- **Q17: Stage history in the MVP?** Answered: no. V1 adds stage moves to the material's activity.
- **Q24–Q27: Tests, inspections and "integration".** Answered: out of scope. Nothing about them is
  final (demo-only page on `matt/unified-prototype`, draft PRD, no backend). Fabrication's test
  milestones, any commissioning stage and the prototype's estimated lead-time split wait until
  that work lands; the stage model takes them then.
- **Q18: V1's agent.** Answered: reads outreach answers (adding "shipped?" and "production
  started?") and router-filed documents; proposes actual dates for ordered, fabrication started,
  shipped, on site, and expected on-site dates, each with its evidence; a person confirms. A
  supplier's outreach answer applies directly as a forecast. Proposals show on the material record
  with a count in the log. Fabrication shows in V1 with started and shipped only.
- **Q19: Installation and Closeout inputs.** Answered: V2 Installation from the linked P6
  activity's actual start and finish. V3 Closeout from linked closeout submittals closing; they
  never count toward the submittal gate.
- **Q20: Feature flag?** Answered: one PostHog flag for the whole MVP (stage, derived dates, risk
  change), per organization.
- **Q21 (Product): Tell customers first?** Answered: yes, Customer Success tells each
  organization before its flag turns on.
- **Q22 (Product): Success signals.** Answered: share of materials with derived submittal dates;
  stage filter and next-milestone sort use; override rate on derived dates.
- **Q23: Sync out to Procore or ACC?** Answered: no. Stages stay in Krane.
- **Q29 (PRD round): Next submittal deadline (ENG-6276, Anjana) vs our next milestone?** Answered:
  decide when we reach the column. If ENG-6276 has shipped, extend it into Next milestone, keeping
  its rules and the submittals' own dates. If not, build Next milestone from scratch, tell Anjana,
  and take ENG-6276 over.
- **Q30 (PRD round): Who owns this on the product side, and who asked?** Answered: Tyler Britt owns
  it. The request is Matt's ENG-6957 and Inam's ENG-7807 ("Stage comes back when core-api records
  real milestones").
- **Q31 (PRD round): Name Sycamore and HITT as the evidence?** Answered: yes, the PRD stays inside
  the team.
- **Q32 (PRD round): Who owns PO-before-submittal (PROD-395) now that Ben has left?** Answered:
  Tyler. Listed in the PRD as an open question for him; it doesn't block this work.
- **Q33 (build, Dec 23): How does turning the flag on or off reach existing rows, and what does a
  PostHog failure do?** Answered: each material cache row stores whether it was built with
  material-stages on. The hourly rebuild also rebuilds projects whose rows don't match the
  organization's current flag. A failed evaluation keeps each row's last mode, never flips to off,
  so stages don't flicker or record fake moves. Option chosen over a one-step rollout with no
  server-side flag, which would reverse Q20 and Q21.
- **Q34 (build, Dec 23): How is a received material stored, and what does web call it?**
  Answered: stored as `installation` (the six-stage model's stage for received, not yet
  installed; no migration, no new value). Web labels it "On site" in the MVP and switches to
  Installation in V2, when installing and installed milestones exist.
- **Q28/Q35 (build, Dec 23): Which submittal dates mark "submitted" and "approved"?** Answered:
  none of a tool's date columns decides it; reached comes from Krane's submittal status. Dates:
  interim (ENG-7995) `sent_date` and `resolved_on_at` (never before the sent date), no date when
  missing; target a submittal status history written by kai-api's sync on every Krane status
  change. Recording starts now, in parallel with the MVP. Procore and ProjectSight organizations get
  the flag first; ACC-heavy ones after the history ships. ADR 0005. data-pipeline is gone (Dagster
  removed in PLAT-433); kai-api is the only writer of submittal status.
- **Q36 (build, Dec 23): Sources for ordered, received and awarded dates?** Answered: not in
  ENG-7995 (it records sources for submitted and approved only, since the columns can't tell who set
  the others). Follow-up ENG-8008: each write path records its own source when it sets the date; no
  backfill by guessing.
- **Q37 (build, Dec 23): The next milestone's submittal slows the material list.** Answered: ENG-8000
  ships the read-time lookup behind the flag (10,000-material list +35–60%). ENG-8011 (platform:
  `material_cache.next_milestone_submittal_id` plus a CHECK on `next_milestone`) and ENG-8012
  (core-api: store it in the refresh, join on read) fix it, and both block the web column ENG-8001
  and any rollout. Closeout/warranty/O&M submittals are recognised by free-text type until Krane has
  a real submittal category.
- **Q39 (build, Dec 23): Show "No submittal needed" when submittals are already linked?** Answered:
  no. The switch shows only when the material has no counted (non-void) linked submittal, or when the
  mark is already on so it can be turned off. Risk still saying "No linked submittals" is fixed by
  Schedule Alerts' ENG-6783, not by this work.
- **Q41 (build, Dec 23): A received material whose submittals aren't approved?** Answered: stays in
  Submittals; the earliest missing step wins. "On site but never approved" is worth seeing.
- **Q29 follow-up (Dec 23):** ENG-6276 never shipped; Anjana reassigned it to Inam. ENG-8001 builds
  Next milestone from scratch with ENG-6276's rules for the submittal rows and closes ENG-6276 when it
  ships.
- **Q42 (build, Dec 23): Where do on-site materials sort in the Next milestone column?** Answered:
  last. Order: dated milestones earliest first, then undated, then on site. The export follow-up for
  Stage and Next milestone is ENG-8018.
