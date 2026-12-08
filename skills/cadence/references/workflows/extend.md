# Workflow: `extend` *(Self-Extension Meta-Workflow)*

**Purpose:** Author and register a new domain-agnostic workflow inside `cadence` itself while enforcing all 6 authoring invariants.

**Stages:** `define-rhythm` → `turn.stop` → `author-workflow` → `turn.stop` → `self-critic` → `turn.stop` → `self-repair` → `done`

---

## Stage 1: `define-rhythm` *(call `enter_plan_mode` first if available)*
1. Read `references/workflow-authoring-guide.md`.
2. Run the **Decision Gate**: confirm the new workflow is domain-agnostic (if it needs domain AST linters, binaries, or per-repo scoping, abort `extend` and recommend a separate project-scoped plugin instead).
3. Lock the workflow name, single-goal stages, `turn.stop` transitions, and any high-cognition `enter_plan_mode` stages.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "extend", "stage": "author-workflow", "status": "scheduled", "delaySeconds": 10}`
5. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] extend stage author-workflow: write references/workflows/<name>.md and register it in SKILL.md and README.md."`).
6. **End your turn**.

## Stage 2: `author-workflow`
1. Read and follow `references/skill-editing-process.md` (Code-Gate First check, Unratchet check, and **Draft & Human Review Gate**).
2. Draft `skills/cadence/references/workflows/<name>.md` (following `references/workflow-authoring-guide.md`) and the Workflow Router diff for `skills/cadence/SKILL.md` (plus `README.md` / `plugin.json` `suggestedPrompts` if appropriate).
3. Present the drafted workflow and router diff to the human (via their preferred editor or directly in chat) so they can manually review and approve/edit the skill text before finalizing.
4. Once approved, write `cadence-state.json`:
   `{"workflow": "extend", "stage": "self-critic", "status": "scheduled", "delaySeconds": 10}`
5. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] extend stage self-critic: audit the new workflow against all 6 authoring invariants (call enter_plan_mode first if available)."`).
6. **End your turn**.

## Stage 3: `self-critic` *(call `enter_plan_mode` first if available)*
1. Audit the new workflow against `references/primitives/self-critic.md` and all 6 invariants in `references/workflow-authoring-guide.md` (single gradient per stage, `turn.stop` boundaries, fractal delegation if spawning subagents, separate critique from shipping, plan-mode markers, clean `done` termination).
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "extend", "stage": "self-repair", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] extend stage self-repair: fix any authoring gaps and smoke-test hooks/stop-guard.sh."`).
4. **End your turn**.

## Stage 4: `self-repair`
1. Fix every defect found in `self-critic`.
2. Smoke-test `hooks/stop-guard.sh` with a payload using `"workflow": "<name>"`.
3. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "extend", "stage": "done", "status": "done", "delaySeconds": 10}`
4. Report the new workflow and verification results, then **end your turn**.
