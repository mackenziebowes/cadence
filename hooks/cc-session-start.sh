#!/usr/bin/env bash
# Claude Code SessionStart hook: tells Claude where this session's cadence state lives.
set -euo pipefail

payload="$(cat)"
session_id="$(printf '%s' "$payload" | jq -r '.session_id // ""')"
cwd="$(printf '%s' "$payload" | jq -r '.cwd // ""')"
project_dir="${CLAUDE_PROJECT_DIR:-$cwd}"

if [ -z "$session_id" ] || [ -z "$project_dir" ]; then
  printf '{}\n'
  exit 0
fi

state_dir="$project_dir/.cadence/$session_id"

jq -cn --arg dir "$state_dir" '{
  hookSpecificOutput: {
    hookEventName: "SessionStart",
    additionalContext: ("Cadence state directory for this session: " + $dir + "/ (use it as <Artifact Directory Path> if you run /cadence).")
  }
}'
