---
name: cadence
description: >-
  Fractal, self-extending multi-turn workflow router with turn.stop isolation
  across coordinator and subagent turns. Routes to eight workflows (`ambition`,
  `dispatch`, `build`, `debug`, `ratchet`, `inventory`, `copy`, `extend`) and ships
  self-extension guidelines so agents can author new workflows. Use when
  invoking /cadence or running any structured multi-turn workflow.
---

# Cadence Workflow Router

Cadence separates distinct cognitive modes into dedicated turns with intentional `turn.stop` pauses (`schedule` timer + reactive subagent wakeups) so reasoning and tool effort never smear across conflicting goals.

## Workflow Router

Classify the request (or read the explicit `/cadence <workflow>` argument) and load **only** the matching workflow file under `references/workflows/`:

| Workflow | When to Use | Stages | Reference |
| :--- | :--- | :--- | :--- |
| **`ambition`** *(default)* | Open-ended problem needing discovery, ambitious ideation, and fractal execution | `jbtd` → `ladder` → `critic_plan` → `decompose` → `critic_deliverables` → `integrate_and_ship` | `references/workflows/ambition.md` |
| **`dispatch`** | Approved plan already in context (e.g., post-`my-way` or user-approved spec) | `decompose` → `critic_deliverables` → `integrate_and_ship` | `references/workflows/dispatch.md` |
| **`build`** | Standalone module implementation or fractal subagent worker rhythm | `make-it-exist` → `self-clean-up` → `self-critic` → `self-repair` | `references/workflows/build.md` |
| **`debug`** | Bug or incident investigation and verified fix | `reproduce` → `root-cause` → `fix` → `self-critic` → `verify` | `references/workflows/debug.md` |
| **`ratchet`** | Outward-fractal anti-entropy loop: inventory bugs → taxonomy → model root cause → encode structural guards (`linters`/`types`/`skills`/`cadence`) → fix | `inventory-bugs` → `bug-taxonomy` → `bug-domain-modelling` → `bug-guard` → `cleanup` | `references/workflows/ratchet.md` |
| **`inventory`** | Recursive MECE bug-inventory across 6 software verticals (standalone or called by `ratchet`) | `map-verticals` → `audit-vertical` *(per vertical)* → `consolidate-inventory` | `references/workflows/inventory.md` |
| **`copy`** | Isolated UI & landing-page copywriting, anti-tic detox, and skeptic audit | `voc` → `positioning` → `beat-map` → `angle-divergence` → `cut-and-detox` → `skeptic-audit` → `copy-repair` → `wire-ui` | `references/workflows/copy.md` |
| **`extend`** | Author and add a new reusable workflow to `cadence` itself | `define-rhythm` → `author-workflow` → `self-critic` → `self-repair` | `references/workflows/extend.md` |

All shared stage primitives live under `references/primitives/` (`jbtd-grid.md`, `the-ladder.md`, `self-critic.md`, `missions-and-goals.md`). Self-extension rules live in `references/workflow-authoring-guide.md` and `references/skill-editing-process.md`.

## State File

Store per-conversation workflow state at:

```text
<Artifact Directory Path>/cadence-state.json
```

Schema:

```json
{
  "workflow": "ambition | dispatch | build | debug | ratchet | inventory | copy | extend",
  "stage": "<current stage> | done",
  "status": "running | scheduled | waiting_subagents | done",
  "delaySeconds": 10,
  "subagentIds": [],
  "pendingVerticals": []
}
```

## Fractal Subagent Isolation (Bidirectional)

Every subagent receives its own `<Artifact Directory Path>`, so each subagent writes its own `cadence-state.json` and is guarded independently by `hooks/stop-guard.sh` with zero state collisions:
- **Inward fractal:** When `ambition` or `dispatch` decomposes work in `decompose`, instruct each subagent to execute a child workflow (`/cadence build`, `/cadence debug`, `/cadence inventory`, or a domain router like `/ui-pottery`) instead of one-shotting implementation.
- **Outward fractal:** When `ratchet` discovers recurring bug families, `bug-guard` propagates upward to mutate repo linters, type contracts, skills, or `cadence` itself (via `/cadence extend`) *before* `cleanup` fixes the code.

## Mandatory `turn.stop` Rule

**Never execute two stages in the same turn.** After completing the current stage:
1. Update `<Artifact Directory Path>/cadence-state.json` to the next stage with `"status": "scheduled"` (or `"waiting_subagents"` when waiting on launched subagents).
2. Call `schedule` with `DurationSeconds: 10` (or user-specified delay), `TimerCondition: "any"`, and a concise prompt naming the next workflow and stage.
3. Summarize the completed stage and **end your turn immediately** (call no more tools).

## Planning-Model Escalation Rule

Scheduled timer wakeups resume on the execution model when dual-model Plan/Execute mode is active. For high-cognition stages (`ladder`, `critic_plan`, `decompose`, `critic_deliverables`, `root-cause`, `map-verticals`, `consolidate-inventory`, `bug-taxonomy`, `bug-domain-modelling`, `define-rhythm`, `self-critic`):
- If `enter_plan_mode` is available and plan mode is off on wakeup, call `enter_plan_mode` immediately as your first action so the planning model runs the stage and hands execution back via `exit_plan_mode`.
- If `enter_plan_mode` is not present, proceed directly with the stage.
