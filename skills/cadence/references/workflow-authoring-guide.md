# Workflow Authoring Guide (Self-Extension Spec)

Use this guide whenever adding a new workflow to `cadence` (via `/cadence extend` or manually).

## 1. Decision Gate: `cadence` Workflow vs. Separate Plugin

Add a workflow to `cadence` **only** if it is **domain-agnostic** (applicable across any repo or stack).
Create a **separate project-scoped plugin** instead (like `ui-pottery` or `occipital-studio`) when the workflow requires:
- Domain-specific AST linters, generators, or binaries.
- Per-repo mounting via `<repo>/.agents/plugins.json`.
- Heavy reference catalogs specific to one medium (UI juice, image pipelines, etc.).

## 2. The 6 Authoring Invariants

1. **One cognitive gradient per stage:** Never mix divergent ideation with critique, invention with cleanup, or diff auditing with final shipping/commits.
2. **Explicit `turn.stop` boundary after every stage:** Every stage ends by handing off the turn as `references/runtimes.md` describes: update `<Artifact Directory Path>/cadence-state.json` with the next stage and a `nextPrompt`, then end the turn immediately. Name neutral steps only; never name one harness's tools in a workflow file.
3. **Fractal delegation:** Any coordinator stage that launches subagents must instruct each subagent to run a child workflow (`/cadence build`, `/cadence debug`, or a domain plugin like `/ui-pottery`) rather than one-shotting implementation.
4. **Separate critique from shipping:** Never collapse `critic_deliverables` and `integrate_and_ship` into one stage. Auditing diffs + driving rework is one cognitive mode; running integrated verification, cleaning git, committing, and tearing down subagents is another.
5. **Planning-model escalation:** Explicitly mark high-cognition stages (`ladder`, `critic_plan`, `decompose`, `critic_deliverables`, `root-cause`, `define-rhythm`, `self-critic`) as *(planning stage)*; `references/runtimes.md` says what that means in each harness.
6. **Clean termination:** The final stage sets `"stage": "done", "status": "done"` in `cadence-state.json`.
7. **Human-held prompts (anti-memory-ratcheting):** Follow `references/skill-editing-process.md`—prefer code gates over prose rules, prune stale instructions, and always draft skill/workflow edits for manual human review (via editor or chat) before finalizing.

## 3. Workflow Markdown Template

```markdown
# Workflow: `<name>` *(<short subtitle>)*

**Purpose:** <1-sentence goal.>

**Stages:** `<s1>` → `turn.stop` → `<s2>` → `turn.stop` → `done`

---

## Stage 1: `<s1>` *(planning stage, if high-cognition)*
1. <Single-goal instructions.>
2. Update `cadence-state.json`:
   `{"workflow": "<name>", "stage": "<s2>", "status": "scheduled", "nextPrompt": "<what stage <s2> does>"}`
3. Hand off the turn (see `references/runtimes.md`) and **end your turn**.

## Stage 2: `<s2>`
1. <Final stage instructions.>
2. Update `cadence-state.json`:
   `{"workflow": "<name>", "stage": "done", "status": "done"}`
```

## 4. Registration Checklist

- [ ] Add `skills/cadence/references/workflows/<name>.md`.
- [ ] Add a row to the Workflow Router table in `skills/cadence/SKILL.md`.
- [ ] Update `README.md` (and `plugin.json` `suggestedPrompts` if it is a primary workflow).
- [ ] Smoke-test `hooks/stop-guard.sh` (Antigravity) with a payload using `"workflow": "<name>"`, and run `tests/hooks.sh` (Claude Code).
