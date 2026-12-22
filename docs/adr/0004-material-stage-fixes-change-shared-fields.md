# Material stage fixes change the fields core already shows

Status: Accepted.

Core is maintenance only, yet the material stage work changes what core shows. Behind a
per-organization flag, core-api applies the new risk rule and the submitted and approved dates
derived from linked submittals to the existing fields both apps read, instead of adding parallel
fields for web. Core's code doesn't change. We chose one truth over a clean split: with parallel
fields, the same material could be Critical in core and On track in web, and the duplicate fields
would need merging when core retires. Everything new (stage, next milestone, date sources,
"Use linked records", "No submittal needed") is web-only.

## Considered Options

- **Additive fields read only by web.** Rejected. Two risk colors for one material, and a fix to
  a real bug (ordered items turning Critical) kept from core's users.

## Consequences

The flag has to be checked in core-api's refresh, not only in web. Core users can't see where a
date came from or switch back to a derived date except by clearing it.
