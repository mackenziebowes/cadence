# Workflow: `build` *(Fractal Worker & Standalone Module Rhythm)*

**Purpose:** Implement a module or subagent mission cleanly without smearing invention, structural cleanup, critique, and repair into one turn.

**Stages:** `make-it-exist` → `turn.stop` → `self-clean-up` → `turn.stop` → `self-critic` → `turn.stop` → `self-repair` → `done`

---

## Stage 1: `make-it-exist`
1. Implement the requested behavior inside your owned scope so it compiles and works end-to-end. Focus 100% on correctness and behavior; do not over-polish prematurely.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "self-clean-up", "status": "scheduled", "nextPrompt": "split helpers, eliminate duplication, and check naming/types."}`
3. Hand off the turn (see `references/runtimes.md`) and **end your turn**.

## Stage 2: `self-clean-up`
1. Refactor for clarity: extract duplicated logic into shared helpers, keep functions small with shallow nesting, ensure clean module boundaries and docstrings where appropriate.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "self-critic", "status": "scheduled", "nextPrompt": "audit implementation against requirements and edge cases (planning stage)."}`
3. Hand off the turn (see `references/runtimes.md`).
4. **End your turn**.

## Stage 3: `self-critic` *(planning stage)*
1. Read and apply `references/primitives/self-critic.md` against your diff and owned tests. Check for edge cases, silent fallbacks, or constraint-gaming.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "self-repair", "status": "scheduled", "nextPrompt": "fix all defects from self-critic and run scoped tests/typecheck."}`
3. Hand off the turn (see `references/runtimes.md`).
4. **End your turn**.

## Stage 4: `self-repair`
1. Fix every defect identified in `self-critic`.
2. Run scoped tests and typechecks on your owned files (do not run repo-wide integration if running as a parallel subagent; report clearly if any check is scoped).
3. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "build", "stage": "done", "status": "done"}`
4. Report the summary and verification results, then **end your turn**.
