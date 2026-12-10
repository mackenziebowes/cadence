# Changelog

All notable changes to `cadence` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.0] - 2026-12-10

### Added

- First-class `"waiting_user"` hard-pause status in `hooks/stop-guard.sh`, `hooks/cc-stop-guard.sh`, and `skills/cadence/references/runtimes.md` so workflow stages that intentionally pause for a user reply stop cleanly without triggering the stop guard.
- `recon` workflow (`read-intent` → hard-pause for user reply → `dispatch-fleet` → `synthesize-calls`) for analytical/syntopical intent alignment, parallel read-only ground-truth checkers + strictly decoupled orthogonal Ladder climbers, and decision-call synthesis with build/interview next-step handoff.
- `lens` workflow (`define-lens` → `naive-draft` → `scan-for-dumbs` → `lock-section`) for anti-genre world-modeling subprocesses.
- Hook tests in `tests/hooks.sh` covering `/cadence recon` initialization and `waiting_user` stop-guard allowance.

### Changed

- Updated `copy` workflow to reference `lens` for single-lens world-modeling subprocesses.
- Synced `.claude-plugin/plugin.json`, `plugin.json`, `SKILL.md`, and `README.md` with all ten workflows.

## [1.1.0] - 2026-12-09

### Added

- Claude Code plugin support (`.claude-plugin/plugin.json`, `hooks/cc-state-dir.sh`, `hooks/cc-stop-guard.sh`, per-subagent state directories, and `tests/hooks.sh`).
- Harness-neutral workflow definitions via `skills/cadence/references/runtimes.md` and `tests/neutral.sh`.
- Hook-driven workflow initialization for named `/cadence <workflow>` invocations (including punctuated and capitalized names).
- `copy` workflow for isolated UI and landing-page copywriting.

## [1.0.0]

### Added

- Fractal, self-extending multi-turn workflow router (`ambition`, `dispatch`, `build`, `debug`, `ratchet`, `inventory`, `extend`) with `turn.stop` isolation across coordinator and subagent turns.

## [0.3.0]

### Added

- Initial public release of `cadence`.
