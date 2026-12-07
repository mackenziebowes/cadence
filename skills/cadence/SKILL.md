---
name: cadence
description: >-
  Rhythmic multi-turn problem-solving workflow: jbtd-grid -> turn.stop ->
  the-ladder -> turn.stop -> self-critic -> turn.stop -> decompose into
  subagent missions -> launch subagents -> self-critic on hand-backs ->
  turn.stop -> done. Accepts an optional starting stage (`jbtd`, `ladder`,
  `critic_plan`, `decompose`, or `critic_deliverables`; e.g., `/cadence decompose`
  after `my-way`). Use when the user invokes /cadence or asks to run the
  cadence workflow on a problem.
---

# Cadence Workflow

Cadence separates each high-cognition stage into its own turn with an intentional pause (`turn.stop` + short `schedule` timer) so chain-of-thought and tool effort never diffuse across stages.

## Entry Stage (Optional Start Point)

Cadence accepts an optional starting stage name:

`jbtd` | `ladder` | `critic_plan` | `decompose` | `critic_deliverables`

- **Default:** When no stage is specified, start at `jbtd`.
- **Starting mid-pipeline:** When a stage is passed (e.g., `/cadence decompose`, *"start cadence at critic_plan"*), jump directly to that stage and continue forward from there without redoing earlier stages. `hooks/stop-guard.sh` is stage-agnostic and only checks `.stage` and `.status` in `cadence-state.json`.
- **Pairing with `my-way`:** When `my-way` (or an existing planning/critique session) has already produced an approved direction, start Cadence at `decompose` (`/cadence decompose`) so it goes straight into subagent mission drafting, parallel execution, and Stage 5 hand-back critique.
- **Agent guidance:** If the user invokes `/cadence` while an approved plan or `my-way` output is already in context, or asks how to skip earlier thinking stages, inform them they can pass any stage name (typically `/cadence decompose`).

## State File

Store per-conversation workflow state at:

```text
<Artifact Directory Path>/cadence-state.json
```

Schema:

```json
{
  "stage": "jbtd | ladder | critic_plan | decompose | critic_deliverables | done",
  "status": "running | scheduled | waiting_subagents | done",
  "delaySeconds": 10,
  "subagentIds": []
}
```

`subagentIds` is optional (populated in Stage 4 with the `conversationId`s launched in the current run). Default `delaySeconds` is `10` unless the user specifies a different pause length. Because every scheduled wakeup uses `TimerCondition: "any"`, the user can jump in during any pause to steer or override and cancel the timer cleanly.

## Mandatory `turn.stop` Rule

**Never execute two stages in the same turn.** After completing the current stage's artifact/response, update `cadence-state.json`, schedule the next stage (or wait on launched subagents), and **end your turn immediately** (call no more tools) so the next stage wakes in a fresh turn with an un-diffused reasoning budget.

A `Stop` hook guard (`hooks/stop-guard.sh`) monitors `cadence-state.json`:
- If a `schedule` timer or subagent is active (`fullyIdle: false`), the turn closes cleanly.
- If `fullyIdle: true` while `stage != "done"`, the guard blocks premature completion and nudges you back onto the active stage.

## Planning-Model Escalation Rule

Scheduled timer wakeups resume on the execution model when dual-model Plan/Execute mode is active. For high-cognition stages (`ladder`, `critic_plan`, `decompose`):
- If `enter_plan_mode` is available and plan mode is currently off when waking up for `ladder`, `critic_plan`, or `decompose`, call `enter_plan_mode` immediately as your first action so the planning model performs the stage and hands file-writes + `schedule` back via `exit_plan_mode`.
- If `enter_plan_mode` is not present (single-model session), proceed directly with the stage.

## Bundled Stage References

All stage guides are bundled beside this `SKILL.md` under `references/` so Cadence works standalone. If the user has customized equivalents installed in `~/.gemini/config/skills/`, you may use those instead.

---

## Stages

