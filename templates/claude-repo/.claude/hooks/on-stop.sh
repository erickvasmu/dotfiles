#!/bin/bash
# Stop hook: in cloud sessions, send Claude back to work until scripts/check.sh passes.
# Exit 0 = Claude may stop. Exit 2 = checks failed, stderr goes back to Claude.

# Hooks run outside the sandbox, so only run the checks in a cloud session.
[ "$CLAUDE_CODE_REMOTE" = "true" ] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 2
[ -f scripts/check.sh ] || exit 0

# Give up after 3 failed tries so a check that can never pass doesn't loop forever.
counter="${TMPDIR:-/tmp}/claude-stop-tries-$(printf '%s' "$CLAUDE_PROJECT_DIR" | cksum | cut -d' ' -f1)"
tries=$(( $(cat "$counter" 2>/dev/null || echo 0) + 1 ))

if bash scripts/check.sh >&2; then
  rm -f "$counter"
  exit 0
fi

if [ "$tries" -ge 3 ]; then
  rm -f "$counter"
  echo "Checks still failing after 3 tries, stopping. Report what is blocking." >&2
  exit 0
fi

echo "$tries" > "$counter"
echo "Checks failed (try $tries of 3)"
exit 2
