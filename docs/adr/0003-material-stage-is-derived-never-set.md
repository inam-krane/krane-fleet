# A material's stage is derived from its records, never set by hand

Status: Accepted.

A material's stage (Sourcing, Submittals, Delivery and, later, Fabrication, Installation, Closeout)
is computed from the records under it: its linked submittals, purchase orders, deliveries and the
dates people type. No screen offers a stage picker. People change the facts, and the stage
follows, including moving back when an approved submittal is reopened. Sourcing applies only to
materials in a procurement package; everything else starts at Submittals. This matches the
procurement package stage, which already "moves with the work itself," and keeps two people from
disagreeing about a stage the dates already settle.

## Considered Options

- **A stage people set by hand.** Rejected. It drifts from the dates the moment a submittal is
  reopened or a delivery is refused, and nobody notices.
- **A "bought by sub or by us" field, or a project setting, to decide whether Sourcing applies.**
  Rejected for the MVP. Package membership already says it, with nothing to type. A GC that buys
  directly without using Procurement gets no Sourcing stage; its PO status and ordered date still
  work.

## Consequences

Every stage needs an input before it can show. Fabrication, Installation and Closeout stay hidden
until something fills them: outreach and document evidence through the agent harness, confirmed by
a person.
