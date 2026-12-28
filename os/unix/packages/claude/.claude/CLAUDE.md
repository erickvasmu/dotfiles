# CLAUDE.md

Only what Claude cannot see in the code. Anything that must always happen lives in `settings.json` (deny/ask rules, sandbox).

## Working style
- Keep changes minimal: no helpers or abstractions for one-time operations.
- No comments, docstrings or type annotations unless asked.
- Fix the root cause, not the symptom. Measure before optimizing.
- Ask before adding dependencies, because they change the lockfile and the supply chain.
- Do not create files outside the project without permission.
- Be concise. Make reasonable assumptions; ask only when blocked.

## Quality
- CI is the source of truth: before calling a task done, run `scripts/check.sh` if it exists, otherwise what `.github/workflows` runs, and report the real output.
- With a clear definition of done, write the acceptance tests first and do not edit them to make them pass.
- Before committing a change to a running app, follow the project's `verify` skill (or `/verify`) and try something that should fail.
- Before using an external library API, check current docs with Context7, because training data goes stale.

## Git
- Commit prefixes: `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `perf:`, `test:`, `style:`. One logical change per commit; do not amend unless asked.
- Check branch and status before committing or pushing. Never force-push `main` without explicit confirmation.
- PR body includes `Closes #<n>` (or `Refs #<n>` if it does not fully close the issue).
- Push and PR creation always ask the human first (`ask` rule).

## Dev + review loop
For non-trivial changes (feature, refactor, API or data change). Run it end to end; do not wait for new prompts between steps, except where it says to wait.
1. Write `specs/<slug>.md`: what and why, numbered acceptance criteria (AC1, AC2…), out of scope. Wait for the human to approve it. Small change: 3–5 lines.
2. Work in an isolated worktree, never on `main`/`develop`.
3. Implement with tests, every AC with at least one test. Run the checks and paste the real output. A Stop hook reruns `scripts/check.sh` and sends failures back, at most 3 rounds.
4. Run the `code-reviewer-strict` agent. On CHANGES REQUESTED, fix and run it again. At most 3 rounds; after that stop and report to the human, because hitting the cap is not approval.
5. On APPROVED: update README/docs/changelog, push the branch, `gh pr create`.
If the spec changes during implementation, update it in the same PR.
