# Adding or Editing Skills (Human-Held Prompts)

Agents must never silently finalize self-written prompt or skill edits. Unreviewed prompt accumulation causes **memory ratcheting** (rules only ever tighten), **padding**, **security spazz out**, and **ossification**.

Follow this 4-step process whenever adding or editing a skill or `cadence` workflow:

## 1. Code-Gate First Check
Before adding prose to any skill, check whether the invariant belongs in **code** instead:
- Existing repo linter/typechecker (`biome` + `tsc --noEmit` for TS/JS, `cargo clippy -- -D warnings` for Rust, `golangci-lint` + `go vet` for Go, `ruff` + `pyright` for Python, or any custom repo linter already wired into `lint`/CI)
- Project-local AST or architecture check scripts for repo-specific structural invariants
- Type or schema contracts (discriminated unions, Zod, newtypes, cross-runtime schema generators)
- Deterministic harness hooks (`hooks/stop-guard.sh`)

Only put guidance in skill prose when a code gate cannot express it.

## 2. Unratchet / Prune Check
Scan the target skill (or sibling workflow) for stale, defensive, or redundant instructions that add friction without preventing real failures. Propose deleting or simplifying those lines alongside any addition.

## 3. Draft & Human Review Gate (Mandatory)
1. **Draft** the proposed skill/workflow text or diff—do not treat self-authored prompt changes as finalized until a human sees them.
2. **Present the draft** to the human using whatever method is most convenient for the session:
   - Open the drafted file in the user's preferred editor,
   - Share a reviewable spec/link, or
   - Display the exact draft or diff directly in chat.
3. **Pause for manual review** so the human can at least read, edit, or approve the skill text before it is finalized or committed.

## 4. Post-Approval Verification
Once the human approves or edits the draft:
1. Apply the finalized text and update any router table or README entries.
2. Run applicable smoke checks (e.g., `hooks/stop-guard.sh` for `cadence` workflows).
