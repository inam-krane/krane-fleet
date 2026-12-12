# Submittals

The submittal log lists a project's submittal packages by tab (Drafts, In review, Closed, Archived), lets a user search, filter and group, and opens a submittal in a quick view or on its record page, where the Requirements check starts or shows an AI review.

## Sub-features

- `sub-load` the log loads with the sidebar count.
- `sub-tabs` Drafts / In review / Closed / Archived switch with `?tab=`.
- `sub-search` "Search submittals" narrows rows.
- `sub-filter` Status select, Group by select, ball in court, spec section, source, deadline params.
- `sub-peek` row click opens the quick view at `?peek=<id>`.
- `sub-record` record page with sections Details, Description, Workflow, Materials, Activities.
- `sub-reqcheck` "Requirements check" section with "Review steps" and its start/continue button.
- `sub-off` a project without a submittal data connection shows "Submittals aren't turned on for this project."

## How to get to it (user POV)

- Sidebar "Submittals" under the project (count badge).
- A material's quick view or record page, "Submittals" section.
- Direct: `/home/projects/<projectId>/submittals`, record `/home/projects/<projectId>/submittals/<submittalId>`.

## Driving it with T3 preview

Preconditions:

- RISE Auburn for volume (240 submittals, sidebar shows the open count, 125 on Dec 12). Krane Submittal Review (dev) for ACC records with reviews.
- Not yet driven: strings below come from the code survey; confirm them on first run and fix this file.

- **Load.** Open `/home/projects/0b37150f-ee5c-452a-96b7-f97f1227e1bf/submittals?flags=consolidated-shell`; wait for the tab "In review" or text "Drafts". Count rows with `preview_evaluate` and compare with `select count(*) from core.submittal where project_id='0b37…' and deleted_at is null` split by status.
- **Tabs.** Click "Closed"; URL gains `tab=closed`.
- **Search.** Type `Rebar` into `input[aria-label="Search submittals"]`; rows narrow; 032000-3 "Building 200 A/B, 300 SOG and Tower Crane Footings Rebar Shop Drawings" is among them (Closed tab, Approved As Noted).
- **Quick view.** Click the row; URL gains `peek=`; panel shows number, title, status.
- **Record page.** Open the full page; an `h1` (the material record page shows the title; confirm here), headings "Details", "Description", "Workflow", "Materials", "Activities".
- **Requirements check.** On a Krane Submittal Review (dev) submittal ("Automatic Transfer Switches - Product Data", `2ad0674e-be16-4328-9729-1f016c58abaa`), section "Requirements check" shows one of "Start review", "Review and send", "Review the change", "View the response", "View what you sent".
- **Proof.** Screenshots of the log, quick view and record page; DB counts in checks.md.

## Gotchas

- RISE Auburn's submittals are SQL-seeded with source PROCORE and a placeholder connection with no token: anything that syncs or publishes will fail there. Use Krane Submittal Review (dev) for anything touching ACC.
- `core.submittal.title` is the name, not `name`.
- "Submittal" means the package here. AutoLog's submittal requirements are a different thing.
- The `submittal-review` flag gates the Requirements check; locally all non-shell flags read ON, so you can't see it off.
