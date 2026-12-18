---
date: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
status: "#active"
tags:
  - idd
  - software-design
references:
---
# IDD — <Project>

Important Decisions Document: a living record of the decisions made *during* this
project — the what, the why, and why the alternatives were rejected. It is built up
along the way, not written up front. Read it to get up to speed; refer to it instead
of relitigating a settled question.

- **Project:** [[Project Name]]
- **Stakeholders:** who must buy in for a decision to stick (incl. budget/enforcement owners)
- **Review cadence:** e.g. weekly status meeting

## How to use this document

- Adding a question is cheap — if it feels important enough to list, list it. No gatekeeping.
- Copy the entry template at the bottom, give it the next number, leave it `[ ]` until decided.
- Status markers in the title: `[ ]` open, `[X]` decided, `[-]` superseded.
- An entry is closed only when everyone who must buy in has explicitly confirmed the outcome.
  Prefer deciding live (call or in person): text loses too much.
- Once decided: **bold** the chosen option, move it to the top, and ~~strike out~~ the rest.
- Never delete a rejected option. The record is what makes people feel heard, and rejected
  options do sometimes get revisited.
- If the outcome doesn't match any listed option, add it as a new option rather than bending an old one.
- Under each option, add sub-bullets with clarifying examples and edge cases — this is where
  "we thought we agreed" failures get caught.
- Rewrite the entry title as a **declarative statement of the decision** and switch `[ ]` to `[X]`.
- To reverse a decision, open a new entry (`Supersedes #M.` in its Notes). Once it is decided,
  switch the old entry to `[-]` and add `> Superseded by #N (YYYY-MM-DD).` under its heading.
  Change nothing else in the old entry.
- For decisions needing deep analysis, link out to a separate doc but still summarise the options here.
- Update `updated` in the frontmatter whenever an entry is closed or superseded.
- Delete this section once the format is familiar.

## Decisions

### 1. [X] Session state lives in Postgres, not Redis

**Question**
Where do we keep user session state? We need it to survive a deploy and be readable by both
the API and the background workers, and we already run Postgres for everything else.

**Options**
- **Store sessions in Postgres, in a dedicated `sessions` table.**
    - One less service to run, back up and monitor.
    - Expiry handled by a periodic sweep job, not TTL — sessions may linger a few minutes past expiry.
    - Accepted cost: ~1 extra write per request on the primary.
- ~~Run Redis as a session store.~~
    - Native TTL and lower latency, but adds a service with its own HA/backup story.
- ~~Signed cookies, no server-side state.~~
    - No storage at all, but we cannot revoke a session before it expires — a hard requirement.

**Rationale**
Postgres is already operationally owned by us, so sessions cost nothing new to run. Redis was
rejected not on technical merit but on operational surface: at our request volume its latency
advantage is not measurable, and it would be the only stateful service we'd have to learn to
operate. Signed cookies were rejected outright because revocation is a requirement, not a nice-to-have.

**Notes**
Revisit if session writes become a measurable share of primary load — see [[Some Analysis Doc]].

### 2. [ ] How do we handle schema migrations in production?

**Question**
Set the stage: what has to be decided, and what makes it non-obvious.

**Options**
- Option A, stated succinctly but with enough context to stand alone.
    - Clarifying example or edge case.
- Option B.
    - Clarifying example or edge case.

**Rationale**
_To be filled in when the decision is made._

**Notes**
Anything else worth recording.

---

## Entry template — copy for new decisions

### N. [ ] Title (becomes a declarative statement of the decision once decided)

**Question**
What has to be decided, and the context needed to understand it.

**Options**
- Option, succinct but self-contained.
    - Clarifying example / edge case.
- Option.
    - Clarifying example / edge case.

**Rationale**
Why *this* option — and address each rejected option individually, saying why not.

**Notes**
Additional context, links to deeper analysis. `Supersedes #M.` if this entry reverses an earlier one.
