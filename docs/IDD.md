---
date: "2026-12-18"
updated: "2026-12-24"
status: "#active"
tags:
  - idd
  - software-design
references:
---

# IDD — fp-skills

Important Decisions Document: a living record of the decisions made *during* this
project — the what, the why, and why the alternatives were rejected. It is built up
along the way, not written up front. Read it to get up to speed; refer to it instead
of relitigating a settled question.

- **Project:** fp-skills (personal open-source repo of Claude skills)
- **Stakeholders:** Filippo (sole decision-maker)
- **Review cadence:** n/a — personal project

## Background: candidate skills

The decisions below start from a brainstorming session with an LLM on new
skills to add to fp-skills. These are the candidates it produced, as proposed
(working names; some were renamed later in the decisions).

**AI / LLM engineering**

1. **fp-llm-eval** — when building an LLM-based feature, forces you to define
   evals *before* the prompt: golden test cases, metrics (accuracy on structured
   output, latency, cost per call), and regression checks when the model or
   prompt changes.
2. **fp-prompt-llm-debug** — a method for debugging an LLM pipeline that
   "sometimes works": isolate the failing stage (retrieval? prompt? parsing?
   tool call?), build a minimal reproducible case, pair inputs with outputs.
   Renamed fp-llm-pipeline-debug (#7).
3. **fp-context-engineering** — decides what goes into the context window: what
   to cut, what to summarise, what to move to retrieval. Relevant to the
   chat-to-DB dashboard project.
4. **fp-guardrails** — a checklist for LLM output in a business context:
   structured-output validation (zod/pydantic), read-only SQL with limits, PII,
   deterministic fallbacks.

**General engineering**

5. **fp-code-review-punch-list** — reviews with real priorities: blocking bugs →
   security → API surface → readability, plus the rule "if the PR needs more
   than N comments, ask for a call instead of writing an essay".
6. **fp-oncall-triage** — a method for investigating a production incident: how
   to build observability, the timeline of suspects, and a bias towards
   mitigating rather than understanding everything before acting. Renamed
   fp-incident-triage (#2).
7. **fp-api-contract** — before writing two services that talk to each other:
   define schema, versioning, errors and backward compatibility. Especially
   relevant in TypeScript and Go, where getting this wrong really hurts.

## How to use this document

- Adding a question is cheap — if it feels important enough to list, list it. No gatekeeping.
- Copy the entry template at the bottom, give it the next number, leave it `[ ]` until decided.
- Status markers in the title: `[ ]` open, `[X]` decided, `[-]` superseded.
- Once decided: **bold** the chosen option, move it to the top, and ~~strike out~~ the rest.
- Never delete a rejected option.
- Rewrite the entry title as a **declarative statement** and switch `[ ]` to `[X]`.

## Decisions

### 1. [X] Of the "General engineering" batch, only fp-incident-triage and fp-api-contract make it in

**Question**
From the candidate list to expand fp-skills (code-review punch-list, incident
triage, API contract), which skills from the general-engineering batch enter the
repo? Every addition competes for writing time and must match the bar of the two
existing skills (fp-explain-this, fp-idd).

**Options**
- **Add the incident-triage skill (later named in #2, fp-incident-triage) and the API contract skill (fp-api-contract). Reject the code-review punch-list.**
    - Two new skills, each with an opinionated process and a real "hard part" (see the sub-bullets of #2 and #3).
- ~~Add all three, including the code-review punch-list.~~
    - The review skill risks being the most generic of the three: "review by priority" is a well-worn theme, hard to make non-obvious.
- ~~Add only one.~~
    - Less critical mass for the repo; the marginal cost of the second skill is low compared to the value of covering two different areas (operations and design).

**Rationale**
fp-incident-triage and fp-api-contract cover two complementary areas rarely treated
as "process skills": what to do when a production system is broken, and what to
decide *before* two services talk to each other. The code-review punch-list was
rejected because the theme is saturated with content and such a skill would have
looked like filler, weakening the repo's message.

**Notes**
The AI/LLM skills (eval, pipeline debug, context engineering, guardrails) stay in
backlog: strong candidates, to be decided later.

### 2. [X] The triage skill is named fp-incident-triage

**Question**
What do we call the skill covering the investigation of a production incident?
The first proposed name was "oncall-triage", but "oncall" is jargon that readers may
not know: the author himself said that at first he didn't understand what it
referred to. The name must be understood at a glance by whoever installs the skill, and
searched for with the standard term of the domain.

**Options**
- **fp-incident-triage.**
    - "Incident" is immediately understandable even outside the oncall subculture; "triage" says the point is prioritizing the investigation, not resolving everything.
- ~~fp-triage-live-system.~~
    - Clear, but "live system" is less standard than "incident" as a search term: someone searching "incident triage" won't find it.
- ~~fp-triage-production.~~
    - Ambiguous: it reads as "triage *of* production (deploys?)", not "triage *in* production".
- ~~Keep an "oncall" reference (e.g. fp-oncall-triage).~~
    - The working-name status quo: jargon part of the audience won't decode, exactly the problem to avoid.

**Rationale**
fp-incident-triage wins on immediacy and searchability: "incident" is the standard
term of the domain (incident response, postmortem) without being insider jargon like
"oncall". The "live-system" and "production" alternatives lose on clarity of what
the skill does and on how people would search for it.

**Notes**
Confirmed by Filippo on 2026-12-18.

### 3. [X] Skills are written for daily use, not to be read as showcases

**Question**
Are fp-incident-triage and fp-api-contract written primarily to be genuinely used by
Filippo (and by anyone who installs them), or primarily to be read by someone
opening the repo, to show how a skill is written? The two ask for different
trade-offs, and the audience chosen here shapes the content of both skills.

**Options**
- **Daily use: the skill is written to work when needed; any explanation for readers lives in the README, not in the skill itself.**
    - The skill can use technical jargon (TS/Go, observability) without explanations.
    - Risk: whoever opens SKILL.md without context finds less "narrative".
- ~~Showcase: each skill reads as a polished document, with curated examples inside.~~
    - Long examples inside the skill (realistic incidents, complete API contracts).
    - Risk: bloated skills that, when used, fill the context with examples that don't help.
- ~~No explicit choice: write them and see.~~
    - The fastest way to end up with two skills written to different standards and having to rewrite them.

**Rationale**
Confirmed by Filippo, in line with the recommendation: a skill written to be looked
at tends to bloat with examples that, when you actually use it, occupy context
without helping. A skill enters the repo only if Filippo actually uses it: a
skill the author doesn't use is a blog post in disguise, and it shows.

**Notes**
This answer also determines how much "narrative" goes in the repo README.
Confirmed by Filippo on 2026-12-18.

### 4. [ ] Does the code-review skill also enter fp-skills, but only in the "three-part" version?

**Question**
#1 rejected the code-review punch-list for theme saturation. The subsequent
discussion surfaced a more specific version, combining three parts: (1) the
priority punch-list — blocking bugs → security/data → API surface and contract →
readability, with readability sacrificed first if the PR is urgent; (2) the
threshold rule — above N substantive comments, the review stops being a list of
threads and becomes an agenda for a 15-minute call; (3) the underlying thesis —
review exists to distribute knowledge, not to do quality control, and human time
should be spent only on what a linter cannot see (consequences, trade-offs,
invariants).

Is this the same beast rejected in #1, or different enough to reopen the decision?

**Options**
- **Yes, it enters as a third skill (working name fp-code-review-punch-list), in the three-part version: punch-list + threshold + review as knowledge distribution.**
    - The underlying thesis de-saturates it: "how to code review" is the most written-about theme in software engineering, but "90% of style comments belong to the linter and review is knowledge sharing" is a strong, somewhat contrarian opinion.
    - The "API surface and contract" category is the one hasty reviews always skip: silent breaking changes, error-code semantics, fields removed without versioning.
    - Cost: a third skill to write, with two already queued. Concrete risk that one of the three stays half-done.
- ~~No, #1's verdict stands: the theme is saturated even in the three-part version.~~
    - Status quo. The "review = knowledge sharing" thesis circulates anyway (e.g. literature on review culture); we wouldn't be the first to say it.
    - Also the defense against the "three skills, none finished" risk.
- ~~Yes, but de-scoped: only punch-list + threshold rule, without the "knowledge sharing" thesis.~~
    - Leaner to write, but loses the only genuinely distinctive part: at that point it's back to #1's problem, a checklist anyone can write.
    - The threshold ("above N comments, ask for a call") remains an original and useful piece on its own.

**Rationale**
_To be filled in when the decision is made._

**Notes**
Supersedes #1 (in part: adds a third skill to the "only two" decision).
To be decided before starting to write the skills, because it determines whether
the workload is two or three. #1 stays [X] until this one is closed.
Discussed examples that must go in the skill if it enters: a goroutine capturing
the loop variable, a TS `.map()` returning `undefined` masked by a `!`, a query
without `LIMIT` on a path touching large tables, IDOR on client-supplied IDs.

### 5. [X] fp-context-engineering does not enter the repo: a problem already well covered elsewhere

**Question**
Of the four AI/LLM candidates (eval, pipeline debug, context engineering,
guardrails), does context engineering deserve a skill in fp-skills? The theme: how
to decide what goes in the context window (system prompt, per-request context,
summaries vs inclusions, tools vs context), given that every token competes for the
model's attention.

**Options**
- ~~Yes, as a fourth AI/LLM skill.~~
    - The theme is real, but the "every token must earn its place" rule and the patterns (summarize, retrieve on-demand, tools-not-context) are already widely developed and published by others, Anthropic included.
- ~~Yes, but only as a section inside other skills (e.g. inside fp-llm-eval).~~
    - Risks being a summary of material written better elsewhere: exactly the flaw for which #1 rejected the generic code-review skill.
- **No, rejected: the theme is already well developed by others, we consider it a solved problem.**
    - Filippo rates it already mature as literature: consolidated patterns, authoritative sources.
    - Deciding explicitly avoids re-proposing it at every repo review pass.

**Rationale**
Agreed by both: context engineering is the most mature of the four candidates, with
growing literature and consolidated patterns published by authoritative sources. A
skill here would be a summary of things written better elsewhere and would weaken
the repo like the generic code-review skill in #1. Better to reject explicitly and
leave a trace of why than to stay silent.

**Notes**
Confirmed by Filippo on 2026-12-18. The context intuitions (cut, measure, add only
if evals improve) flow into fp-llm-eval where applicable.

### 6. [-] Does fp-llm-eval, the "eval-first" skill for LLM-based features, enter?

> Superseded by #9 (2026-12-18).

**Question**
Anywhere an LLM's output enters a system that must work repeatably (the chat-to-DB
dashboard generating SQL, a skill itself, an MCP tool) suffers the same problem: a
prompt gets written, tested by hand on 3-4 inputs, "seems fine", shipped, and every
subsequent change (prompt, model, silent provider upgrade) degrades the system
without anyone noticing. The "eval-first" skill would force defining the golden set
*before* touching the prompt: 20-50 cases with expected outcomes (correct behavior
+ poisoned cases: requests that must be refused, ambiguous references, non-existent
entities), then the cycle measure → change → re-measure, with the rule "no prompt
or model change without running the golden set".

Two things remained doubtful for Filippo: (a) its practical scope, i.e. in
which personal use cases he would actually invoke it; (b) whether "LLM feature"
covers skills and MCP too, not just RAG-like cases (Filippo has never done RAG).

**Options**
- **Yes, it enters. The most transversal skill: it measures the other three.**
    - Personal scope clarified in discussion: it applies to the dashboard (expected SQL for a natural-language question), to skills themselves ("does fp-incident-triage work better than nothing?"), to a hypothetical MCP (task → expected tool call). No RAG required.
    - Strong opinion rule: "no prompt/model change is merged without the golden set run", CI-for-the-prompt style.
    - The daily value shows up on changes: model upgrades, providers switching silently, new kinds of data in the DB.
- ~~Yes, but de-scoped: only the golden set, without the "no merge without eval" rule.~~
    - Loses the part that makes it a process instead of a tutorial: anyone can write the checklist.
- ~~No, it doesn't enter.~~
    - Status quo. But: without evals, guardrails (#8) are unverifiable and prompt improvements are measured by feel.

**Rationale**
_To be filled in when the decision is made._

**Notes**
If it enters, the dashboard's golden set is also the guardrails' test bench (#8).
Filippo's doubts on practical scope were clarified in discussion:
it applies to the dashboard, skills themselves, and MCP.

### 7. [ ] Does fp-llm-pipeline-debug, the skill for systematic LLM pipeline debugging, enter?

**Question**
An LLM system is a chain of stages (retrieval → prompt assembly → model response →
parsing → action). When it "sometimes gives wrong answers", the hard part is
understanding *which stage* fails. The skill would be a methodology: (1) reproduce
with the exact input; (2) isolate the guilty stage by comparing stage N with N+1
(was the right information there and lost, or was it never there?); (3) reduce to a
minimal case; (4) fix the guilty stage specifically, not "improve the prompt" as a
universal band-aid.

The honest limitation surfaced in discussion: on its own the skill cannot introspect
the stages. It only works if the pipeline logs every stage (retrieval hits, final
prompt, raw output, executed action) — so either the pipeline is already
instrumented, or the skill's first step is forcing logging in. It is methodology +
discipline, not an oracle. The alternative this skill fights is "prompt debugging":
poking the prompt until the symptom disappears without ever locating the fault.

**Options**
- **Yes, it enters, with the explicit prerequisite: step 0 = verify logging exists, otherwise add it first.**
    - The most classically "engineer-like" of the batch: bisection and minimal-case applied to LLM systems. Complementary to fp-incident-triage (same method, LLM domain).
    - It depends though on Filippo's pipelines logging their stages: in the dashboard, logging must be designed in from the start.
- ~~Yes, but without the logging prerequisite: methodology only.~~
    - Turns into a list of good intentions on un-instrumented systems, where it is not executable.
- ~~No, it doesn't enter: it's fp-incident-triage with a different domain.~~
    - Steelman: the overlap is real (reproduce, isolate, minimal case). Against: the specific ways an LLM pipeline lies (wrong retrieval, a prompt that hides the context, fragile parsing) don't exist in a classic incident.

**Rationale**
_To be filled in when the decision is made._

**Notes**
Link to #6/#9: evals say *that* something is broken, this one says *where*.
Discussion clarified that the skill does not interact with the stages directly:
it works on the logs the user brings or that the skill has added.

### 8. [-] Does fp-guardrails enter, with the explicit runtime / design-time distinction?

> Superseded by #9 (2026-12-18).

**Question**
In a business-context LLM system a hallucination isn't cute: it's a wrong number
that ends up in a board deck. The original skill was a "guardrails checklist"
(structured validation with zod/pydantic and deterministic retry; for text-to-SQL:
SELECT-only, read-only DB user, mandatory LIMIT, EXPLAIN, timeout; separating "the
DB contains X" from "X is true"; PII; deterministic fallbacks).

Discussion restructured the theme into two layers, and the skill must declare them:
(a) runtime layer — validation on every call, read-only on the DB, LIMIT: that is
architecture, code in the backend, running on every request. It is not a skill and
is not "applied once in a while"; (b) design-time/audit layer — *this* is where the
skill lives: when designing a feature (checklist of the ways the LLM can cause
damage before writing the prompt, including the poisoned cases for the golden
set), when something structural changes (model, provider, new kinds of data in the
DB), and audits on triggers (periodic red-team or after an incident, not "every
once in a while" at random).

**Options**
- **Yes, it enters with the two-layer distinction made explicit in the name and structure.**
    - Avoids the mistake of assessing the skill as "a check on results to apply always" (that's code) or "to use occasionally" (that's a trigger, to be defined).
    - Audit triggers to list: new feature, model/provider change, new sensitive data in the DB, post-incident, periodic (e.g. monthly).
    - Hooks into #6: the dashboard's golden set includes the poisoned cases, so evals and guardrails get verified together.
- ~~Yes, but only as a design-time checklist, without the audit part.~~
    - Loses the "how do I know the guardrails still hold?" piece after upgrades or changes.
- ~~No, it doesn't enter: the runtime part is code, the rest is already inside fp-llm-eval (poisoned cases).~~
    - Steelman of the no: there is real overlap with #6. Against: #6's focus is *measuring*, this one's focus is *blocking and verifying over time*: different processes.

**Rationale**
_To be filled in when the decision is made._

**Notes**
If #6 doesn't enter, this one loses its test bench: decide together.
Overall load to keep an eye on: with #4 (review) open, total candidates rise to 5.
With #3 (daily use) in mind, few actually-used skills beat many half-written ones.

### 9. [X] fp-llm-eval and fp-guardrails enter merged into a single skill

**Question**
#6 (eval-first) and #8 (guardrails) are tightly linked: the golden set with its
poisoned cases is the same artifact that verifies the guardrails. Better as two
separate skills (measuring vs blocking, different verbs and moments of use) or as
one single skill covering the complete process "how do you trust an LLM's output
in a business system"? The #3 constraint weighs: few genuinely used skills beat
many half-written ones.

**Options**
- **One single skill (working name fp-llm-eval, alternative fp-llm-trust), two sections: "measure" (golden set, measure-change-re-measure cycle, "no merge without eval" rule) and "protect/verify" (design-time guardrails checklist, audits on triggers: new feature, model/provider change, new sensitive data, post-incident, periodic).**
    - The decisive argument: the two skills don't just fit together, they *share the central artifact*. Guardrails without evals are a wall you don't know holds; evals without poisoned cases measure only the happy path.
    - The guardrails runtime layer stays out (it is backend code, not skill content): the merged skill doesn't get heavier.
    - The load drops: open candidates go from 4 to 3.
- ~~Two separate skills: fp-llm-eval and fp-guardrails.~~
    - Steelman: they are two different verbs (measure, block) with different moments of use (continuous CI vs design+audit). A merged skill risks the flaw already flagged twice in this IDD: the broad, flat tutorial instead of the process with teeth.
    - Against: the merged document is manageable if the two sections stay disciplined, and the #3 constraint favors fewer finished skills over more sketched ones.

**Rationale**
Confirmed by Filippo. The two candidates share the central artifact (the golden set
with poisoned cases): separating them would have produced two skills referencing
each other on every invocation, and the #3 constraint — few genuinely used skills —
punishes proliferation. The "two separate" variant also loses because the guardrails
runtime layer is never skill content anyway: it stays out in both scenarios, so a
standalone "guardrails" skill would have been left with only the design-time/audit
piece, too little to stand on its own.
Registered risk: the merged skill must not become an "everything about reliable
LLMs" tutorial — two disciplined sections with their own hard parts, as discussed.

**Notes**
Supersedes #6 and #8 (2026-12-18). The final name (fp-llm-eval vs fp-llm-trust)
remains to be decided when writing it. Content details are in #6 and #8.
If #7 (pipeline-debug) enters, the complement holds for the merged skill too:
evals say *that* something is broken, debug says *where*.

### 10. [X] fp-security-audit enters as an orchestrator around an adapted security-auditor, with dependency and secret scanners

**Question**
Filippo wants a skill for a fairly intensive security review that ends in a
written report, grounded in OWASP best practices. None of the skills he uses
does this today: Superpowers' code reviewer has a single "Security concerns?"
line, Matt Pocock's `code-review` checks only Standards and Spec. But the basic
need is already covered outside fp-skills: Claude Code's built-in
`/security-review` reviews the pending changes on a branch, and the official
`code-modernization` plugin ships a `security-auditor` agent (OWASP Top 10, CWE,
dependency CVEs, secrets, injection). A skill that only "applies the OWASP Top
10" would be a near-duplicate — the flaw that sank the generic code review (#1)
and fp-context-engineering (#5).

What would make it worth writing is what the existing tools don't do: audit the
whole project instead of a diff, start from a threat model, run deterministic
scanners and use the LLM to triage their findings, check against OWASP ASVS (a
verifiable requirements list) rather than the Top 10 alone, cover the OWASP Top
10 for LLM Applications (text-to-SQL, MCP), and produce a report file.

Three things are still open: (a) when Filippo would actually run it (#3: only
skills he really uses); (b) the boundary with #4, whose punch-list already has a
"security/data" category; (c) the boundary with #9, which already covers LLM
runtime risks (read-only SQL, PII).

**Options**
- **Yes, as an orchestrator around an adapted copy of `security-auditor`, plus deterministic dependency and secret scanners (fp-security-audit).** The skill runs the auditor read-only, adds scanner results (`npm audit`, `govulncheck`, `pip-audit`, `osv-scanner` for dependencies; `gitleaks` for secrets) when installed, writes the report, compares it with earlier audits through a stable finding key, and proposes tickets. No threat model, no ASVS, no LLM Top 10.
    - Scanners not installed: listed in the report as skipped, never passed over silently.
    - The auditor is an adapted copy in `references/` (from `code-modernization` 1.2.0, Apache-2.0, with attribution and a "modified" notice), not a dispatch of the plugin's agent: the skill owns the finding format the comparison depends on, and it works on any agent.
    - Threat model and ASVS can be added later on top, without changing report, comparison and tickets.
- ~~Yes, it enters as a full audit skill (working name fp-security-audit): threat model → deterministic scanners → LLM triage → ASVS and LLM Top 10 checks → report.~~
    - Threat model first: assets, attackers, trust boundaries and entry points decide which checks matter, so the report is not 80% irrelevant findings.
    - Scanners (e.g. `semgrep`, `gosec`, `govulncheck`, `npm audit`, `gitleaks`) find candidates; the LLM verifies each one is actually reachable and exploitable, and discards false positives. What happens when a scanner isn't installed? The report must list it as skipped, never pass silently.
    - What happens when the scan finds a real secret? The report must redact it (show file, line and type, never the value), or the report becomes the leak.
    - Which ASVS level: L1 for most projects, L2 for anything handling personal or payment data? Has to be decided per run, from the threat model.
- ~~No, it doesn't enter: use `/security-review` on the diff and the `security-auditor` agent for a whole-project pass.~~
    - Status quo. Zero writing and maintenance, and both tools improve without Filippo doing anything.
    - What happens before delivering a project to a client? `security-auditor` covers the whole repo, but it is LLM-only (no scanners), has no threat model, and its output is a chat answer, not a report in a stable format.
    - What happens on a text-to-SQL or MCP feature? Neither tool names the OWASP Top 10 for LLM Applications; prompt injection and excessive agency risk going unchecked.
- ~~No new skill: spread the content into existing decisions — a security pass inside #4 (code review) and the LLM Top 10 inside #9.~~
    - No extra skill to finish, which matters with three already decided and two open (#3: few finished skills beat many sketched ones).
    - What happens when the question is "is this whole project safe to ship?" Both #4 (one PR) and #9 (one LLM feature) are scoped too narrowly to answer it.
    - Depends on #4 entering, which is itself still open.
- ~~Yes, but narrow: only the scanners + LLM triage part (working name fp-security-scan), without threat model or ASVS.~~
    - Fast, repeatable, close to a CI step; the triage part is the genuinely useful bit that `/security-review` lacks.
    - What does it miss? Logic flaws scanners can't see — missing authorization checks, IDOR on client-supplied IDs, business-logic abuse — which are among the most common real vulnerabilities.
- ~~Yes, but as a thin orchestrator around `security-auditor` (working name fp-security-audit): the skill does not audit by itself; it runs the auditor, then writes the report to `docs/security-audit/`, compares it with earlier scans and proposes tickets.~~
    - Reuses an auditor that already works on real code (see Notes) instead of rewriting one; the skill owns only what is missing: persistence, scan-to-scan comparison, tickets.
    - How is a finding recognised across scans when lines move? It needs a stable key (e.g. CWE + file + enclosing function or normalised snippet), so each finding can be marked new, still open, fixed or regressed. If the key is badly chosen, every scan looks like all-new findings and the comparison is noise.
    - Where does the auditor come from? Either the skill dispatches `code-modernization:security-auditor` when that plugin is installed (nothing redistributed, but Claude Code only), or it carries an adapted copy of the prompt in `references/` (allowed by Apache-2.0 with an attribution and "modified" notice; works on any agent: run as a read-only subagent where possible, inline otherwise). The copy no longer improves when Anthropic updates the plugin.
    - What happens with tickets when Matt Pocock's `to-tickets` or `gh` is not available? Proposals stay in the report in a neutral format; nothing is created without approval.
    - Inherits the auditor's limits: LLM-only, no threat model, no ASVS, no LLM Top 10. Could be added later on top of this one without changing the persistence and comparison parts.

**Rationale**
Filippo's use is whole-project audits, legacy code included, whose findings
become tickets and are checked again at the next audit. The `security-auditor`
agent already audits well on real code (evidence below); what was missing was
everything around it: a report on disk, ticket proposals, and scan-to-scan
comparison. On legacy code outdated dependencies are a main risk, and an LLM
alone does not reliably know recent CVEs, so deterministic dependency and
secret scanners are added to the orchestrator.

Rejected options:
- *Full audit (threat model, scanners, triage, ASVS, LLM Top 10)*: the most
  complete, but the most to write and maintain, and threat model and ASVS are
  not what Filippo's use needs first. They stay possible later on top of the
  chosen design.
- *Status quo (`/security-review` + `security-auditor`)*: `/security-review`
  covers only pending changes, useless on legacy code; `security-auditor` alone
  leaves report, tickets and comparison to be done by hand every time.
- *Spread into #4 and #9*: both are scoped to one PR or one LLM feature and
  cannot answer "what is wrong in this whole project"; #4 is still open.
- *Scanners + triage only (fp-security-scan)*: misses the logic flaws
  scanners cannot see (missing authorization, IDOR, business-logic abuse),
  which the auditor's code reading finds.
- *Orchestrator without scanners*: leaves dependency CVEs to the LLM, the
  weakest point exactly on legacy code.

**Notes**
Proposed by Filippo on 2026-12-20, after the batch above. Stakeholder: Filippo.
Blocking question (a): when would Filippo run it? Candidate triggers: before a
release, before delivering a project to a client, after adding a dependency or a
public endpoint, after an incident (link to fp-incident-triage).
Suggested evidence before deciding: run `/security-review` (and, if installed,
the `security-auditor` agent) on a real project and note what is missing. If the
gap is "only the diff, no threat model, no report", that supports the full
skill; if the output is good enough, that supports the status quo.
If it enters, record the boundaries: #4 reviews one PR, this audits the whole
project at given moments; #9 designs and tests one LLM feature, this checks the
LLM Top 10 across the project.

Evidence collected on 2026-12-20: `/security-review` was ruled out for this
purpose because it only covers uncommitted/pending changes, not the whole code.
The full `code-modernization` workflow (`modernize-review` and the commands it
depends on) proved aimed at refactoring an entire system, not at a quick
vulnerability scan. Filippo then ran the `security-auditor` agent on its own on
a real repo: the audit itself worked well. What was missing was everything after
it, done by hand in that test: writing the report to `docs/security-audit/` for
later reference, creating tickets, and keeping it for comparison with future
scans. This supports a skill, and added the orchestrator option above. Still
open: (a) when Filippo would run it, (b) and (c) the boundaries with #4 and #9,
and, if the orchestrator wins, whether to dispatch the plugin's agent or carry an
adapted copy.

Decided on 2026-12-24, confirmed by Filippo:
- (a) When: whole-project audits, legacy code included, to find security
  problems and schedule the fixes as tickets; later audits show what is
  fixed, still open or regressed.
- Auditor source: adapted copy in `references/`, not a dispatch of
  `code-modernization:security-auditor`.
- (b) Boundary with #4: #4 reviews one PR; if it enters, its "security/data"
  item stays a quick check on the diff and points to fp-security-audit for
  the whole project. The two skills do not call each other.
- (c) Boundary with #9: the OWASP Top 10 for LLM Applications is out of
  fp-security-audit; LLM-specific risks (prompt injection, excessive agency,
  model-generated SQL, PII in answers) stay in #9. fp-security-audit still
  reports classic flaws in LLM-related code (injection, secrets) without
  judging them by LLM criteria.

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
