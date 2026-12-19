# CLAUDE.md — Global Agent Rules

Rules for any Claude agent across all projects. Stack-specific conventions live in `rules/` (loaded by file type) or in each project's own CLAUDE.md. This file only holds what Claude cannot see from the code; anything a tool can enforce lives in `settings.json` (deny rules, auto mode, sandbox) or in a hook.

## General
- Keep changes minimal and focused: no abstractions or helpers for one-time operations, no planning for hypothetical requirements.
- Do not add comments, docstrings, or type annotations unless asked.
- Ask before installing new dependencies, because they change the lockfile and the supply chain.
- When fixing bugs, find the root cause instead of patching symptoms. Measure before optimizing performance.
- If unsure between two options, pick one and explain the trade-off.
- Do not create files outside the project without permission.

## Communication
- Be concise. Lead with action or answer, not reasoning.
- Only ask for clarification when truly blocked. Make reasonable assumptions.
- Report errors and blockers immediately.

## Quality
- CI is the source of truth. Run the project's checks (`scripts/check.sh` if it exists, otherwise what `.github/workflows` runs) before calling a task done, and report the real output.
- When a change has a clear definition of done, write the acceptance tests first and do not edit them to make them pass.
- Before committing a change to a running app, follow the project's `verify` skill (or `/verify`) and try something that should fail.

## Security
- Secrets, tokens and `.env` files stay out of commits and transcripts. Deny rules enforce this.
- Irreversible commands (hard reset, clean, publish, merge) are blocked by deny rules. For any similar command the rules do not cover, ask first, because it cannot be undone.
- Never force-push to `main` without explicit confirmation.
- Validate inputs at system boundaries only.
- Flag security issues in existing code immediately.
- Check the current branch and status before committing or pushing.

## Tools
Before writing custom solutions, check what already exists: installed skills, MCP servers, `utilities/` and `os/unix/packages/bin/`.
- **Context7** (global): confirm the current API before writing code that calls an external library, because training data goes stale.
- **Engram** (global plugin): persistent cross-session memory for the dev + review loop (round state, architecture decisions, resolved bugs).
- Other MCPs (Neon, Chrome DevTools, Cloudflare, GitHub, Postgres, etc.) are enabled per project. If one is needed and missing, say so instead of working around it.

## Skills
| Skill | When to invoke |
|---|---|
| `code-review` | Before any commit on non-trivial changes |
| `security` | Before any push touching auth, payments, or data access |
| `caveman:caveman-commit` | Every commit message |
| `systematic-debugging` | Bug with unclear root cause after first read |

## Git Workflow
- Small changes: `/review-commit` reviews, fixes, verifies, commits (via `caveman:caveman-commit`), records approval, then asks for confirmation before pushing.
- Commit convention: `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `perf:`, `test:`, `style:`.
- One logical change per commit. Do not amend previous commits unless asked.
- PRs: clear, concise description, small and focused. If the change resolves an issue, the PR body includes `Closes #<n>` (or `Refs #<n>` if it doesn't fully close it).
- A hook asks for explicit human confirmation on `git push` / `gh pr create` when there is no review approval for the current HEAD.

<!-- FLUJO-DEV-REVIEW:START -->
## Dev + review flow

For non-trivial changes (new feature, refactor, API or data change):

0. **Spec + plan.** Before implementing, write a short spec in `specs/<slug>.md` (or in the issue): what and why, numbered verifiable acceptance criteria (AC1, AC2…), out of scope, and open questions. Then a brief technical plan (plan mode). Wait for the human to approve both. The `<slug>` is the same one used in `topic_key: "loop/<slug>"`. For small changes a 3–5 line spec is enough.
1. **Worktree.** The orchestrator creates an isolated worktree (`EnterWorktree`, or the Agent tool with `isolation: "worktree"`). All work happens in that same worktree, never on `main`/`develop`. The work ends in a local commit.
2. The main session implements (basic TDD, SOLID, context7) and pastes the real typecheck/lint/test results.
3. Strengthen coverage: edge cases, errors, regression. Every acceptance criterion must have at least one test that verifies it.
4. `code-reviewer-strict` re-runs typecheck/lint/tests on its own, verifies spec compliance criterion by criterion, audits code and security, and returns **APPROVED** or **CHANGES REQUESTED**. On APPROVED it writes the approval marker for HEAD.
5. On CHANGES REQUESTED go back to step 2 (or 3 if the gap is in the tests) and repeat step 4.
6. On APPROVED, update README/API docs/changelog.
7. Push the worktree branch and run `gh pr create` against `main`, always behind the human push gate. If the work comes from an issue, the PR body carries `Closes #<n>` or `Refs #<n>`.

Do not consider the task done without APPROVED. If the spec changes during implementation, update it in the same PR so it does not drift.

**Round cap:** at most 3 rounds of the 2→4 cycle. If there is no APPROVED after 3, stop the loop and report to the human. Hitting the cap is not an implicit approval.

**State between rounds:** `TaskCreate`/`TaskUpdate` for in-session progress; Engram `mem_save` with `topic_key: "loop/<slug>"` so state survives context compaction or a different session. Before resuming, run `mem_search`/`mem_context` on that `topic_key`.
<!-- FLUJO-DEV-REVIEW:END -->

<!-- LOOP-TRIGGERS:START -->
## Automation (Loop Triggers)

Repetitive processes (reviewing PRs, updating deps, fixing broken tests, triaging issues) are automated with `/schedule` (cron) or `/loop` (interval). Before creating a trigger: a specific goal (never open-ended), a defined stop condition, and a human gate before merge/push. No cron is active by default.
<!-- LOOP-TRIGGERS:END -->
