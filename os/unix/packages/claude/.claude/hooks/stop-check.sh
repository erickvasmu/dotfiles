#!/bin/bash
# Stop: rerun scripts/check.sh when the tree has changes. Exit 2 sends the failure back to Claude. Max 3 rounds.
input=$(cat)
cd "$(printf '%s' "$input" | jq -r '.cwd // empty')" 2>/dev/null || exit 0
[ -x scripts/check.sh ] || exit 0
gitdir=$(git rev-parse --absolute-git-dir 2>/dev/null) || exit 0
counter="$gitdir/claude-stop-rounds"
[ -n "$(git status --porcelain)" ] || { rm -f "$counter"; exit 0; }
out=$(scripts/check.sh 2>&1) && { rm -f "$counter"; exit 0; }
n=$(( $(cat "$counter" 2>/dev/null || echo 0) + 1 ))
if [ "$n" -gt 3 ]; then
  rm -f "$counter"
  echo '{"systemMessage":"scripts/check.sh failed 3 rounds in a row. Stopping: report to the human."}'
  exit 0
fi
echo "$n" > "$counter"
printf 'scripts/check.sh failed (round %s of 3):\n%s\n' "$n" "$(printf '%s' "$out" | tail -n 60)" >&2
exit 2
