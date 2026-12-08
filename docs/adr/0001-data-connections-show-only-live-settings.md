# Data connections show only settings something still uses

Status: Proposed. Becomes Accepted once Prajwal confirms that no live project depends on what this
drops.

The Data connections page offered SharePoint, Egnyte, Viewpoint and Google Drive. It also offered
Pull files, Documents and File types on every connection. All of these fed the Dagster file jobs,
which were taken out of production on Dec 1, 2026. Since then they save settings that nothing
reads, so a person can turn on a switch and nothing happens. We decided the page shows only
settings that something still reads. Add no longer offers the file-only platforms. Existing
file-only connections show "Doesn't sync anymore", and the only thing you can do with them is
Remove. Pull files, Documents and File types are hidden.

## Considered Options

- **Keep them and label them "coming back".** Rejected. Nothing is planned to bring them back,
  and a switch that does nothing breaks our rule of never showing work that didn't happen.
- **Delete the columns and the data.** Rejected for now. Hiding is enough for the screen, and
  leaving the data alone keeps this easy to undo if file sync returns.

## Consequences

If file sync comes back, it comes back as a new design, not by showing these fields again.
`kai_chat_enabled` and the file settings stay in the database and in the API, unused.
