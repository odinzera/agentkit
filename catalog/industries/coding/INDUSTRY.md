---
name: coding
description: Web and app development, from requirements to production
---
**Phases:** define → build → verify → review → document.

- **Define.** `product-rick` writes the spec for a vague or large feature. If structure, data or public contracts change, `architect-rick` decides the design first. For interfaces, `ux-designer-rick` (flow and states), then `ui-designer-rick` if styling is involved.
- **Build,** in dependency order: `database-rick` (schema) → `backend-rick` (API) → `frontend-rick` / `mobile-rick` (UI) → `devops-rick` (pipeline, deploy config). Independent slices against an agreed contract (frontend and backend) may run in parallel. Give each agent one coherent slice at a time.
- **Bug fixes:** `test-writer` writes a failing regression test first, then the right specialist fixes the root cause.
- **Verify.** `test-runner` runs the full suite and the build. Failures go back to the owner (product bug → whoever wrote it, broken test → `test-runner`).
- **Review,** in one turn and in parallel: `code-reviewer` on the full diff and `test-writer` in analysis-only mode (list untested behavior, write nothing). Add `accessibility-rick`, `qa-rick`, `performance-rick`, `seo-rick`, `i18n-rick` or `sre-rick` only when the task touches them.
- **Document.** `docs-rick` updates docs when behavior, setup or APIs changed.

Reuse `SPEC.md` and `tasks/plan.md` if they exist. Start recon with `explorer`. Security testing is not part of this flow: `pen-tester` runs only when the user asks for it.
