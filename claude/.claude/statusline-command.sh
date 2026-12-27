#!/usr/bin/env bash
input=$(cat)

used=$(echo "$input" | jq -r 'if .context_window.used_percentage != null then (.context_window.used_percentage | floor | tostring) else "0" end')

# The status line JSON doesn't expose the autocompact threshold, so read it from
# settings and measure usage against it instead of the full context window.
# The model id may carry a suffix like "[1m]" that the settings key lacks.
model_id=$(echo "$input" | jq -r '.model.id // empty')
compact_window=$(jq -r --arg id "$model_id" \
  '(.modelSettings[$id].autoCompactWindow // .modelSettings[($id | sub("\\[.*\\]$"; ""))].autoCompactWindow) // empty' \
  "$HOME/.claude/settings.json" 2>/dev/null)
if [ -n "$compact_window" ] && [ "$compact_window" -gt 0 ] 2>/dev/null; then
  tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
  used=$(( tokens * 100 / compact_window ))
fi
model=$(echo "$input" | jq -r '.model.display_name // empty')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // empty')

used_int=$(( used + 0 ))

if [ "$used_int" -ge 80 ]; then
  color="\033[31m"
elif [ "$used_int" -ge 60 ]; then
  color="\033[33m"
else
  color="\033[32m"
fi
reset="\033[0m"

mdl=${model:+" | ${model}"}
dir=$(basename "${cwd:-$(pwd)}")

printf "[$(whoami)@${dir}] | ctx: ${color}${used}%%${reset}${mdl}"
