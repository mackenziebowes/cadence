# Cadence

A self-contained, MIT-licensed Antigravity plugin for un-diffused multi-turn problem solving and execution.

Cadence separates five distinct cognitive modes into dedicated turns with intentional `turn.stop` pauses (`schedule` timer + reactive subagent wakeups) and a `Stop` hook guard (`hooks/stop-guard.sh`), so your model never crams product discovery, ambitious ideation, self-critique, and coding into one smeared turn:

1. `jbtd` — Build a Jobs-To-Be-Done grid (`references/jbtd-grid.md`)
2. `ladder` — Climb `the-ladder` up to Move 37 (`references/the-ladder.md`)
3. `critic_plan` — Audit the proposal with `self-critic` (`references/self-critic.md`)
4. `decompose` — Draft crisp subagent missions (`references/missions-and-goals.md`) and launch subagents
5. `critic_deliverables` — Review hand-backs with `self-critic`, run integrated verification, commit locally, and finish

All four stage guides are bundled directly inside `skills/cadence/references/`, so installing `cadence` works out of the box with zero extra skills.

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

- Start from the beginning: `/cadence <problem statement>`
- Start at any stage (for example, after an approved plan): `/cadence decompose`, `/cadence ladder`, `/cadence critic_plan`, or `/cadence critic_deliverables`.
- Every scheduled pause defaults to 10 seconds with `TimerCondition: "any"`, so you can interrupt and steer at any boundary.
