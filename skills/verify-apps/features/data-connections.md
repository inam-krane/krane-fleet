# Data connections

Project settings list the project's links to Procore, Autodesk (shown as ACC) and Trimble ProjectSight, each as a card with its sync status and history, and let a permitted user add, set up, reauthorize or rename a connection.

## Sub-features

- `dc-list` page "Data connections" lists connection cards.
- `dc-status` card status "Synced", "Failed", "Waiting", "Retrying…", list "Syncs".
- `dc-menu` card menu "Edit setup", "Reauthorize", "Rename", "Finish setup".
- `dc-add` "Add connection" with providers "Procore", "ACC", "Trimble ProjectSight" (fields "Procore company ID", "Portfolio ID").
- `dc-review` the submittal review row on a card (`submittal-review` flag).
- `dc-empty` "No data connections yet"; "Data connections are off for this project".
- `dc-perm` hidden without `data-connections:view`.

## How to get to it (user POV)

- Project settings (gear "<Project> settings" beside the project switcher), then "Data connections" in the settings nav.
- Direct: `/home/projects/<projectId>/settings/integrations` (`?setup=<connectionId>` opens setup).

## Driving it with T3 preview

Preconditions:

- Danny Jones (`068413ce-8ac0-40e7-ad15-dce21e12c638`): "Danny Procore" and "Danny AutoDesk". Krane Submittal Review (dev): "ACC dev". RISE Auburn: "Procore (local seed, no sync)".
- Not flag-gated; permission `data-connections:view`. Not yet driven: strings from the code survey.

- **List.** Open `/home/projects/068413ce-8ac0-40e7-ad15-dce21e12c638/settings/integrations?flags=consolidated-shell`; wait for "Data connections"; two cards with those names. DB: `select data_source_name from core.data_source_location where project_id='068413ce-…' and deleted_at is null`.
- **Status.** Each card shows a status label and a "Syncs" list; compare with the latest sync row in the DB.
- **Menu.** Open a card's menu; screenshot the items; press Escape. Don't pick an item in a read-only run.
- **Permission.** As Vicky Viewonly the settings entry for data connections is hidden, not disabled (needs impersonation, blocked for now).
- **Proof.** Screenshot the list and an open menu.

## Gotchas

- Local Procore and ACC dev connections are free to flip and sync (Inam's OK), but a sync on "ACC dev" pulls from the real shared ACC project and a publish pushes to it. Pull is fine; never publish unless asked.
- Reauthorize sends you through Procore/Autodesk OAuth, which can't come back to a `wtN` host unless that host is registered; expect `?authorization=failed`.
- RISE Auburn's Procore connection has no token on purpose; "Failed" there is expected, not a bug.
- Anything crossing a connection is a contract with Procore/ACC: verify the synced record on the other side only when Inam asks.
