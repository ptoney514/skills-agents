---
name: project-spine
description: >-
  Bootstrap or refresh a lightweight, living project management spine
  (AGENTS.md, CLAUDE.md pointer, docs/PRODUCT.md or docs/PROJECT.md, and
  docs/DECISIONS.md) so multi-agent sessions stay aligned on current truth,
  guardrails, and decisions. Use when starting a new repo, bringing order to an
  in-flight project, syncing docs after several PRs, or when the user says
  "project spine", "set up project docs", "bootstrap AGENTS.md", or "refresh
  the spine".
---

# Project Spine

Set up or refresh a compact, living set of project docs so every coding agent
and human session shares one current source of truth—without turning into a
bloated waterfall PRD.

Adapt file names, sections, and vocabulary to the actual repository and type of
work (web app, library, CLI, data pipeline, design/content repo, research).

## Strict Length Budgets (Enforce Always)

Long docs get skimmed by agents and abandoned by humans. Enforce these limits on
both creation and refresh:

| File | Budget | Role |
|---|---|---|
| `AGENTS.md` | **50–70 lines** | Cross-agent entrypoint: read-first pointers, non-negotiable guardrails, PR doc-sync + size-budget rules, short repo map, verification commands. |
| `CLAUDE.md` | **2–3 lines** | `@AGENTS.md` pointer only; never duplicate rules. |
| `docs/PRODUCT.md` *(or `docs/PROJECT.md`)* | **~1–2 pages (~80–120 lines)** | Living truth table edited *in place*: Vision/Purpose, Guardrails, 4-bucket Status Board, Known Gaps. Never a changelog. |
| `docs/DECISIONS.md` | **3–5 lines per entry** | Append-only log of directional calls, trade-offs, and cuts (newest first), plus a short `Open Decisions` block when needed. |

If an edit pushes a file past budget, tighten wording, collapse completed detail
into one-line summaries, or move deep specs into dated files under `docs/`.

---

## Pick the Mode

| Situation | Mode |
|---|---|
| Empty or brand-new repo (no real implementation yet) | **New** |
| Existing repo with no living spine yet (or only stale/scattered docs) | **In-Flight** |
| Repo already has `AGENTS.md` + `docs/PRODUCT.md` (or `PROJECT.md`) + `docs/DECISIONS.md` | **Refresh** |

---

## Mode 1: New Project

1. **Ask 3–5 concise kickoff questions first** (in one turn):
   - What are we building and who is it for?
   - Any non-negotiable guardrails or constraints (platform, privacy, tech, tone, licensing)?
   - What does the first real milestone look like, and what is explicitly out of scope for now?
   - Are we pairing this repo with an issue tracker (Linear, GitHub Issues, or none)?
2. **Choose the right truth-doc name:** `docs/PRODUCT.md` for user-facing products; `docs/PROJECT.md` (or `docs/SYSTEM.md`) for libraries, CLIs, internal tools, or non-code projects.
3. **Create the 4 files** within the strict length budgets:
   - `AGENTS.md` (include the size budgets and same-PR doc-update rule)
   - `CLAUDE.md` (`@AGENTS.md` pointer)
   - `docs/PRODUCT.md` (or `docs/PROJECT.md`) with `Last updated: YYYY-MM-DD` and the 4 status buckets (**Live & True Today**, **Active Next**, **Exploring / Parking Lot**, **Scrapped / Out of Scope**)
   - `docs/DECISIONS.md` with a 3-line entry template and initial kickoff decisions
4. **Report** the files and line counts, then ask before committing unless already requested.

---

## Mode 2: In-Flight Project

1. **Audit the repo before writing anything:**
   - Read recent git history (`git log -n 50 --oneline`), root & `docs/` markdown files, package/build scripts, CI workflows, and any existing `AGENTS.md` / `CLAUDE.md`.
   - Identify the issue-tracker pattern from branch names or commits (e.g., Linear `ABC-###`, GitHub `#123`, or none).
   - Spot stale status docs, outdated roadmaps, and mockups/plans that contradict current code.
2. **Tailor the shape to the repo:**
   - Respect existing sub-folder agent files (e.g., framework-generated `demo/AGENTS.md`) by linking to them rather than overwriting them.
   - Pick `docs/PRODUCT.md` vs. `docs/PROJECT.md` based on what the repo actually is.
3. **Draft strictly from verified reality:**
   - Put only **verified, working** capabilities under **Live & True Today**. Never list mockups, stubs, or unmerged ideas as live.
   - Put active priorities under **Active Next** and uncommitted ideas under **Exploring / Parking Lot**.
   - Put intentionally cut features under **Scrapped / Out of Scope** with a 1-line *why* (noting any retained legacy tables/files so agents do not resurrect them).
   - Backfill `docs/DECISIONS.md` only with directional calls verifiable from git/docs. Put ambiguous or unconfirmed calls in **Open Decisions**—never invent settled decisions.
4. **Handle stale status docs cleanly:**
   - Do not delete history. Prepend a short archived-snapshot banner to stale files (such as an old `progress.md`) pointing to the new living docs.
5. **Check budgets and present:**
   - Verify line counts (`wc -l`) against the budgets above.
   - Present the created/updated files, list any **Open Decisions** or doc conflicts found, and ask before committing/opening a PR (unless the user already asked to commit/PR).

---

## Mode 3: Refresh (Catch Up the Spine)

1. **Check drift since `Last updated`:**
   - Read `AGENTS.md`, `docs/PRODUCT.md` (or `PROJECT.md`), and `docs/DECISIONS.md`.
   - Inspect commits merged since the `Last updated` date (`git log --since="<date>" --oneline` or since the last commit touching the truth doc).
2. **Update in place:**
   - Move newly shipped capabilities into **Live & True Today** and update `Last updated`.
   - Reconcile **Active Next**, **Exploring**, **Scrapped**, and **Known Gaps** against current code.
   - Append 3–5 line entries to `docs/DECISIONS.md` for any new directional pivots, rules, or cuts; move resolved items out of **Open Decisions**.
   - Trim/consolidate if `AGENTS.md` exceeds ~70 lines or the truth doc exceeds ~120 lines.
3. **Flag contradictions:**
   - Report any mockups, dated plans, or READMEs that now contradict the living spine (and offer to add `Status: Superseded` headers where helpful).

---

## Clean Separation of Tools

Keep the spine focused—do not turn it into an issue tracker or spec graveyard:

- **Spine (`AGENTS.md`, `PRODUCT.md`/`PROJECT.md`, `DECISIONS.md`):** Always-current direction, guardrails, truth table, and *why*.
- **Issue tracker (Linear / GitHub Issues):** Tactical tickets, bugs, and sprint queue.
- **Dated plans & mockups (`docs/plans/`, `design-explorations/`, etc.):** Point-in-time working artifacts with a 1-line top header (`Status: Exploring | Active | Shipped | Superseded`). Never treated as current truth.

## Standard `CLAUDE.md` Pointer

```markdown
@AGENTS.md

Read and follow `AGENTS.md` at the repository root, along with `docs/PRODUCT.md` and `docs/DECISIONS.md`, before making changes or answering project questions.
```
*(Swap `docs/PRODUCT.md` for `docs/PROJECT.md` when using that filename.)*

## Standard `DECISIONS.md` Entry Template

```markdown
## YYYY-MM-DD — Short decision title
- **Decision:** What we chose.
- **Why:** Concrete reason or evidence.
- **Impact / Ref:** Commit, PR, issue key, or retired files/tables.
```
