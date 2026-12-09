# Cadence

A self-contained, MIT-licensed Antigravity plugin for **fractal, self-extending multi-turn workflow routing** with `turn.stop` isolation.

Cadence separates distinct cognitive modes into dedicated turns with intentional `turn.stop` pauses (`schedule` timer + reactive subagent wakeups) and a `Stop` hook guard (`hooks/stop-guard.sh`), applied recursively to both the coordinator and every subagent it spawns (each subagent gets its own `<Artifact Directory Path>/cadence-state.json`):

| Workflow | Purpose | Stages |
| :--- | :--- | :--- |
| **`ambition`** *(default)* | Discovery → ambitious ideation → fractal execution → ship | `jbtd` → `ladder` → `critic_plan` → `decompose` → `critic_deliverables` → `integrate_and_ship` |
| **`dispatch`** | Approved plan → fractal execution → ship | `decompose` → `critic_deliverables` → `integrate_and_ship` |
| **`build`** | Fractal worker rhythm (also standalone) | `make-it-exist` → `self-clean-up` → `self-critic` → `self-repair` |
| **`debug`** | Surgical bug/incident investigation | `reproduce` → `root-cause` → `fix` → `self-critic` → `verify` |
| **`ratchet`** | Outward-fractal anti-entropy & structural guard loop | `inventory-bugs` → `bug-taxonomy` → `bug-domain-modelling` → `bug-guard` → `cleanup` |
| **`inventory`** | Recursive MECE bug-inventory across 6 verticals | `map-verticals` → `audit-vertical` → `consolidate-inventory` |
| **`copy`** | Isolated UI & landing-page copywriting & detox | `voc` → `positioning` → `beat-map` → `angle-divergence` → `cut-and-detox` → `skeptic-audit` → `copy-repair` → `wire-ui` |
| **`extend`** | Author and register a new workflow in `cadence` | `define-rhythm` → `author-workflow` → `self-critic` → `self-repair` |

All shared stage primitives live in `skills/cadence/references/primitives/`, workflows live in `skills/cadence/references/workflows/`, and self-extension rules live in `skills/cadence/references/workflow-authoring-guide.md`.

## Requirements

- [Antigravity](https://www.mackenziebowes.com/tools/cadence) (uses `schedule`, `invoke_subagent`, `enter_plan_mode`, and `Stop` hooks)
- `bash` and `jq` (used by `hooks/stop-guard.sh`)

## Install

### Clone from GitHub (Antigravity)

```bash
mkdir -p ~/.gemini/config/plugins
git clone https://github.com/mackenziebowes/cadence ~/.gemini/config/plugins/cadence
```

### Download & unpack (zero-git)

```bash
mkdir -p ~/.gemini/config/plugins/cadence
curl -fsSL https://www.mackenziebowes.com/downloads/cadence.tar.gz \
  | tar -xz -C ~/.gemini/config/plugins/cadence
```

### Local symlink (from a checkout)

```bash
mkdir -p ~/.gemini/config/plugins
ln -sfn "$(pwd)" ~/.gemini/config/plugins/cadence
```

## Usage

- Default (`ambition`): `/cadence <problem statement>` or `/cadence ambition <problem statement>`
- Approved plan (`dispatch`): `/cadence dispatch`
- Standalone module (`build`): `/cadence build <task>`
- Bug hunt (`debug`): `/cadence debug <symptom>`
- Anti-entropy ratchet (`ratchet`): `/cadence ratchet`
- MECE bug inventory (`inventory`): `/cadence inventory`
- UI & landing-page copy (`copy`): `/cadence copy <surface>`
- Add a new workflow (`extend`): `/cadence extend <new workflow idea>`
- Every scheduled pause defaults to 10 seconds with `TimerCondition: "any"`, so you can interrupt and steer at any boundary.
