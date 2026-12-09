#!/usr/bin/env bash
# Feeds recorded Claude Code hook input into cadence's hook scripts.
# Each run uses a fresh folder under ~/.cache/cadence-tests/ and leaves it there for inspection.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
work="${XDG_CACHE_HOME:-$HOME/.cache}/cadence-tests/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$work"
export CLAUDE_PROJECT_DIR="$work"
sid="sess-123"
dir="$work/.cadence/$sid"
fails=0

stop_input() { # session id, stop_hook_active, background_tasks json, session_crons json
  jq -cn --arg sid "$1" --arg cwd "$work" --argjson active "$2" --argjson bg "$3" --argjson cr "$4" \
    '{session_id:$sid, cwd:$cwd, hook_event_name:"Stop", permission_mode:"default", stop_hook_active:$active, last_assistant_message:"", background_tasks:$bg, session_crons:$cr}'
}
state() { mkdir -p "$dir"; printf '%s' "$1" > "$dir/cadence-state.json"; }
run_stop() { stop_input "$sid" "$@" | "$root/hooks/cc-stop-guard.sh"; }
check() { # name, actual, jq filter that must be true
  if printf '%s' "$2" | jq -e "$3" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1: $2"; fails=$((fails+1)); fi
}

# SessionStart
out="$(jq -cn --arg sid "$sid" --arg cwd "$work" '{session_id:$sid, cwd:$cwd, hook_event_name:"SessionStart", source:"startup"}' | "$root/hooks/cc-state-dir.sh")"
check "session-start names the state dir" "$out" ".hookSpecificOutput.additionalContext | contains(\"$dir/\")"

out="$(jq -cn --arg sid "$sid" --arg cwd "$work" '{session_id:$sid, cwd:$cwd, hook_event_name:"SubagentStart", agent_id:"ag-1", agent_type:"general-purpose"}' | "$root/hooks/cc-state-dir.sh")"
check "subagent-start names its own dir" "$out" ".hookSpecificOutput.hookEventName == \"SubagentStart\" and (.hookSpecificOutput.additionalContext | contains(\"$dir/ag-1/\"))"

# Stop guard
check "no state file: allow" "$(stop_input other-session false '[]' '[]' | "$root/hooks/cc-stop-guard.sh")" '. == {}'

state '{"workflow":"debug","stage":"done","status":"done"}'
check "done: allow" "$(run_stop false '[]' '[]')" '. == {}'

state '{"workflow":"debug","stage":"root-cause","status":"scheduled","nextPrompt":"Find the root cause."}'
out="$(run_stop false '[]' '[]')"
check "scheduled: block with handoff" "$out" '.decision == "block" and (.reason | contains("debug stage root-cause: Find the root cause."))'
check "scheduled: marks running, drops nextPrompt" "$(cat "$dir/cadence-state.json")" '.status == "running" and (has("nextPrompt") | not)'

check "handed off, stopped again: allow (hook active)" "$(run_stop true '[]' '[]')" '. == {}'
check "running, not hook-driven: nudge" "$(run_stop false '[]' '[]')" '.decision == "block" and (.reason | contains("root-cause"))'

state '{"workflow":"debug","stage":"fix","status":"scheduled"}'
check "scheduled after a handoff still hands off" "$(run_stop true '[]' '[]')" '.decision == "block" and (.reason | contains("references/workflows/debug.md"))'

state '{"workflow":"debug","stage":"fix","status":"running"}'
check "running with a cron pending: allow" "$(run_stop false '[]' '[{"id":"c1","schedule":"5 * * * *","recurring":false,"prompt":"x"}]')" '. == {}'
check "running with background task: allow" "$(run_stop false '[{"id":"t1","type":"subagent","status":"running","description":"x"}]' '[]')" '. == {}'

state '{"workflow":"dispatch","stage":"integrate_and_ship","status":"waiting_subagents"}'
check "waiting_subagents: allow" "$(run_stop false '[]' '[]')" '. == {}'

state 'not json'
check "corrupt state: allow" "$(run_stop false '[]' '[]')" '. == {}'

# SubagentStop guard: uses <session>/<agent_id>/ and ignores the parent's pending work
sub_stop() { # agent id, stop_hook_active
  jq -cn --arg sid "$sid" --arg cwd "$work" --arg aid "$1" --argjson active "$2" \
    '{session_id:$sid, cwd:$cwd, hook_event_name:"SubagentStop", agent_id:$aid, agent_type:"general-purpose", stop_hook_active:$active, last_assistant_message:"", background_tasks:[{"id":"t1","type":"shell","status":"running","description":"parent work"}], session_crons:[]}' \
    | "$root/hooks/cc-stop-guard.sh"
}
state '{"workflow":"dispatch","stage":"integrate_and_ship","status":"running"}'
check "subagent without state: allow (parent state ignored)" "$(sub_stop ag-1 false)" '. == {}'
mkdir -p "$dir/ag-1"
printf '%s' '{"workflow":"build","stage":"self-critic","status":"scheduled"}' > "$dir/ag-1/cadence-state.json"
check "subagent scheduled: hand off" "$(sub_stop ag-1 false)" '.decision == "block" and (.reason | contains("build stage self-critic"))'
check "subagent running, parent busy: nudge anyway" "$(sub_stop ag-1 false)" '.decision == "block"'
check "subagent running, hook active: allow" "$(sub_stop ag-1 true)" '. == {}'
check "parent state untouched by subagent" "$(cat "$dir/cadence-state.json")" '.stage == "integrate_and_ship" and .status == "running"'

if [ "$fails" -eq 0 ]; then echo "all passed ($work)"; else echo "$fails failed ($work)"; exit 1; fi
