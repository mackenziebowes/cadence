#!/usr/bin/env bash
# Claude Code SessionStart and SubagentStart hook: tells Claude (or the subagent)
# where its cadence state lives.
#   main session: <project>/.cadence/<session_id>/
#   subagent:     <project>/.cadence/<session_id>/<agent_id>/
set -euo pipefail

payload="$(cat)"
event="$(printf '%s' "$payload" | jq -r '.hook_event_name // "SessionStart"')"
session_id="$(printf '%s' "$payload" | jq -r '.session_id // ""')"
agent_id="$(printf '%s' "$payload" | jq -r '.agent_id // ""')"
cwd="$(printf '%s' "$payload" | jq -r '.cwd // ""')"
project_dir="${CLAUDE_PROJECT_DIR:-$cwd}"

if [ -z "$session_id" ] || [ -z "$project_dir" ]; then
  printf '{}\n'
  exit 0
fi

state_dir="$project_dir/.cadence/$session_id"
if [ "$event" = "SubagentStart" ]; then
  [ -n "$agent_id" ] || { printf '{}\n'; exit 0; }
  state_dir="$state_dir/$agent_id"
fi

jq -cn --arg event "$event" --arg dir "$state_dir" '{
  hookSpecificOutput: {
    hookEventName: $event,
    additionalContext: ("Cadence state directory for this agent: " + $dir + "/ (use it as <Artifact Directory Path> if you run /cadence).")
  }
}'
