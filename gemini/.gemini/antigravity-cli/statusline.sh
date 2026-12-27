#!/usr/bin/env bash
set -euo pipefail

input=$(cat)

used="0"
model=""
cwd=""

if [ -n "$input" ]; then
  {
    IFS= read -r used || true
    IFS= read -r model || true
    IFS= read -r cwd || true
  } <<< "$(
    printf '%s' "$input" | jq -r '
      (if .context_window.used_percentage != null then (.context_window.used_percentage | tostring) else "0" end),
      (.model.display_name // ""),
      (.workspace.current_dir // .cwd // "")
    ' 2>/dev/null || printf '0\n\n\n'
  )"
fi

pct_fmt=$(LC_NUMERIC=C printf '%.1f' "${used:-0}" 2>/dev/null || printf '0.0')
used_int=${pct_fmt%.*}
used_int=${used_int:-0}

if [ "$used_int" -ge 80 ]; then
  color='\033[31m'
elif [ "$used_int" -ge 60 ]; then
  color='\033[33m'
else
  color='\033[32m'
fi
reset='\033[0m'

mdl=${model:+" | ${model}"}
dir=$(basename "${cwd:-$(pwd)}")

printf '[%s@%s] | ctx: %b%s%%%b%s\n' "$(whoami)" "$dir" "$color" "$pct_fmt" "$reset" "$mdl"
