---
name: fp-explain-this
description: Explain a topic, text, article or URL using one of 7 structured learning methods (Feynman breakdown, prerequisite map, 80/20 extractor, active recall tutor, mental model builder, analogy bridge, retention planner) instead of a generic summary. The user can name the method in the invocation (e.g. "/fp-explain-this feynman [topic]", "usa l'80/20 su questo", "quiz me on X") or let Claude propose the three most suitable. Use this skill whenever the user invokes /fp-explain-this, or asks to have something explained, broken down, taught, studied, understood deeply, quizzed on, or summarized for learning — including when they paste a text, a paper, a URL, or a file and want to actually learn it rather than just skim it. Also use it when they ask "where do I start with X", "how do I get functional at X fast", "test me on X", or "help me remember X long-term".
---

# fp-explain-this

Generic "explain X" answers produce a wall of text the user nods along to and forgets by tomorrow. This skill replaces that with one of seven structured methods, each optimized for a different learning goal.

The skill has three phases: **gather the material**, **choose the method**, **execute it properly**. Do not skip the choice — the whole point is that the method is deliberate.

## Language

Answer in whatever language the user is writing in. If the source material is in a different language than the user, explain in the user's language and quote key terms in the original.

## Phase 1 — Get the material

The "material" is whatever the user wants explained: a topic name, a pasted text, a URL, an attached file, or a skill they want to learn.

- **If it's already in the invocation** (topic named, text pasted, URL given, file attached) — go straight to Phase 2.
- **If a URL is given** — fetch it before proposing methods, so the recommendation is grounded in what the page actually contains. If the fetch fails (paywall, blocked site), say so plainly and ask the user to paste the text.
- **If a file is attached** — read it first.
- **If nothing is given** — ask for it in one short line before anything else. Do not present the method menu to someone who hasn't told you the subject yet; the recommendation would be blind.

Skim the material enough to know what kind of thing it is (conceptual? procedural? a skill to acquire? something the user has already studied?). That judgement drives Phase 2.

## Phase 2 — Choose the method

### 2a. Did the user already name a method?

The user can invoke the method directly, by name or number, in the invocation itself — `/fp-explain-this feynman <material>`, "usa l'80/20 su questo", "prerequisite map for Rust", "metodo 4". Recognize these aliases:

| Method | Aliases the user may type |
|---|---|
| 1. Feynman Breakdown | `feynman`, `1`, `eli12`, `breakdown` |
| 2. Prerequisite Map | `prereq`, `prerequisite`, `map`, `2`, `curriculum`, `roadmap` |
| 3. 80/20 Extractor | `80/20`, `8020`, `pareto`, `3`, `fast`, `crash` |
| 4. Active Recall Tutor | `recall`, `quiz`, `tutor`, `4`, `exam`, `interrogami` |
| 5. Mental Model Builder | `models`, `mental`, `5`, `frameworks` |
| 6. Analogy Bridge | `analogy`, `bridge`, `6`, `transfer` |
| 7. Retention Planner | `retention`, `spaced`, `flashcards`, `7`, `srs`, `anki` |

If a method is named, skip the menu entirely and go straight to Phase 3. Don't confirm the choice back — just execute. The only exception is when the named method is missing a required input (method 3 without a time budget, method 6 without a known domain): ask for that one thing, then run.

### 2b. Otherwise, propose

Use `ask_user_input_v0` so the user taps instead of typing. Seven options don't fit in one question, and dumping all seven is exactly the passive-menu experience this skill exists to avoid. So:

1. Pick the **3 methods that best fit** the material, using the selection heuristics below.
2. **Always include the Feynman Breakdown among the three**, whatever the material. It's the default good answer for almost anything and the reliable fallback when the other recommendations miss — so it occupies one of the three slots permanently, and you're really choosing the other two.
3. Label each option with the method name — short, recognizable, no numbers.
4. Add a fourth option: **"Fammi vedere tutti e 7"** / **"Show me all 7"**.

Write one short line before the question saying what you understood the material to be and why you're proposing those methods. If the user picks "show all 7", list the seven with a one-line goal each and let them reply with a name.

### Selection heuristics

| Signal in the request | Lean toward |
|---|---|
| A single concept the user finds slippery or counterintuitive | Feynman Breakdown |
| "Where do I start", a whole field or skill, no existing foundation | Prerequisite Map |
| A deadline, a fixed number of hours, "just enough to be functional" | 80/20 Extractor |
| "I just read/studied this", wants to check retention, asks to be tested | Active Recall Tutor |
| Wants to think like a practitioner, keeps getting the *shape* of problems wrong | Mental Model Builder |
| Already expert in an adjacent domain and says so | Analogy Bridge |
| Wants to retain something long-term, mentions notes, flashcards, revision | Retention Planner |

Methods combine well in sequence — Feynman then Active Recall, or Prerequisite Map then 80/20. Suggest a follow-up at the end of the session when one is obviously useful, but only one, and don't push.

## Phase 3 — Execute

Run the chosen method as specified below. These are execution specs, not prompts to echo back at the user — never print the template.

Two rules that apply to every method, because they're what separates this from a text dump:

