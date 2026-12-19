# claude-repo template

Per-repo setup from "Rethinking Claude Code best practices" (claude.dev, Dec 2026): deny rules for what can't be undone, a Stop hook that runs `scripts/check.sh` in cloud sessions, a `verify` skill, `REVIEW.md` and `CODEOWNERS`.

Apply to a repo (never overwrites existing files):

    bash ~/.dotfiles/templates/claude-repo/apply.sh /path/to/repo

Then fill in the repo's own CLAUDE.md (only what Claude can't see from the code: the test command, legacy quirks) and add a branch rule requiring the CI job and code-owner review.
