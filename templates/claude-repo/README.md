# claude-repo template

Per-repo setup from "Rethinking Claude Code best practices" (claude.dev, Dec 2026).

What it adds to a repo:
- `.claude/settings.json`: deny rules for what can't be undone, Stop hook calling `.claude/hooks/on-stop.sh` (cloud sessions only).
- `scripts/check.sh`: the checks that must pass before a PR (runs on Ubuntu, detects pnpm/yarn/bun/npm, Maven, Gradle, Cargo, Go, pytest).
- `.github/workflows/ci.yml`: job `check` runs `scripts/check.sh` on every PR. No condition, no secrets.
- `.github/CODEOWNERS`: every file that decides what passes.
- `.claude/agents/code-reviewer-strict.md`: the only agent, for cloud sessions that do not load `~/.claude`.
- `.claude/skills/verify/SKILL.md`, `REVIEW.md`.

New repo (never overwrites existing files):

    bash ~/.dotfiles/templates/claude-repo/apply.sh /path/to/repo

Existing repo that already has an older setup (branch `chore/claude-simplify` from `origin/main`, one commit, no push):

    bash ~/.dotfiles/templates/claude-repo/migrate.sh /path/to/repo

It deletes the old agents (docs-sync, task-developer, test-writer), review-commit, the old hooks and the third-party skills, rewrites the CLAUDE.md flow section, and adds the files above.

## Manual steps (cannot be scripted)

1. Branch rule on the default branch: require a PR, the `check` job by name, code-owner review, up-to-date branch, applies to admins. Private repos need GitHub Pro/Team; public repos get it free.
2. Deploy keys and secrets in a GitHub environment restricted to the default branch, never repo-level secrets.
3. `/install-github-app` for the automatic reviewer on PRs (reads `REVIEW.md`).
4. First CI run may fail if `build` needs env vars (DATABASE_URL, etc.): add dummy values to the workflow `env:`, never real secrets.
5. Acceptance tests (`tests/acceptance/` plus `Edit(/tests/acceptance/**)` deny) only when a change has a clear definition of done.
