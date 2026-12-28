#!/bin/bash
# Usage: migrate.sh <repo-path>
# Branch chore/claude-simplify from origin/main with one commit. Never pushes.
set -u
TPL="$(cd "$(dirname "$0")" && pwd)"
R="$(cd "$1" && pwd)" || exit 1
name=$(basename "$R")
cd "$R" || exit 1

if git rev-parse -q --verify chore/claude-simplify >/dev/null; then
  git rev-parse -q --verify origin/chore/claude-simplify >/dev/null && { echo "SKIP $name: chore/claude-simplify already pushed"; exit 1; }
  if [ "$(git branch --show-current)" = chore/claude-simplify ]; then
    git checkout -q @{-1} 2>/dev/null || git checkout -q main || exit 1
  fi
  git branch -q -D chore/claude-simplify
fi
[ -z "$(git status --porcelain)" ] || { echo "SKIP $name: working tree not clean"; exit 1; }

git fetch -q origin develop main 2>/dev/null
if git rev-parse -q --verify origin/main >/dev/null; then base=origin/main
elif git rev-parse -q --verify origin/develop >/dev/null; then base=origin/develop
else base=HEAD; fi
has_develop=0; git rev-parse -q --verify origin/develop >/dev/null && has_develop=1
orig=$(git branch --show-current)
git checkout -q -b chore/claude-simplify "$base" || exit 1
C=.claude

rm -f $C/commands/review-commit.md $C/hooks/filter-test-output.sh $C/hooks/guard-push-pr.sh $C/hooks/test-runner.sh $C/rules/typescript-web.md
rmdir $C/commands $C/rules 2>/dev/null
for a in docs-sync task-developer test-writer; do rm -f $C/agents/$a.md; done
[ -d $C/skills ] && find $C/skills -mindepth 1 -maxdepth 1 ! -name verify -exec rm -rf {} +
if [ -f $C/settings.json ] && jq -e 'has("model") or ((.hooks.PreToolUse // null) != null)' $C/settings.json >/dev/null; then
  jq 'del(.model) | del(.hooks.PreToolUse)' $C/settings.json > $C/settings.json.new && mv $C/settings.json.new $C/settings.json
fi
[ "$name" = ys-campos-del-norte ] && echo '{}' > $C/settings.local.json

bash "$TPL/apply.sh" "$R" >/dev/null
cp "$TPL/.github/CODEOWNERS" .github/CODEOWNERS
cp "$TPL/.claude/agents/code-reviewer-strict.md" $C/agents/code-reviewer-strict.md
python3 "$TPL/transform_claude_md.py" CLAUDE.md "$name" "$has_develop"
[ "$name" = ys-stock-erp ] && git worktree prune

git add -A CLAUDE.md .claude .github scripts REVIEW.md 2>/dev/null
if git diff --cached --quiet; then git checkout -q "${orig:-$base}"; git branch -q -D chore/claude-simplify; echo "NOCHANGE $name"; exit 0; fi
git commit -q -m "chore: align claude config and CI with best practices (check job, code owners, single reviewer agent)" && git diff --stat HEAD~1 | tail -1
echo "OK $name (base $base). Review: git -C $R diff $base --stat ; push: git -C $R push -u origin chore/claude-simplify ; PR: gh pr create --base main"
