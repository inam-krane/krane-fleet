# Krane

Krane helps construction teams track the materials, submittals, deliveries and schedules on their
projects, and buy the equipment that goes into them.

## Language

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
