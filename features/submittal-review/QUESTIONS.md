# Open questions: Submittal Review

What the PRD and the record don't answer. Grouped by who answers.

## Ben (product)

- Include is the default for Suggest items, so a PE can Send without opening one. The "judgment
  skipped" metric counts that as a failure. Should Send block, warn, or allow it?
- How does an edited draft map back to issues? A reworded or merged paragraph is free text.
- Waive vs Accept deviation: both need a reason and carry forward. Is the only difference that
  Accept deviation is called out to the A/E? Could v1 ship one of them?
- Route: to whom and through what? Are superintendents and MEP coordinators Krane users? Is it
  an in-app item, an email, or a platform comment?
- Log row states: the PRD lists Ready, Needs judgment, Not reviewed, Running. What do "couldn't
  review" (failed run, no spec section) and "sent" look like?
- Who may decide and who may Send? Today the routes reuse AutoLog permissions. ENG-7516 is
  adding separate ones.
- "basis changed after review" notifies the PE and the material owner. Through what?
- On ACC, Send of Revise & Resubmit or Rejected closes the submittal (`mgr-1` to `sbc-2`), and
  Reviewed or Reviewed as Noted moves it on to the A/E. Is that the intended behavior? The PRD
  only says Send "shows where ball in court will move".
- On ACC the response posts as the Krane service account, with "Reviewed by <PE>" in the text.
  Has the pilot GC accepted that, or do they need the post-as-engineer option from day one?
- A Send can end as "uncertain delivery" (it timed out and may have landed). What should the PE
  see and do? The PRD's "reports exactly what landed" assumes we always know.
- Who sets up each project's response mapping (Krane action to platform response) and the
  service account? CS, the customer admin, the PE? Until it's done, Send is blocked.

## Prajwal (integrations)

- The ACC writer refuses if `updatedAt` moved since the last sync. I found no such check in the
  Procore writer. Can a Procore Send overwrite a response the PE already gave in Procore?
- Procore: Krane finds the PE's approver slot by email. What happens when their Krane email isn't
  their Procore login? Is there a fallback, or just the `engineer_email_missing` and
  `engineer_not_an_approver` blockers?
- ACC `responseComment`: is there a length limit, and does any formatting survive? The PDF
  fallback isn't built (the worker refuses attachments). Is it needed for v1?
- From the parity doc's "still to verify": can an ACC service account with Manager close another
  reviewer's task? Does Procore enforce ball in court for the admin service app? Which platform
  does each partner project run on?
- Attachment signed URLs expire (TTL unknown). Does the review screen always read Krane's stored
  copies?
- Where can we test Send? Writes to the pilot's real project email real subs and A/Es. Is there
  an ACC sandbox project and a Procore sandbox company?

## Matt (design)

- The keymap. The PRD names actions, not keys.
- Class and review action share words (Revise & Resubmit on both; Correct as noted vs Reviewed
  as Noted). How does the screen tell them apart?

## Pamoda, Prajwal (engine)

- The engine defaults Correct as noted to Act, but v1 is Observe and Suggest only. Is the cap
  set on every pilot connection, so the v1 screen never sees an Act item?
