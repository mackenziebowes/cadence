# Workflow: `recon` *(Analytical Alignment + Parallel Scout Fleet + Orthogonal Ladder Synthesis)*

**Purpose:** Align on the true mental model behind a request, fan out a parallel fleet of ground-truth checkers and strictly decoupled Ladder climbers, and synthesize 1–3 concrete decision calls before building.

**Stages:** `read-intent` → `turn.stop` *(user reply)* → `dispatch-fleet` → `turn.stop` → `synthesize-calls` → `done`

---

## Stage 1: `read-intent` *(planning stage)*

**Gradient:** Analytical and syntopical reading of the user's request(s) to surface intent, alignment traps, and hidden contract assumptions. Zero code edits, zero subagent dispatch yet.

1. **Part 1 — Analytical Reading (inside the request):** Draft and answer concrete analytical questions about the user's phrasing and constraints:
   - Why these specific constraints, boundaries, or examples?
   - What failure mode or alignment trap is the user guarding against?
   - What implicit data-contract, architectural, or workflow boundary assumptions are load-bearing?
2. **Part 2 — Syntopical Reading (between requests / across the session):** Draft and answer syntopical questions:
   - What platonic goal or human experience are these concrete shadow representations pointing at?
   - Where do the parts reinforce or constrain each other?
3. **Hard pause for user reply:** Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "recon", "stage": "dispatch-fleet", "status": "waiting_user"}`
   Do **not** set `nextPrompt` or hand off with a timer.
4. Present the analytical and syntopical reading cleanly, ask the user to confirm or flag any missed blind spots or contracts, and **end your turn** to wait for their reply.

---

## Stage 2: `dispatch-fleet`

**Gradient:** Parallel read-only intelligence gathering across two distinct scout squads, incorporating any corrections from the user's reply.

1. Launch 3–5 parallel read-only research subagents (see `references/runtimes.md`) split into two squads:
   - **Ground-truth checkers (2–3 "dumb checkers"):** Narrow, factual read-only inspectors verifying concrete reality on disk (existing components/files and seams, installed library APIs/primitives/physics, local skills/tokens/constraints). Require crisp file paths, line references, and verified facts only.
   - **Orthogonal Ladder climbers (1–2):** Autonomous thinkers reading `references/primitives/the-ladder.md` (and relevant repo architecture/design docs) from **strictly decomposed, orthogonal disciplinary roles** (e.g., pure Systems Engineer vs. pure Interaction Designer — never a blended role like "front-end engineer" that smears competing gradients). Require a concise Rung 1 → Rung 2 → Rung 3 / Move 37 climb from each single axis.
2. Update `<Artifact Directory Path>/cadence-state.json` with `"stage": "synthesize-calls"`, `"status": "waiting_subagents"`, and captured `subagentIds`.
3. **End your turn** and wait for all subagents to report back.

---

## Stage 3: `synthesize-calls` *(planning stage)*

**Gradient:** Grounded synthesis and high-leverage decision forks. Zero code edits.

1. Merge all checker reports and orthogonal Ladder climbs into one concise intelligence brief; resolve contradictions against verified disk truth.
2. End with **1–3 concrete architectural or design calls** for the user to lock.
3. **Next-step / cleanup suggestion:** Offer the user the choice to either build the feature immediately (`/cadence build` or `/cadence dispatch`) or use an installed interview skill (such as `journalism` or `interview-mode`) to dig deeper on product facts, user needs, and expectations before writing code.
4. Update `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "recon", "stage": "done", "status": "done"}`
5. Present the brief, decision calls, and next-step options, then **end your turn**.
