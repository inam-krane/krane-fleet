# Material stage fixes change the fields core already shows

Status: Accepted.

Core is maintenance only, yet the material stage work changes what core shows. Behind a
per-organization flag, core-api applies the submitted and approved dates derived from linked
submittals to the existing fields both apps read, instead of adding parallel
fields for web. Core's code doesn't change. We chose one truth over a clean split: with parallel
fields, the same material could show different dates in core and web, and the duplicate fields
would need merging when core retires. (Risk was part of this decision until Schedule Alerts took
it over; it is not changed by this work.) Everything new (stage, next milestone, date sources,
"Use linked records", "No submittal needed") is web-only.

## Considered Options

- **Additive fields read only by web.** Rejected. Two sets of dates for one material, and a fix
  kept from core's users.

## Consequences

The flag has to be checked in core-api's refresh, not only in web. Core users can't see where a
date came from or switch back to a derived date except by clearing it.
