#!/usr/bin/env bash
# Claude Code hook that tells an agent where its cadence state lives. It adds
# context only where cadence is running:
#   UserPromptExpansion (matcher: the cadence command)  -> <project>/.cadence/<session_id>/
#   PostToolUse on Skill, when the skill is cadence      -> <project>/.cadence/<session_id>/
#   SubagentStart (matcher: cadence:worker)              -> <project>/.cadence/<session_id>/<agent_id>/
#
# When cadence starts with a named workflow (`/cadence debug ...`), the hook also
# writes the first stage's state itself, so a turn that skips the workflow is
# caught by the stop guard instead of passing unnoticed.
set -euo pipefail

payload="$(cat)"
event="$(printf '%s' "$payload" | jq -r '.hook_event_name // ""')"
session_id="$(printf '%s' "$payload" | jq -r '.session_id // ""')"
agent_id="$(printf '%s' "$payload" | jq -r '.agent_id // ""')"
cwd="$(printf '%s' "$payload" | jq -r '.cwd // ""')"
project_dir="${CLAUDE_PROJECT_DIR:-$cwd}"
workflows_dir="$(cd "$(dirname "$0")/../skills/cadence/references/workflows" && pwd)"

silent() { printf '{}\n'; exit 0; }

[ -n "$session_id" ] && [ -n "$project_dir" ] || silent
state_dir="$project_dir/.cadence/$session_id"
args=""

case "$event" in
  UserPromptExpansion)
    args="$(printf '%s' "$payload" | jq -r '.command_args // ""')"
    ;;
  PostToolUse)
    skill="$(printf '%s' "$payload" | jq -r '.tool_input.skill // ""')"
    case "$skill" in cadence|cadence:cadence) ;; *) silent ;; esac
    args="$(printf '%s' "$payload" | jq -r '.tool_input.args // ""')"
    ;;
  SubagentStart)
    [ -n "$agent_id" ] || silent
    ;;
  *) silent ;;
esac

# Inside a subagent every event carries its agent_id: keep its state out of the parent's folder.
[ -z "$agent_id" ] || state_dir="$state_dir/$agent_id"

context="Cadence state directory for this agent: $state_dir/ (use it as <Artifact Directory Path>)."

# A named workflow starts at its first stage, written here rather than left to the model.
# The first word names it; agents often write "build:" or "Build,", so trim punctuation and case.
workflow="$(printf '%s' "$args" | awk '{print tolower($1)}' | sed -E 's/[^a-z_-]+$//' | grep -xE '[a-z_-]+' || true)"
first_stage=""
if [ -n "$workflow" ] && [ -f "$workflows_dir/$workflow.md" ]; then
  first_stage="$(sed -nE 's/^\*\*Stages:\*\* `([^`]+)`.*/\1/p' "$workflows_dir/$workflow.md" | head -n 1)"
fi

if [ -n "$first_stage" ]; then
  mkdir -p "$state_dir"
  jq -n --arg w "$workflow" --arg s "$first_stage" '{workflow: $w, stage: $s, status: "running"}' > "$state_dir/cadence-state.json"
  context="$context The '$workflow' workflow has started: cadence-state.json is at stage '$first_stage', status 'running'. This turn runs stage '$first_stage' only. Read references/workflows/$workflow.md before doing any work, and end the turn with that file's handoff."
elif [ "$event" != "SubagentStart" ]; then
  context="$context Pick the workflow, then write cadence-state.json at its first stage with status 'running' before doing any work."
fi

jq -cn --arg event "$event" --arg ctx "$context" '{
  hookSpecificOutput: { hookEventName: $event, additionalContext: $ctx }
}'
