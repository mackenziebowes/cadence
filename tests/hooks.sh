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
out="$(jq -cn --arg sid "$sid" --arg cwd "$work" '{session_id:$sid, cwd:$cwd, hook_event_name:"SessionStart", source:"startup"}' | "$root/hooks/cc-session-start.sh")"
check "session-start names the state dir" "$out" ".hookSpecificOutput.additionalContext | contains(\"$dir/\")"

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

if [ "$fails" -eq 0 ]; then echo "all passed ($work)"; else echo "$fails failed ($work)"; exit 1; fi
