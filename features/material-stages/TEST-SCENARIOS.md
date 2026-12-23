# Material stages: test scenarios

The checks that prove material stages works end to end, in the app, with the `material-stages`
flag on for a test organization. One line each. Run them before turning the flag on for a customer,
and after any ticket in the list below lands. Mark the date and the result.

The automated tests live in each PR. These are the ones a person runs in the app.

## Setup

- A test project with a linked P6 schedule, the flag on for its organization, and one material of
  each kind below. Reuse them across runs.
- **Storefront**: bought by the sub (no procurement package), lead time 14 weeks, install Sep 14.
- **Entrance doors**: bought by the sub, lead 10 weeks, install Aug 2, sharing the storefront's shop
  drawings submittal.
- **Switchgear**: in a procurement package.
- **Stock part**: no submittal linked.
- A second organization with the flag off, with a copy of the storefront.

## Stage

| # | Do this | Expect | Ticket | Last run |
|---|---|---|---|---|
| S1 | Look at the storefront with no submittal linked | Submittals, "Link a submittal" | 7996, 8000 | |
| S2 | Link a submittal not yet sent | Submittals, "Submit by {date}" | 7996, 8000 | |
| S3 | Move it to In review (or sync it) | Submittals, "Approve by {date}" | 7995, 8000 | |
| S4 | Close it Approved | Delivery, "Order by {date}" | 7995, 7996, 8000 | |
| S5 | Close it Revise and resubmit instead | Back to Submittals | 7995, 7996 | |
| S6 | Set the ordered date | Delivery, "Needed on site {date}" | 7996, 8000 | |
| S7 | Receive it (delivery status Received, or a received date) | On site, "On site {date}" | 7996, 8000 | |
| S8 | Look at the switchgear before award or PO | Sourcing, "Order by {date}" | 7996, 8000 | |
| S9 | Award the switchgear (or issue its PO) | Moves on to Submittals | 7996 | |
| S10 | Mark the stock part No submittal needed, then unmark it | Leaves Submittals, then comes back | 7996, 7999 | |
| S11 | Add a material through AutoLog's Add to project log | Has a stage at once, no waiting | 7996 | |
| S12 | Set PO status Issued with no ordered date, submittals approved | Delivery, "Needed on site" (not "Order by") | 8016 | |
| S13 | Receive a material that has no PO status or ordered date | On site, not "Order by" | 8016 | |
| S14 | Receive a material whose submittal isn't approved | Stays in Submittals | 8016 | |

## Dates and sources

| # | Do this | Expect | Ticket | Last run |
|---|---|---|---|---|
| D1 | Approve every linked submittal of a material (Procore or ProjectSight) | Approved date filled, source "From N linked submittals" | 7995, 7997 | |
| D2 | Type an approved date over it | Typed date shows, source "Entered by {you}, {date}" | 7995, 7997 | |
| D3 | Use linked records | Derived date comes back | 7995, 7997 | |
| D4 | Void the only linked submittal | No derived dates, "Link a submittal" | 7995 | |
| D5 | Storefront and entrance doors share one submittal | Both show the same submit-by and approve-by as the Submittals page | 8000, 8012 | |
| D6 | Issue a PO in Procurement for the switchgear | Ordered date with source "From PO {number}" | 8008 | |
| D7 | ACC submittal: close Revise and resubmit, resend, approve | Approved date is the final approval, not the first close | 8007 | |

## Next milestone column

| # | Do this | Expect | Ticket | Last run |
|---|---|---|---|---|
| N1 | Sort the material log by Next milestone | Earliest due first, undated last | 8001 | |
| N2 | A material behind an overdue submittal | Its date marked overdue | 8000, 8001 | |
| N3 | Load a 4,000-material project with the flag on | Log as fast as with the flag off | 8012 | |
| N4 | Filter by stage, group by stage | Same materials as the stage chip says | 7998 | |

## Must not change

| # | Do this | Expect | Ticket | Last run |
|---|---|---|---|---|
| X1 | Open the storefront in the flag-off organization | Exactly as before: no stage, no new column, typed dates only | 7994 | |
| X2 | Open a material in core with the flag on | Same submitted and approved dates as web; no new controls | 7995 | |
| X3 | Sign in as a sub (no date-edit permission) | Sees stage, next milestone and sources; no edit controls | 7997, 7998, 7999 | |
| X4 | Turn the flag off for the test organization | Within an hour, back to typed dates only and today's stages | 7994 | |
| X5 | Risk column | Unchanged by this work (Schedule Alerts owns it) | all | |
