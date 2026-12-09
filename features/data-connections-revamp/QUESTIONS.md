# Open questions: Data connections revamp

What the grilling left open. Grouped by who answers.

## Product

- **Where does the ACC hub binding live?** A Krane Integration connection needs the Krane
  organization bound to one ACC hub, either by an ACC account admin signing in or by Krane
  emailing the account admins to confirm. The binding belongs to the whole organization, but
  people first meet it while connecting a project. Our recommendation for v1 is to keep it inside
  the create flow: skip straight to picking a project when the org already has a hub, and run the
  sign-in or email path there when it doesn't. The alternative is a separate org settings page
  where admins can see and remove bindings. Blocks: the phase 2 ACC create flow and its Claude
  Design.
- **Which analytics events do we send?** Neither core nor web sends any PostHog event from this
  area today. Proposed: `data_connection_created` (platform, ACC type), `data_connection_removed`,
  `data_connection_reauthorized`, `data_connection_sync_retried`, `data_connection_setup_abandoned`
  (the step the person left at). No dashboards yet. Blocks: phase 2 build. Phase 1 sends nothing
  new.
- **Do we need an org-level view of every connection?** A list of all data connections across
  the organization's projects, to spot broken ones. Our recommendation is not now. Blocks:
  nothing in phase 1 or 2. It only decides whether a later phase exists.

## Prajwal

- **Does any live project still use the file-only platforms or Pull files?** The file jobs
  (Dagster) left production on Dec 1, so SharePoint, Egnyte, Viewpoint, Google Drive, Pull files,
  Documents and File types save settings nothing reads. We plan to stop offering them in Add, show
  existing file-only connections as "Doesn't sync anymore" with only Remove, and hide the file
  settings. Blocks: phase 1 page changes, and accepting ADR
  `0001-data-connections-show-only-live-settings`.
- **Which sync error codes are temporary?** Phase 1 shows "Retrying…" and keeps the pill
  Connected for errors that fix themselves (rate limit, outage, network), but only for codes web
  can already recognize. Which of the typed error codes in a connection's `sync_states` mean a
  temporary error, and are any of them also used for errors a person must fix? Blocks: the phase 1
  status words on the card.
