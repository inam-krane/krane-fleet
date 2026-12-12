# Material log

The procurement log lists a project's materials with stage, risk and dates, lets a user search, filter by risk, group and switch saved views, and opens any material in a quick view over the list or on its own record page.

## Sub-features

- `ml-load` the log loads with the project's material count.
- `ml-search` search narrows rows and updates the URL.
- `ml-risk` the Critical / At risk / Unknown buttons filter by risk.
- `ml-group` Group by changes grouping (default CSI division).
- `ml-views` saved views: All materials, Procurement, Fabrication risk, Weekly status.
- `ml-peek` clicking a row opens the quick view at `?peek=<materialId>`; Back closes it.
- `ml-record` "Open full page" opens the record page with Overview and Timeline tabs.
- `ml-org` the org-wide log at `/home/materials` across projects.

## How to get to it (user POV)

- Sidebar "Procurement log" under the project (count badge beside it).
- Sidebar saved views under it: "Procurement", "Fabrication risk", "Weekly status".
- Project switcher ("Switch project, current: …"), then Procurement log; a project opened from the projects list lands here.
- Direct: `/home/projects/<projectId>/materials`, record `/home/projects/<projectId>/materials/<materialId>`.
- From a submittal record's "Materials" section, or AutoLog after Add to project log.

## Driving it with T3 preview

Preconditions:

- RISE Auburn (`0b37150f-ee5c-452a-96b7-f97f1227e1bf`), doctor shows materials=643.
- Any Juneau user who can see the project; record who.

- **Load.** `preview_open` `http://wtN.lvh.me:8848/home/projects/0b37150f-ee5c-452a-96b7-f97f1227e1bf/materials?flags=consolidated-shell`, `preview_wait_for` text `643 materials` (60 s on a cold slot). Breadcrumb "RISE Auburn Student Housing > Materials"; sidebar "Procurement log 643".
- **Search.** `preview_act` type `Rebar` into `input[aria-label="Search materials"]`. `preview_wait_for` `urlIncludes: "search=Rebar"`. Header count reads `38 of 643`. DB: `select count(*) from core.material where project_id='0b37…' and deleted_at is null and description ilike '%rebar%'` = 38.
- **Quick view.** `preview_act` click `text=Tower Crane #2 Foundation Rebar`. URL gains `peek=7f1bf44d-d09d-4b5c-ba29-61fb6d7d77c8`; panel shows "032000-P01 > Materials", "Open full page", stage "Installation", sections "Submittals" (032000-3, Approved As Noted), "Deliveries" (RA1-D-1, Delivered), "Activity".
- **Record page.** Click `text=Open full page`. URL `/materials/7f1bf44d-…`; `h1` "Tower Crane #2 Foundation Rebar"; nav "Record sections" with links "Overview" and "Timeline" (`?tab=timeline`); headings "Milestones", "Submittals", "Deliveries", aside "Details".
- **Risk filter.** (Not yet run.) Clear search; click the button named `Critical 121`. Count changes to `121 of 643` (verify the number live; it moves with today's date).
- **Saved view.** (Not yet run.) Click sidebar link "Fabrication risk"; URL gains `view=fabrication-risk`; combobox "Saved view" shows that view.
- **Empty search.** (Not yet run; text from code.) Type `zzzz-no-match`; text "No materials match" appears.
- **Proof.** Screenshot after search, quick view, and record page; one video from load to record page; console from the final snapshot.

## Gotchas

- Proven Dec 12, 2026 as Olive Owner (Owner), read-only, via the default profile's existing session (super admin sign-in blocked, see README).
- `core.material.name` is empty for this data; the display name is `description`.
- The record page's "Required on site" shows "Not set" while the table shows "Unknown"; both mean no date.
- The quick view and record page are the "two homes" of a material; a field change must show in both and in the table.
- The table is wide (2188 px); columns past "CSI section" are off screen at 1280. Scroll the table container, not the page.
- Risk counts depend on today's date against the schedule; don't hard-code them in a proof, read them.
