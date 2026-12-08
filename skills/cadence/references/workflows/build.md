# Workflow: `build` *(Fractal Worker & Standalone Module Rhythm)*

**Purpose:** Implement a module or subagent mission cleanly without smearing invention, structural cleanup, critique, and repair into one turn.

**Stages:** `make-it-exist` → `turn.stop` → `self-clean-up` → `turn.stop` → `self-critic` → `turn.stop` → `self-repair` → `done`

---

## Stage 1: `make-it-exist`
1. Implement the requested behavior inside your owned scope so it compiles and works end-to-end. Focus 100% on correctness and behavior; do not over-polish prematurely.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "self-clean-up", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] build stage self-clean-up: split helpers, eliminate duplication, and check naming/types."`) and **end your turn**.

## Stage 2: `self-clean-up`
1. Refactor for clarity: extract duplicated logic into shared helpers, keep functions small with shallow nesting, ensure clean module boundaries and docstrings where appropriate.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "self-critic", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] build stage self-critic: audit implementation against requirements and edge cases (call enter_plan_mode first if available)."`).
4. **End your turn**.

## Stage 3: `self-critic` *(call `enter_plan_mode` first if available)*
1. Read and apply `references/primitives/self-critic.md` against your diff and owned tests. Check for edge cases, silent fallbacks, or constraint-gaming.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "self-repair", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] build stage self-repair: fix all defects from self-critic and run scoped tests/typecheck."`).
4. **End your turn**.

## Stage 4: `self-repair`
1. Fix every defect identified in `self-critic`.
2. Run scoped tests and typechecks on your owned files (do not run repo-wide integration if running as a parallel subagent; report clearly if any check is scoped).
3. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "done", "status": "done", "delaySeconds": 10}`
4. Report the summary and verification results, then **end your turn**.
