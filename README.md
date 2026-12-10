# Cadence

A self-contained, MIT-licensed plugin for Antigravity and Claude Code, for **fractal, self-extending multi-turn workflow routing** with `turn.stop` isolation.

Cadence separates distinct cognitive modes into dedicated turns with intentional `turn.stop` pauses (a turn handoff or reactive subagent wakeups) and a `Stop` hook guard, applied recursively to both the coordinator and every subagent it spawns (each subagent gets its own `<Artifact Directory Path>/cadence-state.json`):

| Workflow | Purpose | Stages |
| :--- | :--- | :--- |
| **`ambition`** *(default)* | Discovery → ambitious ideation → fractal execution → ship | `jbtd` → `ladder` → `critic_plan` → `decompose` → `critic_deliverables` → `integrate_and_ship` |
| **`dispatch`** | Approved plan → fractal execution → ship | `decompose` → `critic_deliverables` → `integrate_and_ship` |
| **`build`** | Fractal worker rhythm (also standalone) | `make-it-exist` → `self-clean-up` → `self-critic` → `self-repair` |
| **`debug`** | Surgical bug/incident investigation | `reproduce` → `root-cause` → `fix` → `self-critic` → `verify` |
| **`ratchet`** | Outward-fractal anti-entropy & structural guard loop | `inventory-bugs` → `bug-taxonomy` → `bug-domain-modelling` → `bug-guard` → `cleanup` |
| **`inventory`** | Recursive MECE bug-inventory across 6 verticals | `map-verticals` → `audit-vertical` → `consolidate-inventory` |
| **`copy`** | Isolated UI & landing-page copywriting & detox | `voc` → `positioning` → `beat-map` → `angle-divergence` → `cut-and-detox` → `skeptic-audit` → `copy-repair` → `wire-ui` |
| **`lens`** | Anti-genre world-modeling subprocess per analytical/VoC lens | `define-lens` → `naive-draft` → `scan-for-dumbs` → `lock-section` |
| **`recon`** | Analytical alignment, parallel scout fleet + orthogonal Ladder synthesis | `read-intent` → `dispatch-fleet` → `synthesize-calls` |
| **`extend`** | Author and register a new workflow in `cadence` | `define-rhythm` → `author-workflow` → `self-critic` → `self-repair` |

All shared stage primitives live in `skills/cadence/references/primitives/`, workflows live in `skills/cadence/references/workflows/`, and self-extension rules live in `skills/cadence/references/workflow-authoring-guide.md`. Workflows name neutral steps; `skills/cadence/references/runtimes.md` maps them to each harness's tools.

## Requirements

- [Antigravity](https://www.mackenziebowes.com/tools/cadence) or [Claude Code](https://code.claude.com)
- `bash` and `jq` (used by the hooks)

## Install

### Clone from GitHub (Antigravity)

```bash
mkdir -p ~/.gemini/config/plugins
git clone https://github.com/mackenziebowes/cadence ~/.gemini/config/plugins/cadence
```

### Clone from GitHub (Claude Code)

Clone into your skills folder, and Claude Code loads it as a plugin in every session:

```bash
mkdir -p ~/.claude/skills
git clone https://github.com/mackenziebowes/cadence ~/.claude/skills/cadence
```

Or load a checkout for one session with `claude --plugin-dir /path/to/cadence`. Update with `git pull`, then `/reload-plugins` in a running session.

### Download & unpack (zero-git, Antigravity)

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
- Single-lens world-modeling (`lens`): `/cadence lens <lens name>`
- Intent alignment & scout fleet (`recon`): `/cadence recon <request>`
- Add a new workflow (`extend`): `/cadence extend <new workflow idea>`
- On Antigravity, every scheduled pause defaults to 10 seconds with `TimerCondition: "any"`, so you can interrupt and steer at any boundary.

## Claude Code notes

- **Command name:** the skill is `/cadence:cadence`. Plain `/cadence` also works when no other command uses that name.
- **Turn handoffs are immediate.** Claude Code's schedulers work in whole minutes, so cadence hands each stage to the next through its Stop hook instead of a timer. Press `Esc` to interrupt between stages.
- **The hook starts the workflow.** When you name a workflow (`/cadence debug ...`), the hook writes the first stage's state itself, so a turn that skips the workflow gets sent back. If you don't name one, Claude picks it.
- **State** lives in `<project>/.cadence/<session_id>/`, and each worker subagent gets `<session_id>/<agent_id>/`. Add `.cadence/` to your project's `.gitignore`.
- **Subagents:** `ambition` and `dispatch` start `cadence:worker` subagents, so they need the `Agent` tool. If your settings deny `Agent`, use the single-agent workflows (`build`, `debug`, `inventory`, `ratchet`, `copy`, `extend`).
- **No plan mode.** Leaving plan mode needs your approval, which would stall an unattended workflow, so planning stages hold themselves to read-and-write-the-plan instead.
- **Context cost:** the hooks add context only when cadence is running. Other sessions and other subagents get nothing.
- **Tests:** `tests/hooks.sh` feeds recorded hook input into the hook scripts; `tests/neutral.sh` checks that workflow files name no harness's tools.
