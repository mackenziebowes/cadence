# Workflow: `ambition` *(Discovery → Ideation → Fractal Execution → Ship)*

**Purpose:** Turn an open-ended problem into an ambitious, economically valuable solution via isolated thinking turns and fractal subagent execution.

**Stages:** `jbtd` → `turn.stop` → `ladder` → `turn.stop` → `critic_plan` → `turn.stop` → `decompose` → `turn.stop` → `critic_deliverables` → `turn.stop` → `integrate_and_ship` → `done`

---

## Stage 1: `jbtd`
1. Read and apply `references/primitives/jbtd-grid.md` to the user's problem.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ambition", "stage": "ladder", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ambition stage ladder: run the-ladder on the JBTD grid (call enter_plan_mode first if available)."`).
4. Summarize the JBTD grid and **end your turn**.

## Stage 2: `ladder` *(call `enter_plan_mode` first if available)*
1. Read and apply `references/primitives/the-ladder.md` using the problem statement and Stage 1 JBTD grid.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ambition", "stage": "critic_plan", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ambition stage critic_plan: run self-critic on the Ladder proposal (call enter_plan_mode first if available)."`).
4. Present the Ladder output and **end your turn**.

## Stage 3: `critic_plan` *(call `enter_plan_mode` first if available)*
1. Read and apply `references/primitives/self-critic.md` to audit the Stage 2 proposal; identify weak assumptions and tighten the plan.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ambition", "stage": "decompose", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ambition stage decompose: draft fractal subagent missions and launch subagents (call enter_plan_mode first if available)."`).
4. Share the critique and tightened direction, then **end your turn**.

## Stage 4: `decompose` *(call `enter_plan_mode` first if available)*
1. Read `references/primitives/missions-and-goals.md` and decompose the approved plan into disjoint subagent missions (ownership at directory/module boundaries, never cramping multi-part deliverables into one file).
2. **Fractal delegation (mandatory):** Instruct each subagent to execute a child workflow (`/cadence build`, `/cadence debug`, or a domain router like `/ui-pottery`) in its own conversation context rather than one-shotting implementation. Instruct subagents to verify only their owned files, reserving full integrated verification for `integrate_and_ship`.
3. Launch subagents with `invoke_subagent` (do not poll) and capture their `conversationId`s.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ambition", "stage": "critic_deliverables", "status": "waiting_subagents", "delaySeconds": 10, "subagentIds": ["<id1>", "<id2>"]}`
5. Report which subagents were launched and **end your turn**.

## Stage 5: `critic_deliverables` *(call `enter_plan_mode` first if available)*
1. As each subagent hands back its deliverable, read and apply `references/primitives/self-critic.md` against its diff and output. Inspect diffs directly for constraint-gaming or regression from any `Prejudice & Scar Tissue Brief` / `Shattered Belief Lock`.
2. If a deliverable has defects or cramped code, widen ownership if needed, direct rework via `send_message`, and **end your turn** to wait for follow-up.
3. Do **not** run integrated shipping or commit in this turn. Once all current-run subagents pass `self-critic`:
   - Write `<Artifact Directory Path>/cadence-state.json`:
     `{"workflow": "ambition", "stage": "integrate_and_ship", "status": "scheduled", "delaySeconds": 10, "subagentIds": ["<id1>", "<id2>"]}`
   - Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ambition stage integrate_and_ship: run integrated verification, git cleanup/commit, and subagent teardown."`).
   - Summarize the audit pass and **end your turn**.

## Stage 6: `integrate_and_ship`
1. Run the full integrated verification suite (build, tests, contract checks) across all merged subagent work.
2. **Git cleanup & local commit:** Check `git status` across every modified repo; ensure no stray scratch files or secrets remain untracked; stage and commit locally with a scoped conventional commit message (never push unless explicitly asked).
3. **Guarded subagent teardown:** Intersect `subagentIds` from `cadence-state.json` with live IDs from `manage_subagents(Action="list")`; only if the intersection is non-empty, call `manage_subagents(Action="kill", ConversationIds=[...])`.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ambition", "stage": "done", "status": "done", "delaySeconds": 10, "subagentIds": []}`
5. Deliver the final synthesis (including commit SHAs) and **end your turn**.
