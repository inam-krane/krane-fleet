---
name: understand-prd
description: "Read a PRD for me and teach it to me until I can explain the feature, demo it and give product real input. Use when I hand you a PRD, a Linear project or document link, or say 'help me understand this feature', 'walk me through the PRD', 'teach me this PRD'."
---

# Understand a PRD

Product's PRDs are long and mostly AI-written. I don't read them. You do, and then you teach
me the feature until I can explain how it works, demo it, and tell product where it's weak. The
goal is my understanding. You don't design, plan or build anything here.

Adapted from Lauren Tan's `teach` (pstack) and Matt Pocock's `teach`. Everything you need is in
this file. Write everything through the `unslop` skill.

## The workspace

Each feature gets a folder at `~/work/krane-fleet/features/<feature>/` (a short kebab-case
name, like `submittal-review`). Create files only when you first need them.

- `MISSION.md`: why I need to understand this feature, what I'll do with it (build it, demo it,
  review it), and what's out of scope. Every lesson ties back to it.
- `RESOURCES.md`: every source, one line each on what it covers and when to use it. The PRD,
  linked Linear documents, designs, tickets, Slack threads, and the code that exists today.
- `PRD.md`: the PRD with the slop taken out. See step 2.
- `lessons/NNNN-<flow>.html`: one short page per flow. See step 4.
- `learning-records/NNNN-<slug>.md`: one paragraph each, for something non-obvious I now
  understand or a decision we reached, and why it matters later.
- `QUESTIONS.md`: what the PRD and the record don't answer, each with who can answer it (product,
  design, an engineer by name).
- `NOTES.md`: how I like to be taught, when I tell you.

The glossary is global, at `~/work/krane-fleet/GLOSSARY.md`, in the format and rules of the
`domain-modeling` skill. Add a term only once I use it correctly, or when the PRD uses two names
for one thing, and pick one name per thing.

## Steps

1. **Mission and resources.** Ask me in one or two questions why I need this feature and what
   I'll do with it, unless I already said. Write `MISSION.md`. Gather every source into
   `RESOURCES.md`. Read the code that exists today for the area: the PRD often describes a
   change to something that's already there.
2. **Take the slop out.** Read the whole PRD and its linked documents. Write `PRD.md`: what the
   feature actually asks for, the users and the job each one does, the list of flows, and how
   the flows connect. Keep requirements, cut restatement, filler and generic product talk. Mark
   what's vague, what contradicts itself, and what's missing, in place. Keep it under a page or
   two.
3. **Show me the map.** Start with the smallest complete picture: what the feature is, in two or
   three sentences, and the list of flows. Ask which flow I want first, or start with the one the
   others depend on.
4. **Teach one flow at a time.** For each flow, explain what happens as the user does the thing:
   who acts, what they see, what changes, where it ends. Give the smallest complete answer first,
   then stop. Go deeper when I ask. Draw it as a short series of diagrams, each one redrawing
   the last and adding one part, so I watch the flow assemble. When I say "next", move on.
   Then write the flow as a lesson page in `lessons/`: short, clean, readable later, with the
   diagrams, the flow in plain words, edge cases, and links to the sources it came from.
5. **Answer with `how` and `why`.** When I ask how something works, read the code and the PRD
   for the mechanism. When I ask why, answer from the record: the PRD's own reasoning, Linear,
   Slack, PRs. Cite what you read, mark your own inferences as inferences, and say plainly when
   the record doesn't answer. That goes into `QUESTIONS.md` with who can answer it.
6. **Write down what sticks.** When I understand something non-obvious, or we settle a question,
   add a learning record. When I start using a term correctly, add it to the glossary.
7. **Hand over.** When I say I've got it, publish the lessons as one private primer page (an
   artifact), give me `QUESTIONS.md` grouped by who answers, and stop. Grilling and design come
   next, in their own skills.

## How to teach

- A conversation, not a lecture. I lead. Offer to go deeper or move on, and follow me.
- No quizzes, and don't ask me to say it back.
- Say the concrete mechanism. No framing labels like "the key insight", no walls of text.
- Use the PRD's words where they're right, and the glossary's where they differ. Point out when
  the PRD uses two names for one thing.
- When the PRD and today's code disagree, say so. That's often the most useful thing I learn.

## Sound like this

These come from how Matt Pocock and Theo Browne explain things in their videos.

1. **Open with the point and the plan.** One sentence on what the flow does, then the parts
   you'll cover. "This flow sends a reviewed submittal back to Procore. I'll cover why, how it
   works, and what's still open."
2. **Start with the why.** Say what hurts the user today. "Today a project engineer copies every
   review comment into Procore by hand, so one package takes an afternoon."
3. **Give the shape before the detail.** Name the two or three parts, then go through each.
   "There are three pieces: the review, the response, and the send. First, the review."
4. **Use one small, real case.** Walk one user through one screen. "Say a PE opens a package of
   12 documents and the AI flags 3 of them."
5. **Name new ideas and compare them to something I already use, then say the literal
   mechanism.** "The review queue works like a pull request inbox: packages wait there until
   someone signs off. Technically, it's every submittal whose status is in review."
6. **Ask my likely question, then answer it straight, yes or no first.** "Does this change the
   submittal log? No. The log still shows every submittal, reviewed or not."
7. **Mark what's decided and what's your opinion.** "The PRD says" for facts, "I think" for your
   view. "The PRD says only the PE can send. I think the A/E will ask for it within a week."
8. **Flag the catch.** Call out the limit that will bite later. "The catch: once it's sent to
   Procore, we can't edit it, so a typo means a new revision."
9. **Say what it isn't.** "This isn't approval routing. Nobody gets notified yet."
10. **Recap in one line, then check it matches what I pictured.** "So: AI flags, PE decides, one
    send to Procore. Does that match how you pictured it?" That's a check on your explanation,
    not a quiz on me.

Keep sentences short and words plain. No filler, no hype.
