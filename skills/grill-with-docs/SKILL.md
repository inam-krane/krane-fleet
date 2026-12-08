---
name: grill-with-docs
description: A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go.
disable-model-invocation: true
---

Call the Skill tool twice, for "grilling" and "domain-modeling".

## For Krane work

- **Questions.** Ask me every question, engineering and product alike. Mark product ones with
  "(Product)" so I know it's product's call. If I say a question is for someone else ("ask
  Prajwal", "product decides"), don't press me for it: write it down and move on.
- **QUESTIONS.md.** Keep the open questions in `~/work/krane-fleet/features/<slug>/QUESTIONS.md`,
  where the slug names the work (`data-connections-revamp`). Group them by who answers (Product,
  then each person by name). Write each one so it makes sense on its own, with what it blocks.
  When one gets answered, write the answer under it and mark it answered.
- **What you write.** Only glossary updates, ADRs and QUESTIONS.md. Never write a PRD, a spec,
  tickets or a plan file.
- **How it ends.** When the frontier is empty, give a short summary of what we decided and point
  to QUESTIONS.md. Stop there. The spec comes next, from `to-spec`.
