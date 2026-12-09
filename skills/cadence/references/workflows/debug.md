# Workflow: `debug` *(Surgical Bug & Incident Investigation)*

**Purpose:** Isolate a bug's root cause before touching code, then fix, critique, and verify cleanly.

**Stages:** `reproduce` → `turn.stop` → `root-cause` → `turn.stop` → `fix` → `turn.stop` → `self-critic` → `turn.stop` → `verify` → `done`

---

## Stage 1: `reproduce`
1. Reproduce the failure deterministically (minimal failing test, command, or log capture). Do not edit production code yet.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "debug", "stage": "root-cause", "status": "scheduled", "nextPrompt": "trace the failing path to its root cause (planning stage)."}`
3. Hand off the turn (see `references/runtimes.md`).
4. **End your turn**.

## Stage 2: `root-cause` *(planning stage)*
1. Trace the exact state/data flow from symptom to root cause. Identify whether the fix is local or reveals a broader invariant gap.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "debug", "stage": "fix", "status": "scheduled", "nextPrompt": "apply the minimal root-cause fix and add a regression test."}`
3. Hand off the turn (see `references/runtimes.md`).
4. **End your turn**.

## Stage 3: `fix`
1. Apply the root-cause fix and add/update a regression test covering the reproduction.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "debug", "stage": "self-critic", "status": "scheduled", "nextPrompt": "audit the fix for side effects or masked failures (planning stage)."}`
3. Hand off the turn (see `references/runtimes.md`).
4. **End your turn**.

## Stage 4: `self-critic` *(planning stage)*
1. Read and apply `references/primitives/self-critic.md` to the fix diff: check for masked errors, sibling call sites, and edge cases.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "debug", "stage": "verify", "status": "scheduled", "nextPrompt": "run full relevant test suite and finalize."}`
3. Hand off the turn (see `references/runtimes.md`).
4. **End your turn**.

## Stage 5: `verify`
1. Fix any issues surfaced in `self-critic`, then run the full relevant test suite and confirm the reproduction passes.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "debug", "stage": "done", "status": "done"}`
3. Report root cause, fix, and test output, then **end your turn**.
