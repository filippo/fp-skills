---
name: fp-idd
description: Use when a project decision is being made or has just been made — choosing between technologies, settling a recurring argument, pinning down a term, dividing responsibilities — and it should be recorded so it is not relitigated later. Also use when reopening or closing a decision left open earlier.
---

# Writing IDD - Important Decision Document

An IDD (Important Decisions Document) is one living document per project holding
numbered decision entries. Each entry records the question, every option
considered, which one won, and **why each of the others lost**. Rejected options
are struck through, never deleted.

The document is not the hard part — the template writes itself. The hard part is
the two things it cannot do alone: making the alternatives real, and making the
agreement precise enough to survive six months.

**Core principle: an entry with one option is not a decision, it is an
announcement.** If you cannot name what you are giving up, you have not decided
anything yet.

## When to use

- A choice is being made that a reader would later ask "why did they do it this way?"
- The same argument has come up more than once
- A term is used two different ways by two people
- Something must be recorded as a statement of fact or direction (a policy, who owns what)
- Closing a decision that was opened as `⬜` earlier

The bar is deliberately low. If it feels worth listing, list it. Do not gatekeep.

**Not this skill:** designing an implementation (that's brainstorming/design work),
or writing an ADR in a code repo (narrower bar, decision-only, no deliberation).
An IDD entry may *produce* an ADR; it is not one.

## The two operations

### Opening an entry (question not yet settled)

1. **Find or create the document.** Look for the project's IDD. If none exists,
   create it from `IDD-TEMPLATE.md` in this skill folder. Number the entry one
   above the highest existing.
2. **Write the Question.** Context needed to understand what is at stake — not
   just the question, the reason it isn't obvious.
3. **Elicit the options.** This is the work. Rules:
   - **At least three**, one of which is *do nothing / keep the status quo*.
   - If the user arrives with the answer already chosen, treat that as the
     signal to push hardest — ask what would have to be true for it to be wrong.
   - Steelman each option. An option written to lose is not an option.
   - State each one so it stands alone, without reading the others.
4. **Generate the clarifying sub-bullets.** Under each option, add concrete
   edge cases: "what happens when X?" This is where "we thought we agreed"
   failures are caught. Invent scenarios the user has not considered and make
   them answer. Two or three per option.
5. **Ask who has to buy in** for the decision to stick — including whoever owns
   the budget or has to enforce it. Record it if it isn't obvious.
6. Leave the entry `⬜` with an interrogative title and an empty Rationale.
7. **Do not close the entry while the questions in steps 3-5 are unanswered.**
   An entry marked `☑` with open questions underneath is worse than no entry —
   it looks settled to the next reader. Leave it `⬜` and say what is blocking it.

### Closing an entry (decision made)

1. **If the outcome matches no listed option, add it as a new option.** Do not
   bend an existing one to fit.
2. Move the chosen option to the top and **bold** it. `~~Strike through~~` every
   other option — never delete them.
3. **Rewrite the title as a declarative statement of the decision**, not a
   question. `☑ Sessions live in Postgres`, not `☑ Where do sessions live?`.
4. Write the Rationale: why this one, then **address each rejected option by
   name** and say why not. A rationale that only praises the winner is incomplete.
5. Flip `⬜` to `☑` and update the document's `Last Updated`.

## Quick reference

| Situation | Do this |
|---|---|
| User states a conclusion with no alternatives | Open an entry, make them produce two more options first |
| Only two options and one is obviously bad | It's a fake choice — find the real third, or say the decision is trivial and skip it |
| Options are abstract ("use a queue") | Push for sub-bullets with concrete cases until each is falsifiable |
| Decision reversed later | New entry that supersedes, linking the old one. Never edit history |
| Decision needs deep analysis | Link out to a separate doc, but still summarise the options in the entry |

## Common mistakes

- **Title left as a question after deciding.** Skimming the doc must reveal the
  decisions without reading the bodies.
- **Deleting rejected options.** They are the record of what was considered; the
  next person will otherwise propose them again.
- **Rationale that only defends the winner.** Address the losers individually.
- **Skipping sub-bullets** because the option "is clear." It's clear to you today.
- **Writing the entry only after the decision.** Opening it *before* is what
  makes the discussion produce a real comparison.

The template is in `IDD-TEMPLATE.md`, next to this file.
