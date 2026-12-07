# Resources: Submittal Review

## Product

- [Submittal Review PRD](https://linear.app/krane-tech/document/submittal-review-prd-043ee0907064):
  the spec. Ben owns it. Read the comment threads too: they settle scope (RFI copy-only in v1,
  Division 01 in v1 for AutoLog projects, 5-minute poll is fine, product-panel edits go to the
  eval platform).
- [Worked examples](https://linear.app/krane-tech/document/submittal-review-worked-examples-efa3e8fb7422):
  hospital, data center and solar, each with the review summary, the issue table and the draft
  response. Best source for demo data and for what a good draft reads like.
- [Platform API parity](https://linear.app/krane-tech/document/platform-api-parity-80da4e363b81):
  Prajwal's write-up of what Procore and Autodesk let us read and write, and under whose name.
  Use it for anything about Send.
- [Linear project P-ENG-142](https://linear.app/krane-tech/project/submittal-review-5aeb754b3428):
  milestones (v1 Dec 4 on one ACC building project; v2 Feb 12; v3 Mar 12, both tentative) and
  every ticket.
- [Delivery plan artifact](https://claude.ai/artifact/WmuUPgCBRYHhT3GJ4UnjkK): v1 ACC private
  beta plan.
- [Vikas's submittal checklist](https://kraneworkspace.slack.com/archives/C0AG1FWR62F/p1791300303506489):
  per-section checklist forms from a real reviewer. Slack.
- Test plan and test cases: Google Docs, linked from the project.

## Related projects

- AutoLog: makes the submittal log and parses Division 01. Submittal Review consumes it.
- Submittals Overhaul: the full-screen detail view and provenance fields the PRD depends on.
- Document Intelligence, Requirements Extraction: the spec text with clause-level locations.
- AI Evaluation Platform: where product-panel corrections go; ENG-6750 is the eval set.
- Bid Evaluation, Contract Review: same dual-citation findings engine, other document pairs.

## People

- Ben: product, owns the PRD.
- Prajwal: architect. Platform API parity, intake, citations, finding memory.
- Pamoda: AI engineer. The review engine, the agent harness port (ENG-7443), permissions
  (ENG-7516).
- Matt: design lead.
- Inam: front end, and the kai-api routes the screen reads.

## Code today (Dec 6)

Almost everything lives on `feat/submittal-review` branches in apps, kai-api, platform and
core-api. No PR from them to `main` yet. On `main`: the platform tables and kai-api's Procore
and ACC write helpers.

- **PR #4774** (apps, Ben, closed unmerged): a core prototype on fixture JSON. Four sections
  (needs judgment, handled by default, not reviewed, no action needed), side-by-side panes, a
  fake Send. Reference only.
- **web, branch:** review page at `…submittals.$submittalId_.review.tsx` →
  `features/submittals/submittal-review-page.tsx` (list rail, item view, evidence panes,
  decision bar, draft response, J/K keys). "Requirements check" column and card in the list and
  record page (`requirements-check*.tsx`). Use for: what was tried, what QA found.
- **web, main:** submittals list and record page, behind `consolidated-shell`.
- **core, branch:** a twin review page and a full-page submittal detail view, both on the
  `submittal-review` flag; data-connection toggle and spec folder picker.
- **kai-api, branch:** `/api/v2/submittal-review` (`app/api/v2/submittal_review/router.py`):
  revisions, `/checks` for list status, `/runs/{id}` for the full review, decisions per comment
  and per run, send preview and send, SSE `/events`. Engine in
  `app/agents/v2/submittal_review/engine/`. Use for: what the screen can read and write.
- **platform:** `agent.submittal_review_run`, `_comment` (one issue), `_finding` (one
  observation), `_setting`; `corpus.submittal_review_operation` is the outbox for fetch and
  send. Enums in `constants/enums.ts:1944-2076`.
- **Gates:** PostHog flag `submittal-review` + `features.submittal_review.enabled` on the data
  connection + `REVIEW_INTAKE_ENABLED`. Permission today is AutoLog view, edit or publish.
