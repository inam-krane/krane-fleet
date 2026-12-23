# Krane

Krane helps construction teams track the materials, submittals, deliveries and schedules on their
projects, and buy the equipment that goes into them.

## Language

### The construction world

**A/E**:
The architect or engineer of record: the design team that writes the **spec**, draws the
**drawings** and gives the final stamp on a **submittal package**.
_Avoid_: Designer, consultant

**GC**:
The general contractor: hired by the owner to build the project, it hires **subs** and buys from
suppliers. Its project engineer (PE) is Krane's main user.
_Avoid_: Contractor (alone), builder

**Sub**:
A subcontractor hired by the **GC** for one trade, like glazing or electrical. It prepares the
**submittal package** and installs the material.
_Avoid_: Trade partner, vendor

**Spec**:
The written half of a project's design, organized into **spec sections**: what quality, which
products, how to install them and what to send for approval. Bound in the project manual.
_Avoid_: Specification document, project manual (that's the binder around it)

**Spec section**:
One numbered part of the **spec** covering one kind of work, like `08 41 13` for storefronts, with
three parts: General, Products, Execution.
_Avoid_: Spec page, chapter

**Drawings**:
The picture half of a project's design: sheets by discipline (`A`, `S`, `M`, `E`, `P`) showing
where things go, how big and how they meet.
_Avoid_: Plans (a plan is one kind of view), blueprints

**Submittal package**:
The documents a **sub** sends to prove what it will install: shop drawings, product data and
samples. Not part of the contract. A **submittal requirement** asks for it.
_Avoid_: Submission, submittal (alone, when it's ambiguous)

**Submittal requirement**:
A line in a **spec section** asking for a **submittal package**, which AutoLog turns into a
submittal log row.
_Avoid_: Submittal item, required submittal

**Action submittal**:
A **submittal package** the **A/E** must review and stamp, like shop drawings, product data or
samples. The material can't be **released** until it's approved.
_Avoid_: Approval submittal, required submittal

**Informational submittal**:
A **submittal package** kept on file without a stamp, like a certificate or a test report. It can
still be rejected.
_Avoid_: For-record submittal, info submittal

**Closeout submittal**:
A **submittal package** handed over at the end of the job, like maintenance data or a warranty.
Krane leaves it unlinked from materials, because no order waits on it.
_Avoid_: O&M submittal (that's one kind)

**Packaging**:
How many **submittal requirements** a **sub** bundles into one **submittal package**.
_Avoid_: Grouping (that's **material granularity**), bundling

**Material granularity**:
Whether one kind of item gets one material row per unit or one per type. Per unit when units
arrive on different dates.
_Avoid_: Grouping, line-item level

**OFCI**:
Owner-furnished, contractor-installed: the owner buys the item and the contractor installs it.
Tracked as a material, but the **GC** files no **submittal package** for it.
_Avoid_: OFE, owner-provided (on screen)

**Buyout**:
The stretch after the owner signs with the **GC** in which the GC hires its **subs** and places
purchase orders.
_Avoid_: Procurement (wider), award

**Release**:
Telling the maker to start making an approved material. It waits on the **submittal package**
being approved, and starts the **lead time**.
_Avoid_: Order (a purchase order can exist before release)

**Lead time**:
The time from placing an order to its delivery on site. A long-lead item is one whose lead time
can push the schedule.
_Avoid_: Delivery time, turnaround

**Substantial completion**:
The point where the building is done enough for the owner to use, with only **punch list** items
left. Closeout paperwork and most warranties run from it.
_Avoid_: Handover, completion (alone; final completion is later)

**Punch list**:
The list of items to fix or finish before the project is turned over.
_Avoid_: Snag list, deficiency list

**Attic stock**:
Spare parts and extra material (tiles, ceiling panels, filters) left with the owner at closeout.
_Avoid_: Maintenance materials (the spec's term; fine to read, not to say)

**FAT**:
Factory acceptance test: big equipment tested at the factory before it ships. Krane's
`tests_complete` milestone in **fabrication**.
_Avoid_: Inspection, QA

### Data connections

**Data connection**:
A link between one Krane project and one project on a **platform**. A Krane project can have
several. The settings page that lists them is also called Data connections.
_Avoid_: Integration, data source, data source location, connector

**Platform**:
The outside tool a **data connection** links to: Procore, ACC, ProjectSight, Primavera Cloud or
CMiC. On screen, Autodesk Construction Cloud is always "ACC".
_Avoid_: Provider (on screen), source, Autodesk (on screen)

**ACC sign-in connection**:
An ACC **data connection** that works through one person's Autodesk sign-in, and needs
**reauthorization** when that sign-in expires. On screen: "Connected as {person}".
_Avoid_: 3-legged connection, user connection

**Krane Integration connection**:
An ACC **data connection** that works through Krane's own service account in the customer's
ACC hub, so nobody has to stay signed in. On screen: "Connected through Krane Integration".
_Avoid_: System-wide connection, robot, SSA (on screen)

**Personal connection**:
One person's own sign-in to a **platform**, used to act as that person (sending a review
response on ACC). It belongs to the person, not the project, and is not a **data connection**.
_Avoid_: User connection, connected account (as a term)

**Reauthorization**:
Signing in to ACC again so an expired **ACC sign-in connection** works again, with its settings
kept.
_Avoid_: Reconnect (for this), re-auth

**Status mapping**:
How a **platform**'s submittal statuses map to Krane's five submittal categories (Not started,
In preparation, In review, Revise and resubmit, Closed). It decides which tab a synced submittal
lands in.
_Avoid_: Buckets, map statuses

**Sync**:
One kind of data moving across a **data connection**: Pull submittals, Publish submittals or
Schedule sync. Each one is switched on or off by itself and has its own state.
_Avoid_: Feature, job, toggle (as a term)

**Publish destination**:
The **data connection** a Krane project publishes submittals to. Only one per project. Once set, it
stays locked and can't be removed, even after publishing is turned off.
_Avoid_: Publish target, publishing connection

**Temporary error**:
A sync failure that fixes itself, like a rate limit, an outage or a network drop. On screen:
"Retrying…", and the connection stays Connected.
_Avoid_: Transient error (on screen), disconnect

### Materials

**Material stage**:
Where a material is in its life: sourcing, submittals, fabrication, delivery, installation,
closeout. Worked out from the material's records (linked submittals, orders, deliveries, dates),
never set by hand; it moves back when a fact does. Sourcing applies only to a material in a
procurement package; a material a **sub** buys starts at submittals.
_Avoid_: Status, phase, closed (it's closeout)

**Next milestone**:
The earliest **milestone** a material hasn't reached, with the date it's due. What a PE acts on,
so the log leads with it; the **material stage** groups and filters.
_Avoid_: Next step, next action

**No submittal needed**:
A PE's mark that the **GC** files no **submittal package** for a material, like an **OFCI** item or
a stock part the spec doesn't ask about. It moves the material past submittals. Without it, a
material with nothing linked waits in submittals.
_Avoid_: Exempt, N/A

**Submittal status history**:
Krane's own dated record of every change to a submittal's Krane status, written when a sync sees
the change. It says when a submittal went to review or was approved, the same way for every
connected tool.
_Avoid_: Revision history (that's new issues of a submittal), audit log

**Milestone**:
A dated point inside a **material stage**, like `po_issued` or `tests_complete`. Each carries
required, committed, forecast and actual dates.
_Avoid_: Step, checkpoint

**Material log**:
The screen that lists every material on a project: the table, its lenses, filters and grouping.
Nav and page title both say "Material log". Route `materials`, core-api `inventory`, core module
`inventory-v2`.
_Avoid_: Procurement log (clashes with web's Procurement product), inventory, materials page

**Material record**:
One material's own full page, reached from the **material log**.
_Avoid_: Material details page, item page

**Quick view**:
The side drawer that opens one material over the **material log** without leaving it (`peek` in
the URL).
_Avoid_: Peek (on screen), side panel, preview

**Material port**:
Moving the **material log**, **quick view** and **material record** from core to web until core's
materials pages can be retired for `consolidated-shell` users. Out of it: import and reimport,
outreach (including Record answer), and the lifecycle heatmap.
_Avoid_: Migration (that's data), rewrite
