# The material log loads every material once and works on them in the browser

Status: Accepted.

The biggest project in production has about 4,000 materials, and we design for 10,000. The
material log loads them all in one request, prefetched in the route loader. Sorting, filters,
grouping, lenses and selection all run in TanStack Table, the same way Linear feels instant. The
server stays the only source of truth. Edits are optimistic and undo themselves on failure, with
a message. Freshness comes in steps, each one only when the one before it isn't enough: refetch
on focus, then a push from core-api over the NATS events that already keep `material_cache`
current, then a "changed since" endpoint, and only then a sync engine. This goes against the
"page server reads" line in apps `AGENTS.md` on purpose, because at this size paging would make
every sort and filter wait on the network.

## Considered Options

- **Load in chunks and draw the first one.** Rejected. Sorts, filters and counts would be wrong
  until the last chunk arrived.
- **A sync engine now (Zero, Electric, PowerSync).** Rejected for now. Each needs logical
  replication on the shared production writer, plus a second copy of the permission rules, for a
  log that one request already fills.
- **TanStack DB.** Deferred. It's still a release candidate, and two open bugs hit us: an edit
  made during a refetch keeps a stale value, and rows survive a cache wipe, so they leak across
  sign-out.

## Consequences

The list endpoint has to serve 10,000 rows quickly, so the linked-submittals lookup gets cheaper
and the page cap goes up to 10,000. Benchmarks at 4,000 and 10,000 rows decide whether this
holds. If 10,000 misses the budget, we move to paged server reads. When two people edit the same
material, the last save wins, as in core. Two people editing one row at the same moment is rare
for today's customers, and catching it would need row versions on the server.
