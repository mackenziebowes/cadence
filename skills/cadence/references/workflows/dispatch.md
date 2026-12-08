# Workflow: `dispatch` *(Approved Plan → Fractal Execution → Ship)*

**Purpose:** Execute an already-approved plan (e.g. post-`my-way` or user-approved spec) with fractal subagent delegation, separated diff critique, and clean integrated shipping.

**Stages:** `decompose` → `turn.stop` → `critic_deliverables` → `turn.stop` → `integrate_and_ship` → `done`

---

## Stage 1: `decompose` *(call `enter_plan_mode` first if available)*
1. Read `references/primitives/missions-and-goals.md` and decompose the approved plan into disjoint subagent missions (ownership at directory/module boundaries).
2. **Fractal delegation (mandatory):** Instruct each subagent to execute a child workflow (`/cadence build`, `/cadence debug`, or a domain router like `/ui-pottery`) rather than one-shotting implementation, and to verify only its owned files.
3. Launch subagents with `invoke_subagent` (do not poll) and capture their `conversationId`s.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "dispatch", "stage": "critic_deliverables", "status": "waiting_subagents", "delaySeconds": 10, "subagentIds": ["<id1>", "<id2>"]}`
5. Report which subagents were launched and **end your turn**.

## Stage 2: `critic_deliverables` *(call `enter_plan_mode` first if available)*
1. Audit each subagent hand-back and diff using `references/primitives/self-critic.md`. Check for constraint-gaming, missing edge cases, or drift from any `Prejudice & Scar Tissue Brief` / `Shattered Belief Lock`.
2. If rework is needed, message the subagent via `send_message` and **end your turn**.
3. Once all current-run subagents pass `self-critic`:
   - Write `<Artifact Directory Path>/cadence-state.json`:
     `{"workflow": "dispatch", "stage": "integrate_and_ship", "status": "scheduled", "delaySeconds": 10, "subagentIds": ["<id1>", "<id2>"]}`
   - Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] dispatch stage integrate_and_ship: run integrated verification, git cleanup/commit, and subagent teardown."`).
   - **End your turn**.

## Stage 3: `integrate_and_ship`
1. Run the full integrated build/test/verify suite across all merged subagent work.
2. Check `git status` across every modified repo; stage and commit locally with a scoped conventional commit message (never push unless explicitly asked).
3. Intersect `subagentIds` with live IDs from `manage_subagents(Action="list")` and kill only the non-empty intersection.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "dispatch", "stage": "done", "status": "done", "delaySeconds": 10, "subagentIds": []}`
5. Report the final synthesis and commit SHA(s), then **end your turn**.
