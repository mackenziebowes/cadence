# Runtimes

Cadence's workflow files name neutral steps. This file maps each step to the tools of the harness you are running in. Work out your harness once from the tools you have: `schedule` and `invoke_subagent` mean Antigravity; `Agent` and `CronCreate` mean Claude Code.

| Neutral step | Antigravity | Claude Code |
| :--- | :--- | :--- |
| **State directory** (`<Artifact Directory Path>`) | Your artifact directory | The folder named in your context ("Cadence state directory for this agent"): `<project>/.cadence/<session_id>/`, or `<session_id>/<agent_id>/` for a worker |
| **Hand off the turn** with `nextPrompt` | Write the state file, then call `schedule` (`DurationSeconds`: the state's `delaySeconds`, default 10; `TimerCondition: "any"`; `Prompt`: `"[cadence] <workflow> stage <stage>: <nextPrompt>"`), then end your turn | Write the state file with `"status": "scheduled"` and `nextPrompt`, then end your turn. Call no scheduling tool: the Stop hook hands you the next stage at once |
| **Wait a real length of time** (rare; only when a stage must wait for something outside the session) | `schedule` with that duration | `CronCreate`, one-shot, at least 1 minute out, not on :00 or :30 |
| **Launch subagents** | `invoke_subagent`; capture each `conversationId` | `Agent` with `subagent_type: "cadence:worker"` and `run_in_background: true`; capture each `agentId`. Workers get their own state folder and stop guard |
| **Message a subagent** | `send_message` with its `conversationId` | `SendMessage` to its `agentId` |
| **Planning stage** | If `enter_plan_mode` is available and plan mode is off, call it first; the planning model hands back via `exit_plan_mode` | Do not call `EnterPlanMode`: leaving plan mode needs the user's approval and would stall the workflow. Hold the stage to its gradient instead: read, think, and write only the stage's own artifact. No code edits |

## Handing off the turn

Every stage ends the same way:

1. Write `cadence-state.json` with the next `stage`, `"status": "scheduled"`, and `nextPrompt`: one line telling the next turn what to do.
2. Do your harness's part from the table above.
3. Summarize the stage you finished and end your turn. Call no more tools.

Use `"status": "waiting_subagents"` instead of `"scheduled"` when the next turn should start from subagents reporting back; write no `nextPrompt` then.

Use `"status": "waiting_user"` when a stage intentionally hard-pauses for a user reply; write no `nextPrompt` and do not schedule a timer.

## Claude Code specifics

- The Stop hook sets `status` to `"running"` when it hands you a stage. Stopping while `running` reads as a stall, and the hook sends you back once.
- Background subagents report back as new turns on their own. Do not poll them.
- `.cadence/` holds per-session state. Suggest adding it to the project's `.gitignore`.