### Stage 1: `jbtd` (Jobs-To-Be-Done Grid)
1. Read and apply `references/jbtd-grid.md` (relative to this skill directory) to the user's problem.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   ```json
   {"stage": "ladder", "status": "scheduled", "delaySeconds": 10}
   ```
3. Call `schedule` with:
   - `DurationSeconds`: `10` (or user-specified delay)
   - `TimerCondition`: `"any"`
   - `Prompt`: `"[cadence] Stage 2: run the-ladder on the JBTD grid above (if enter_plan_mode is available, call it first so the planning model runs this stage)."`
4. Summarize Stage 1 concisely and **end your turn**.

### Stage 2: `ladder` (The Ladder)
1. Read and apply `references/the-ladder.md` (relative to this skill directory) using the problem statement and the Stage 1 JBTD grid as input.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   ```json
   {"stage": "critic_plan", "status": "scheduled", "delaySeconds": 10}
   ```
3. Call `schedule` with:
   - `DurationSeconds`: `10` (or user-specified delay)
   - `TimerCondition`: `"any"`
   - `Prompt`: `"[cadence] Stage 3: run self-critic on the Ladder proposal above (if enter_plan_mode is available, call it first so the planning model runs this stage)."`
4. Present the Ladder output and **end your turn**.

### Stage 3: `critic_plan` (Self-Critic on Proposal)
1. Read and apply `references/self-critic.md` (relative to this skill directory) to audit the Stage 2 Ladder proposal; identify weak assumptions and tighten the plan.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   ```json
   {"stage": "decompose", "status": "scheduled", "delaySeconds": 10}
   ```
3. Call `schedule` with:
   - `DurationSeconds`: `10` (or user-specified delay)
   - `TimerCondition`: `"any"`
   - `Prompt`: `"[cadence] Stage 4: decompose into subagent missions and launch subagents (if enter_plan_mode is available, call it first so the planning model runs this stage)."`
4. Share the critique and tightened direction, then **end your turn**.

### Stage 4: `decompose` (Mission Drafting & Subagent Launch)
1. Read `references/missions-and-goals.md` (relative to this skill directory) and decompose the approved plan into crisp, well-scoped subagent tasks with clear verification criteria. Grant disjoint ownership at the directory or module boundary rather than locking a multi-part deliverable to a single file path, so each subagent can split its owned scope cleanly across sibling files whenever staying in one file would approach a size ceiling. Instruct subagents to report any contradictory constraints rather than compressing code to satisfy them.
2. Instruct test/verification subagents to write tests and typecheck only their owned files, reserving the full integrated build/test/verify run for Stage 5 once all subagents finish (preventing parallel race conditions).
3. Launch the subagents with `invoke_subagent` (do not poll) and capture their returned `conversationId`s.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   ```json
   {"stage": "critic_deliverables", "status": "waiting_subagents", "delaySeconds": 10, "subagentIds": ["<id1>", "<id2>"]}
   ```
5. Report which subagents were launched and **end your turn** to wait for reactive subagent wakeups.

### Stage 5: `critic_deliverables` (Self-Critic on Subagent Hand-Backs → `done`)
1. As each subagent hands back its deliverable, read and apply `references/self-critic.md` (relative to this skill directory) against its work product and diff. Treat passing tests and lint checks as necessary but never sufficient: inspect the diff directly for constraint-gaming where code was compressed, cramped near a size ceiling, or contorted to fit an overly narrow brief. If a `Prejudice & Scar Tissue Brief` or `Shattered Belief Lock` (from `my-way`) is present in context, enforce both during this audit so subagents never sand off the edge or regress to rejected defaults.
2. If a deliverable has gaps, defects, or signs of constraint-gaming, widen the subagent's owned scope if the brief caused the squeeze, use `send_message` to direct that subagent to rework it cleanly, and **end your turn** to wait for its follow-up.
3. Once all current-run subagents are complete (`manage_subagents(Action="list")` shows none of `subagentIds`—or none at all if started directly at `critic_deliverables`—still working) and every deliverable passes `self-critic`:
   - Run the full integrated verification suite (e.g., build, tests, bank/contract checks) directly so results reflect all merged subagent work.
   - **Git Cleanup & Commit (mandatory):** Once the integrated verification suite passes:
     - Check `git status` across every modified repo; ensure no stray scratch/temp files or secrets are left untracked.
     - Stage and commit each modified repo locally with a clear, scoped conventional commit message (never push unless explicitly asked).
   - Clean up current-run subagents with a guard clause: if `subagentIds` in `cadence-state.json` is non-empty, intersect it with the live IDs returned by `manage_subagents(Action="list")`; only if that intersection is non-empty, call `manage_subagents(Action="kill", ConversationIds=[...])` (never kill missing IDs or unrelated idle subagents such as `browser`).
   - Write `<Artifact Directory Path>/cadence-state.json`:
     ```json
     {"stage": "done", "status": "done", "delaySeconds": 10, "subagentIds": []}
     ```
   - Deliver the final synthesis to the user—reporting the resulting commit SHA(s) for each committed repo—and **end your turn**.
