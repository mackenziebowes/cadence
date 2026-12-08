# Workflow: `ratchet` *(Outward-Fractal Anti-Entropy Loop)*

**Purpose:** Turn bugs discovered inside a codebase into permanent structural denials (repo linters, type/schema contracts, project-local AST checks, skills, or `cadence` itself) *before* fixing them, so future sessions never pay for the same bug class twice.

**Stages:** `inventory-bugs` → `turn.stop` → `bug-taxonomy` → `turn.stop` → `bug-domain-modelling` → `turn.stop` → `bug-guard` → `turn.stop` → `cleanup` → `done`

---

## Stage 1: `inventory-bugs`
1. Produce `<Artifact Directory Path>/bug-inventory.md` by delegating to `/cadence inventory` (either launch a `research` subagent running `/cadence inventory` or run its MECE vertical loop in its own artifact context).
2. Wait for `bug-inventory.md` to complete, then write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ratchet", "stage": "bug-taxonomy", "status": "scheduled", "delaySeconds": 10}`
3. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ratchet stage bug-taxonomy: cluster bug-inventory.md into recurring structural families (call enter_plan_mode first if available)."`).
4. **End your turn**.

## Stage 2: `bug-taxonomy` *(call `enter_plan_mode` first if available)*
1. Read `<Artifact Directory Path>/bug-inventory.md`.
2. Cluster individual findings into recurring **structural bug families** (e.g., silent fallback defaults, cross-runtime schema drift, unguarded state transitions, oversized coupled handlers) rather than treating them as isolated typos.
3. Persist the taxonomy into `<Artifact Directory Path>/bug-taxonomy.md`.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ratchet", "stage": "bug-domain-modelling", "status": "scheduled", "delaySeconds": 10}`
5. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ratchet stage bug-domain-modelling: model the root mechanism making each bug family possible (call enter_plan_mode first if available)."`).
6. **End your turn**.

## Stage 3: `bug-domain-modelling` *(call `enter_plan_mode` first if available)*
1. For each family in `bug-taxonomy.md`, model **what makes that failure possible** in the current codebase/tooling (e.g., missing lint rule, unvalidated boundary type, missing schema contract, missing `cadence` stage, or ambiguous skill instruction).
2. **Code-Gate First:** Strongly prioritize **code gates** over piling prose rules onto skills/prompts:
   - Existing repo linter/typechecker (`biome` + `tsc --noEmit` for TS/JS, `cargo clippy -- -D warnings` for Rust, `golangci-lint` + `go vet` for Go, `ruff` + `pyright` for Python, or any custom linter already wired into `lint`/CI)
   - Project-local AST/architecture check scripts for repo-specific structural invariants
   - Type/schema contracts and harness hooks
3. **Unratchet check:** Identify any existing stale or overly restrictive guards causing ossification or false friction that should be pruned or simplified.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ratchet", "stage": "bug-guard", "status": "scheduled", "delaySeconds": 10}`
5. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ratchet stage bug-guard: encode structural denials into repo linters, types, or human-reviewed skills."`).
6. **End your turn**.

## Stage 4: `bug-guard` *(Outward Fractal Vector)*
1. Implement the structural **code** guards decided in Stage 3 **before** fixing the repo's bugs:
   - Enable or tighten rules in the repo's linter/typechecker (or add a project-local AST/architecture check wired into `lint`/CI),
   - Tighten type/schema contracts (discriminated unions, Zod, Rust/TS types),
   - Prune any stale guards flagged in Stage 3.
2. **Human-Held Prompts:** If any change touches a skill or `cadence` prose (including via `/cadence extend`), follow `references/skill-editing-process.md`—draft the diff and present it to the human (via editor or chat) for manual review before finalizing.
3. Run the new guards against the target repo to confirm they **catch** the inventoried bug families.
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ratchet", "stage": "cleanup", "status": "scheduled", "delaySeconds": 10}`
5. Call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] ratchet stage cleanup: fix the inventoried bugs under the new guards and verify."`).
6. **End your turn**.

## Stage 5: `cleanup`
1. Fix the inventoried bugs in `bug-inventory.md` (for multi-module fixes, delegate via `/cadence dispatch` / `/cadence build` so workers run under the new guards).
2. Run the full verification suite + the newly added linters/guards and confirm everything passes with zero violations.
3. Check `git status` across modified repos and commit locally with scoped conventional commits (never push unless explicitly asked).
4. Write `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "ratchet", "stage": "done", "status": "done", "delaySeconds": 10}`
5. Present the new guards, fixed bug families, and commit SHA(s), then **end your turn**.
