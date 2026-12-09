# Workflow: `inventory` *(Recursive MECE Bug-Inventory Loop)*

**Purpose:** Produce an exhaustive, evidence-backed bug inventory across all 6 MECE software verticals using `turn.stop` isolation (or parallel read-only subagents), usable standalone or invoked by `ratchet`.

**Stages:** `map-verticals` → `turn.stop` → `audit-vertical` *(repeats per vertical)* → `turn.stop` → `consolidate-inventory` → `done`

---

## The 6 MECE Software Verticals

1. **`data-and-contracts`** — Schemas, DB migrations, wire serialization, cross-runtime drift (SQL/Rust/TS/Zod).
2. **`state-and-control-flow`** — State machines, async races, concurrency, idempotency, retries, impossible states, silent fallbacks.
3. **`boundaries-and-security`** — Auth/authz, untrusted inputs, external API failures, secrets, CORS/CSP, blast-radius isolation.
4. **`surface-and-interaction`** — UI/CLI ergonomics, empty/error/loading states, accessibility, CLS, modal-human legibility.
5. **`operations-and-delivery`** — Build, deploy, env/config drift, observability/logging, rollback, runaway compute/AI spend.
6. **`structure-and-entropy`** — Dead code, duplication, tangled dependencies, oversized files, constraint-gaming, stale tests/docs.

---

## Stage 1: `map-verticals` *(planning stage)*
1. Map each of the 6 MECE verticals to concrete modules/directories/files in the target repo. If a vertical is genuinely N/A (e.g., `surface-and-interaction` in a headless library), record it explicitly as `N/A` with a 1-line reason.
2. Initialize `<Artifact Directory Path>/bug-inventory.md` with:
   ```markdown
   # Bug Inventory

   | ID | Vertical | Location | Failure Mode | Severity | Evidence |
   | :--- | :--- | :--- | :--- | :--- | :--- |
   ```
3. Choose execution mode:
   - **Sequential `turn.stop`:** Populate `pendingVerticals` with the applicable verticals in `<Artifact Directory Path>/cadence-state.json`:
     `{"workflow": "inventory", "stage": "audit-vertical", "status": "scheduled", "pendingVerticals": ["data-and-contracts", "..."], "nextPrompt": "audit the next vertical in pendingVerticals."}`
     Hand off the turn (see `references/runtimes.md`).
   - **Parallel fan-out (for large repos):** Launch read-only `research` subagents with disjoint vertical ownership, store their IDs in `subagentIds`, and set `"status": "waiting_subagents"`.
4. **End your turn**.

## Stage 2: `audit-vertical`
1. Audit **only** the first vertical in `pendingVerticals` (or collect subagent hand-backs if fanned out). Apply `references/primitives/self-critic.md` rigorously—do not fix bugs yet; only verify and record real failure modes with exact file/line evidence.
2. Append verified findings to `<Artifact Directory Path>/bug-inventory.md`.
3. Pop the completed vertical from `pendingVerticals`:
   - If `pendingVerticals` is **non-empty**:
     - Write `<Artifact Directory Path>/cadence-state.json` with `"stage": "audit-vertical", "status": "scheduled"`, the remaining `pendingVerticals`, and `"nextPrompt": "audit the next vertical in pendingVerticals."`.
     - Hand off the turn (see `references/runtimes.md`) and **end your turn**.
   - If `pendingVerticals` is **empty**:
     - Write `<Artifact Directory Path>/cadence-state.json` with `"stage": "consolidate-inventory", "status": "scheduled", "pendingVerticals": [], "nextPrompt": "deduplicate findings and verify MECE coverage (planning stage)."`.
     - Hand off the turn (see `references/runtimes.md`).
     - **End your turn**.

## Stage 3: `consolidate-inventory` *(planning stage)*
1. Deduplicate any overlapping findings across `<Artifact Directory Path>/bug-inventory.md` and verify zero un-audited seams remain across all 6 verticals.
2. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "inventory", "stage": "done", "status": "done", "pendingVerticals": []}`
3. Present the finalized `bug-inventory.md` summary and **end your turn**.
