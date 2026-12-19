---
name: pre-commit
description: Stage all changes and review code quality before committing. Use to validate changes follow project patterns and conventions.
---

Stage all changes and review before commit. Run `git add -A` then `git diff --cached`.

Check against CLAUDE.md patterns:

- Code in correct directories (apps/mobile, apps/api, packages/shared)
- Follows TanStack Query keys factory pattern for new hooks
- API routes use `c.env` not `process.env` for Cloudflare Workers
- No obvious bugs or missing error handling
- Tests included for new behavior
- Consistent with existing code style
- Zod schemas in packages/shared, not duplicated in mobile or API

Be concise. Only flag actual problems, not style preferences.

Output: Ready to commit OR Issues to address (with specifics)
