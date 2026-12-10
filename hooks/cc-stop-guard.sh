#!/usr/bin/env bash
# Claude Code Stop and SubagentStop hook for cadence.
#
# State lives in <project>/.cadence/<session_id>/ for the main session and in
# <project>/.cadence/<session_id>/<agent_id>/ for a subagent.
#
# Status meanings in <project>/.cadence/<session_id>/cadence-state.json:
#   scheduled          -> the stage just finished and named the next one; hand it off now
#   running            -> a stage was handed off; stopping here means it stalled
#   waiting_subagents  -> subagents will report back and start the next turn
#   waiting_user       -> workflow intentionally paused for a user reply
#   done               -> workflow finished
set -euo pipefail

payload="$(cat)"
event="$(printf '%s' "$payload" | jq -r '.hook_event_name // "Stop"')"
session_id="$(printf '%s' "$payload" | jq -r '.session_id // ""')"
agent_id="$(printf '%s' "$payload" | jq -r '.agent_id // ""')"
cwd="$(printf '%s' "$payload" | jq -r '.cwd // ""')"
hook_active="$(printf '%s' "$payload" | jq -r '.stop_hook_active // false')"
pending="$(printf '%s' "$payload" | jq -r '((.background_tasks // []) | length) + ((.session_crons // []) | length)')"
project_dir="${CLAUDE_PROJECT_DIR:-$cwd}"

allow() { printf '{}\n'; exit 0; }
block() { jq -cn --arg reason "$1" '{decision: "block", reason: $reason}'; exit 0; }

[ -n "$session_id" ] || allow
state_dir="$project_dir/.cadence/$session_id"
if [ "$event" = "SubagentStop" ]; then
  [ -n "$agent_id" ] || allow
  state_dir="$state_dir/$agent_id"
  # background_tasks and session_crons belong to the parent session, not this subagent.
  pending=0
fi
state="$state_dir/cadence-state.json"
[ -f "$state" ] || allow

workflow="$(jq -r '.workflow // ""' "$state" 2>/dev/null || true)"
stage="$(jq -r '.stage // ""' "$state" 2>/dev/null || true)"
status="$(jq -r '.status // ""' "$state" 2>/dev/null || true)"
next_prompt="$(jq -r '.nextPrompt // ""' "$state" 2>/dev/null || true)"

[ -z "$stage" ] || [ "$stage" = "done" ] || [ "$status" = "done" ] && allow

case "$status" in
  scheduled)
    # Mark the handoff so a stop without progress reads as a stall next time.
    tmp="$state.tmp.$$"
    jq '.status = "running" | del(.nextPrompt)' "$state" > "$tmp" && mv "$tmp" "$state"
    [ -n "$next_prompt" ] || next_prompt="Run stage '$stage' of the '$workflow' workflow (references/workflows/$workflow.md)."
    block "[cadence] $workflow stage $stage: $next_prompt Set cadence-state.json status to \"scheduled\" with the following stage when this one is finished, then end your turn. State file: $state"
    ;;
  waiting_subagents|waiting_user)
    allow
    ;;
  *)
    # Scheduled wakeups or background work will start the next turn.
    [ "$pending" -gt 0 ] && allow
    # Nudge once; never loop on a stage that will not advance.
    [ "$hook_active" = "true" ] && allow
    block "Cadence workflow '$workflow' is at stage '$stage' (status '$status') with nothing scheduled. Finish stage '$stage' and set status to \"scheduled\" with the next stage, or set status to \"done\". State file: $state"
    ;;
esac
