#!/usr/bin/env bash
# Claude Code hook that tells an agent where its cadence state lives. It adds
# context only where cadence is running:
#   UserPromptExpansion (matcher: the cadence command)  -> <project>/.cadence/<session_id>/
#   PostToolUse on Skill, when the skill is cadence      -> <project>/.cadence/<session_id>/
#   SubagentStart (matcher: cadence:worker)              -> <project>/.cadence/<session_id>/<agent_id>/
set -euo pipefail

payload="$(cat)"
event="$(printf '%s' "$payload" | jq -r '.hook_event_name // ""')"
session_id="$(printf '%s' "$payload" | jq -r '.session_id // ""')"
agent_id="$(printf '%s' "$payload" | jq -r '.agent_id // ""')"
cwd="$(printf '%s' "$payload" | jq -r '.cwd // ""')"
project_dir="${CLAUDE_PROJECT_DIR:-$cwd}"

silent() { printf '{}\n'; exit 0; }

[ -n "$session_id" ] && [ -n "$project_dir" ] || silent
state_dir="$project_dir/.cadence/$session_id"

case "$event" in
  UserPromptExpansion) ;;
  PostToolUse)
    skill="$(printf '%s' "$payload" | jq -r '.tool_input.skill // ""')"
    case "$skill" in cadence|cadence:cadence) ;; *) silent ;; esac
    ;;
  SubagentStart)
    [ -n "$agent_id" ] || silent
    state_dir="$state_dir/$agent_id"
    ;;
  *) silent ;;
esac

jq -cn --arg event "$event" --arg dir "$state_dir" '{
  hookSpecificOutput: {
    hookEventName: $event,
    additionalContext: ("Cadence state directory for this agent: " + $dir + "/ (use it as <Artifact Directory Path>).")
  }
}'
