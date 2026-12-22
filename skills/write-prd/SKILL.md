---
name: write-prd
description: "Turn a finished spec into a short PRD that product, engineering, design and customer success can read in a few minutes, and publish it as a private Linear document for me to share."
disable-model-invocation: true
---

# Write a PRD

Run this after `to-spec`, when other people need to read and agree on the work. The spec is
mine and holds the engineering detail. The PRD is for product, engineering, design and customer
success: what changes for whom, and why. It adds no new decisions; it says the decided ones
plainly.

We read long, AI-written PRDs that nobody finishes, so this one stays short and every line
earns its place. If a line only restates another, or says something any product would say, it
goes.

## Steps

1. **Gather.** Read the spec (the private Linear document `to-spec` published; ask me for the
   link if it isn't in this thread), `~/work/krane-fleet/features/<slug>/QUESTIONS.md`, the
   glossary at `~/work/krane-fleet/GLOSSARY.md`, and the ADRs in `~/work/krane-fleet/docs/adr/`
   for this area. Read the code for each flow's "today", so it describes what really happens.
2. **Fill the gaps in one round.** The spec rarely holds the evidence for the problem (tickets,
   customer quotes, numbers) or who asked. Look it up in Linear and Slack first. Ask me only what
   you can't find, in one round, with your best guess next to each question.
3. **Draft** with the template below.
4. **Slop check with a fresh agent.** Give a sub-agent only the draft and this brief: "You're
   about to teach this PRD to someone who won't read it. Mark every line you would cut as
   restatement, filler or generic product talk; every requirement that's vague; every place it
   contradicts itself or uses two names for one thing; and anything a reader would need that's
   missing." Fix or cut what it marks. Run it again if the first pass cut more than a few lines.
5. **Write it through the `unslop` skill.**
6. **Publish** as a private Linear document (`save_document`, `private: true`), titled
   "<Feature> PRD". Give me the link. I review it, then share it or move it into the project.

## Template

```markdown
# <Feature>

<One or two sentences: what changes, and for whom.>

## Why

<The problem in the user's words, and the evidence: tickets, customers, numbers, with links.
Who asked for this.>

## Who it's for

<Each kind of user, and the job they're doing when they meet this.>

## What changes

### <Flow name>

- **Today:** <what happens now, in a sentence or two>
- **After:** <what happens after, as the steps the user takes>
- **Done when:** <what anyone can check to see it works>

## Not doing

<What we decided to leave out, and why. A reader should never wonder whether something is
included.>

## Open questions

<Grouped by who answers: product, design, an engineer by name.>

## Rollout

<Flag, phases, who sees it first. Leave out if it ships to everyone at once.>
```

## Rules

- One to two pages. If it's longer, the work is two PRDs or the detail belongs in the spec.
- Words from the glossary, one name per thing. Name things the way the screen does.
- Plain words a customer success person can repeat to a customer. No code, file paths, endpoints
  or table names; engineers read the spec for those.
- Say what's decided as decided. Mark the rest as an open question, never as a vague requirement.
- The team reads this, so follow the Krane rule on keeping my private setup out of team tools. Don't
  link the spec, the ADRs or the glossary; the PRD stands on its own.
- A diagram only when a flow is hard to follow in words, drawn through the `visuals` skill.
