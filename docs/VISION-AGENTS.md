# Future vision — Polaris for (and with) coding agents

> Status: **FUTURE VISION — parked, not scheduled** (captured 2026-08-21).
> This is a record of a product direction to preserve the thinking, not a
> commitment and not a build plan. The current focus stays the existing
> Polaris vision (a local-first tool for distraction-free, human writing —
> see `docs/PLAN.md`). Revisit deliberately, later.
>
> Nothing here changes the principles in `CLAUDE.md` / `design/DESIGN.md`. If
> anything, it depends on holding them *harder*.

## The reframe

Polaris's founding rule — *every word is human; AI must never compose,
autocomplete, or ghost-write into the buffer* — reads today like typographic
purity. In an agent-assisted world it flips into a **strategic asset**:
Polaris is the one place where **a human stays the author of record when
working with coding agents.**

The shift underneath: agents now generate mountains of markdown — design docs,
PR descriptions, RFCs, plans, summaries, and context files (CLAUDE.md /
AGENTS.md / `.cursorrules`). The human's job has moved from *writing* prose to
*reviewing, directing, and signing off on* machine-drafted prose. The tooling
for that human seat is poor (terminals, GitHub line-diffs, raw editors). Nobody
has built the calm, prose-first surface where a person stewards the markdown
flowing between humans and agents — and Polaris's existing pieces are unusually
well-suited to exactly that. Its "human-only" invariant becomes a **trust
guarantee** no AI-maximalist tool (Cursor, Copilot, Claude Code) can offer,
because they deliberately blur authorship. Polaris insists on it.

Built the right thing for what looked like the wrong reason.

## Three sub-angles (keep them separate)

- **FOR agents (agent as reader).** Docs whose audience is an AI: CLAUDE.md,
  AGENTS.md, specs, tool/skill descriptions. A new genre — context engineering
  — with a different bar (precision, unambiguity, token economy). Polaris could
  treat these as first-class (recognize them, token count + structure in the
  quiet chrome). Mostly principle-safe: analysis, not generation.
- **WITH agents (agent as co-author).** The agent drafts; the human edits and
  approves. This *is* the accept/reject flow (Phase 4 P3) and the AI.md margin,
  pointed at an agent instead of a colleague. The propose→human-applies
  architecture is already the correct one — the machine proposes, the person
  applies. No coincidence to waste.
- **SHARED REPO (common ground).** This is `docs/WORKSPACE.md`. The human's
  writing *is* the agent's context; Polaris over the same repo is the human's
  window into it — you write the specs, the agent reads and acts, the agent
  writes summaries, you review them in Polaris.

They compose: **the repo is the shared surface; the agent drafts and reads;
Polaris is where the human directs, reviews, and signs off.**

## The line that must not be crossed

The gravity is existential: "just let the agent write a paragraph into the
buffer." That betrays everything and dissolves the product's identity. The
discipline: Polaris *stewards, reviews, and directs* agent-produced markdown —
it **never becomes an agent, never lets one type for you.** If AI ever enters
Polaris directly, it is the one sanctioned door — the AI.md **summoned margin
critique** (questions/cuts only, on a marked draft, never the buffer), later
and tightly leashed.

## v1 stance (if this is ever pursued): the repo is the interface

No embedded agent, no API, no chat panel. Polaris and the agent meet
**asynchronously, in the markdown on disk** — the agent writes to the repo,
Polaris reviews the repo. This keeps Polaris a calm file-based tool, sidesteps
the integration/hype trap, and positions it as the complementary *human*
surface the IDE lacks — not a worse version of the IDE. The moment there is a
chat sidebar, Polaris has lost.

## Why this is repositioning, not a new AI product

Most of it reuses what already exists:

| Need | Already built |
|---|---|
| Review agent output word-by-word | accept/reject (P3) |
| The shared repo | workspace (WORKSPACE.md, designed) |
| Human sign-off checkpoints | drafts |
| Prose review that beats `git diff` | word-level diff |
| Docs out | publish layer |

Small, aligned additions it would justify, ranked:

1. **"Review what changed since I last signed off"** — extend accept/reject
   from "import a copy" to reviewing an agent's working-tree changes (or a diff
   vs. the last human-approved draft). Highest value, most aligned.
2. **Context-file awareness** — recognize CLAUDE.md/AGENTS.md; token count +
   structure in the chrome. Small, safe.
3. **Provenance** (bigger, later) — track which prose is human-written vs.
   agent-proposed-then-accepted. Novel; a genuine trust layer; real complexity.
   Potentially the moat. Defer.

## Honest risks

- **Principle drift** — existential. Let the machine into the buffer or bolt on
  a chat panel and Polaris loses its reason to exist.
- **Unproven market** — the pain (human review of agent output) is real and
  growing, but "adopt a dedicated calm tool vs. review in the IDE" is
  unvalidated.
- **Perceived redundancy** with the IDE/GitHub — defended only by calm +
  prose-first + the authorship guarantee. Don't try to out-feature them.

## Why it's believable

The owner is the user: writing specs and design docs in a repo, with a coding
agent, reviewing what it produces — the friction *is* the product, fully
dogfoodable. If/when revisited, the honest starting question is not "is there a
market" but **"in my own work with agents, where does the markdown hurt most?"**
— and the likely answer is #1 (reviewing agent output), because that is where
the tools are worst and Polaris's built features are strongest.

## Related

`docs/AI.md` (the binding constraints on any AI in Polaris), `docs/WORKSPACE.md`
(the shared-repo substrate), Phase 4 `docs/PHASE4.md` (accept/reject + the
reserved critique margin).
