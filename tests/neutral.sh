#!/usr/bin/env bash
# Workflow files name neutral steps; only references/runtimes.md may name a harness's tools.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
pattern='schedule`|`schedule|enter_plan_mode|exit_plan_mode|EnterPlanMode|ExitPlanMode|invoke_subagent|send_message|SendMessage|CronCreate|DurationSeconds|TimerCondition|conversationId'
if hits="$(grep -rnE "$pattern" "$root/skills" --include=*.md | grep -v '/references/runtimes.md:')"; then
  printf 'Harness tool names outside references/runtimes.md:\n%s\n' "$hits"
  exit 1
fi
echo "ok   workflow files are harness-neutral"
