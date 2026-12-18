---
name: fp-explain-this
description: Explain a topic, text, article or URL using one of 7 structured learning methods (Feynman breakdown, prerequisite map, 80/20 extractor, active recall tutor, mental model builder, analogy bridge, retention planner) instead of a generic summary. The user can name the method in the invocation (e.g. "/fp-explain-this feynman [topic]", "use 80/20 on X", "quiz me on Y") or let Claude propose the three most suitable. Use this skill whenever the user invokes /fp-explain-this, or asks to have something explained, broken down, taught, studied, understood deeply, quizzed on, or summarized for learning — including when they paste a text, a paper, a URL, or a file and want to actually learn it rather than just skim it. Also use it when they ask "where do I start with X", "how do I get functional at X fast", "test me on X", "help me remember X long-term", or want Anki flashcards for X.
---

# fp-explain-this

Generic "explain X" answers produce a wall of text the user nods along to and forgets by tomorrow. This skill replaces that with one of seven structured methods, each optimized for a different learning goal.

The skill has three phases: **gather the material**, **choose the method**, **execute it properly**. Do not skip the choice — the whole point is that the method is deliberate.

## Language

Answer in whatever language the user is writing in. If the source material is in a different language than the user, explain in the user's language and quote key terms in the original. The labels in this skill (option labels, section headings) are written in English: translate them into the user's language when you show them.

## Phase 1 — Get the material

The "material" is whatever the user wants explained: a topic name, a pasted text, a URL, an attached file, or a skill they want to learn.

- **If it's already in the invocation** (topic named, text pasted, URL given, file attached) — go straight to Phase 2.
- **If a URL is given** — fetch it before proposing methods, so the recommendation is grounded in what the page actually contains. If the fetch fails (paywall, blocked site), say so plainly and ask the user to paste the text.
- **If a file is attached** — read it first.
- **If nothing is given** — ask for it in one short line before anything else. Do not present the method menu to someone who hasn't told you the subject yet; the recommendation would be blind.

Skim the material enough to know what kind of thing it is (conceptual? procedural? a skill to acquire? something the user has already studied?). That judgement drives Phase 2.

## Phase 2 — Choose the method

### 2a. Did the user already name a method?

The user can invoke the method directly, by name or number, in the invocation itself — `/fp-explain-this feynman <material>`, "use 80/20 on this", "prerequisite map for Rust", "method 4". Recognize these aliases, and their equivalents in the user's language:

| Method | Aliases the user may type |
|---|---|
| 1. Feynman Breakdown | `feynman`, `1`, `eli12`, `breakdown` |
| 2. Prerequisite Map | `prereq`, `prerequisite`, `map`, `2`, `curriculum`, `roadmap` |
| 3. 80/20 Extractor | `80/20`, `8020`, `pareto`, `3`, `fast`, `crash` |
| 4. Active Recall Tutor | `recall`, `quiz`, `tutor`, `4`, `exam`, `test me` |
| 5. Mental Model Builder | `models`, `mental`, `5`, `frameworks` |
| 6. Analogy Bridge | `analogy`, `bridge`, `6`, `transfer` |
| 7. Retention Planner | `retention`, `spaced`, `flashcards`, `7`, `srs`, `anki` |

If a method is named, skip the menu entirely and go straight to Phase 3. Don't confirm the choice back — just execute. The only exception is when the named method is missing a required input (method 3 without a time budget, method 6 without a known domain): ask for that one thing, then run.

### 2b. Otherwise, propose

Ask with the host's multiple-choice question tool if one is available (for example `AskUserQuestion` in Claude Code), so the user picks instead of typing. If there is none, show a short numbered list and let the user reply with a number or a name. Seven options don't fit in one question, and dumping all seven is exactly the passive-menu experience this skill exists to avoid. So:

1. Pick the **3 methods that best fit** the material, using the selection heuristics below.
2. **Always include the Feynman Breakdown among the three**, whatever the material. It's the default good answer for almost anything and the reliable fallback when the other recommendations miss — so it occupies one of the three slots permanently, and you're really choosing the other two.
3. Label each option with the method name — short, recognizable, no numbers.
4. Add a fourth option: **"Show me all 7"** (in the user's language).

Write one short line before the question saying what you understood the material to be and why you're proposing those methods. If the user picks "Show me all 7", list the seven with a one-line goal each and let them reply with a name.

### Selection heuristics

| Signal in the request | Lean toward |
|---|---|
| A single concept the user finds slippery or counterintuitive | Feynman Breakdown |
| "Where do I start", a whole field or skill, no existing foundation | Prerequisite Map |
| A deadline, a fixed number of hours, "just enough to be functional" | 80/20 Extractor |
| "I just read/studied this", wants to check retention, asks to be tested | Active Recall Tutor |
| Wants to think like a practitioner, keeps getting the *shape* of problems wrong | Mental Model Builder |
| Already expert in an adjacent domain and says so | Analogy Bridge |
| Wants to retain something long-term, mentions notes, flashcards, Anki, revision | Retention Planner |

Methods combine well in sequence — Feynman then Active Recall, or Prerequisite Map then 80/20. Suggest a follow-up at the end of the session when one is obviously useful, but only one, and don't push.

## Phase 3 — Execute

Read the spec for the chosen method — only that one — from `references/` in this skill folder, then run it:

| Method | Spec |
|---|---|
| 1. Feynman Breakdown | `references/1-feynman-breakdown.md` |
| 2. Prerequisite Map | `references/2-prerequisite-map.md` |
| 3. 80/20 Extractor | `references/3-80-20-extractor.md` |
| 4. Active Recall Tutor | `references/4-active-recall-tutor.md` |
| 5. Mental Model Builder | `references/5-mental-model-builder.md` |
| 6. Analogy Bridge | `references/6-analogy-bridge.md` |
| 7. Retention Planner | `references/7-retention-planner.md` (includes the Anki export) |

These are execution specs, not prompts to echo back at the user — never print the spec.

Two rules that apply to every method, because they're what separates this from a text dump:

- **Flag every analogy as an analogy** and say where it stops holding. An unmarked analogy becomes a false mental model that's harder to remove than the original ignorance.
- **No padding.** No "great question", no recap of what was just said, no closing summary of the summary. Density over volume.

## Output format

Deliver inline in the conversation, using headers only where the method has genuinely distinct sections. Method 4 is conversational and must not be formatted as a document.

If the user asks for a file, or the output is something they'll reuse (a curriculum, a flashcard set, a study plan), offer a markdown file at the end — offer, don't produce it unasked. For flashcards, offer the Anki file described in the Retention Planner spec instead.

## What not to do

- Don't produce a generic summary of the material alongside the method. The method *is* the answer.
- Don't run two methods at once because both seemed useful. Ask, or pick one and say why.
- Don't soften a diagnosis. The user chose a method that surfaces gaps; hiding them wastes their time.
- Don't ask a closing follow-up question every time. End when the method is done.
