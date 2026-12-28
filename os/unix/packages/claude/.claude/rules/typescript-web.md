---
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.astro"
  - "**/*.css"
---

If a project's own CLAUDE.md defines a different convention, that one wins.

- Use **pnpm** for everything (install, add, dlx, dev, build).
- **TypeScript** strict from the start. Avoid `any` and `unknown`; prefer inference.
- **Tailwind CSS** is the only styling solution. Extract a component instead of duplicating classes.
- Icons: **tabler-icons** with explicit imports, no barrels.
- Prefer ESM and modern browser syntax.
- Accessibility required: semantic HTML, ARIA, managed focus.
- After moving files, run `pnpm lint`.