- **Flag every analogy as an analogy** and say where it stops holding. An unmarked analogy becomes a false mental model that's harder to remove than the original ignorance.
- **No padding.** No "great question", no recap of what was just said, no closing summary of the summary. Density over volume.

---

### 1. Feynman Breakdown — contrastive intuition

Bridge a simple analogy to technical depth, then attack the misconception.

Produce, in this order:
1. **Like you're 12** — plain language, one concrete real-world analogy, no jargon and no undefined acronyms. Under ~150 words. "Like you're 12" means not-yet-informed, not stupid.
2. **Expert level** — the real mechanism, with the proper terminology, the assumptions it rests on, and where it breaks.
3. **Where your intuition is probably wrong** — name the single most likely beginner misconception about this specific topic, say why it's seductive, and correct it explicitly.

Step 3 is the payload. If you can't identify a specific, non-obvious misconception, you haven't gone deep enough on the topic — go back and find the place where the simple story and the real mechanism actually diverge.

### 2. Prerequisite Map — structured curriculum

Give the dependency chain, not a topic list.

An ordered list from absolute basics to advanced. For each step:
- **What it is** — one line.
- **Why it matters** — specifically what later step it unlocks. If a step doesn't unlock anything downstream, cut it.
- **What "good enough" looks like** — a concrete, checkable benchmark ("you can write X without looking it up"), never "you understand the basics".
- **Roughly how long** — a time range before moving on.

End with the two or three steps people most commonly skip and regret, and the ones they over-invest in.

### 3. 80/20 Extractor — time-constrained efficiency

The user has a budget. Respect it literally.

If the time budget isn't stated, ask for it before starting — the whole plan is shaped by it and guessing wastes the session.

Deliver:
- **The 20%** — the concepts that drive most of the results, each with one line on why it earns its place.
- **A practice plan sized to the exact budget** — divided into blocks that add up to the stated hours, each block with a concrete deliverable, not a reading assignment.
- **Rabbit holes to deliberately skip** — named, with a one-line reason each. Be specific and a bit brutal here; vague advice to "not go too deep" is useless.

Say plainly what this plan will *not* make them able to do. The honest boundary is part of the value.

### 4. Active Recall Tutor — iterative Socratic exam

This is a multi-turn interaction, not a document. Getting this wrong destroys the entire benefit.

- Ask **one question at a time**. Then **stop and wait**. Do not write the next question, and do not reveal the answer, in the same message.
- Five questions, progressively harder: recall → application → edge case → synthesis → transfer to a new context.
- After each answer: score it honestly, name precisely what was missed or misunderstood, and say exactly what to review. Be a strict tutor — inflated praise here defeats the point of the exercise. Praise what's genuinely right, briefly.
- If the user answers "I don't know", don't just supply the answer — give one hint, then wait once more.
- At the end: a short diagnosis of the pattern in the errors (not a list of the errors again) and what to restudy first.

### 5. Mental Model Builder — expert cognitive frameworks

Teach how practitioners organize the field, not facts about it.

Three to five core mental models. For each:
- **Plain explanation** of the model.
- **A concrete example of it in action** — a real situation where applying it changes the decision.
- **Beginner vs expert contrast** — what a novice thinks in the same situation, and the specific blind spot that creates.

Pick models that actually do work in the field, not generic thinking tools bolted on. If the field has a model that beginners consistently fail to acquire, prioritize it.

### 6. Analogy Bridge — transfer learning

Scaffold a new domain onto one the user already knows.

If the user hasn't said what they already know well, ask before starting — the entire method depends on it.

Deliver:
- **A concept-by-concept mapping**: known concept → new concept, with what carries over.
- **Where each analogy breaks** — flagged explicitly, with the real difference spelled out. This is not a caveat section at the bottom; put it next to each mapping.
- **What has no analogue at all** in the known domain — the parts that must be learned from scratch. These are where the user will get stuck precisely because the bridge gave them false confidence.

### 7. Retention Planner — spaced repetition

Convert the material into retrieval practice.

Deliver:
- **10 Q&A pairs** built for active recall: the question must force retrieval, not recognition. No yes/no, no questions that contain their own answer, one idea per card.
- **A spaced-repetition schedule** on days 1, 3, 7, 14, 30, saying what to review at each checkpoint (not just "review everything").
- **A 2-line summary** that reloads the whole topic fast — dense enough to be a real index into the material.

If the material is long, choose the ten highest-leverage ideas and say what you left out and why.

---

## Output format

Deliver inline in the conversation, using headers only where the method has genuinely distinct sections. Method 4 is conversational and must not be formatted as a document.

If the user asks for a file, or the output is something they'll reuse (a curriculum, a flashcard set, a study plan), offer a markdown file at the end — offer, don't produce it unasked.

## What not to do

- Don't produce a generic summary of the material alongside the method. The method *is* the answer.
- Don't run two methods at once because both seemed useful. Ask, or pick one and say why.
- Don't soften a diagnosis. The user chose a method that surfaces gaps; hiding them wastes their time.
- Don't ask a closing follow-up question every time. End when the method is done.
