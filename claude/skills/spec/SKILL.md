---
name: spec
description: Turn a feature idea into a short spec, plan and task list (.ai/specs/NNN-slug/) that agy can implement task by task. Use when the user asks to design/plan a feature, or before any change touching several modules or needing design decisions. Skip for small, clear fixes.
---

# Spec → plan → tasks

You (Claude) own the decisions; agy does research and review on the user's Google quota. Keep every file short: both agents read them on each task.

## 0. Size it
- Clear change in 1–3 files: no spec. Do it, or write one brief per `agy-delegate`.
- Otherwise: folder `.ai/specs/NNN-slug/` (NNN = next free number), unless the project's AGENTS.md names another specs dir. For `.ai/`, make sure `.ai/` is in `$(git rev-parse --git-path info/exclude)`.

## 1. Understand (cheap)
- Unknown code area: `agy-run explore "<specific question>; answer with path:line and data flow"` instead of reading many files yourself.
- Ask the user only what code and AGENTS.md can't answer. Batch 2–4 independent multiple-choice questions in one message (recommended option first); ask sequentially only when answers depend on each other. Minor open points become assumptions.
- A real design choice: 2–3 options with a recommendation; the user picks.

## 2. `spec.md` (≤ ~60 lines)
```
# NNN <Title>
Goal: <1–2 lines, user-visible outcome>
## Scope / Out of scope
## Behavior        (B1, B2… numbered, testable)
## Decisions       (choice — why; rejected options in a few words)
## Assumptions / open questions
```

## 3. `plan.md` (≤ ~60 lines)
Approach, modules/files touched, data/API contracts, test strategy, risks. Follow AGENTS.md invariants; cite paths, not code.

## 4. `tasks.md`
Each task must be implementable by a model that sees only AGENTS.md, plan.md and this task (+ its Refs):
```
## [ ] T1 <imperative title>        [agy|claude]  deps: -
Files: <paths to create/change>
Refs: <spec B-ids; existing files to imitate; module AGENTS.md/context files>
Do: <exact behavior, signatures, edge cases>
Done when: <test names + check command>
```
- Size by scope, not time: one cohesive change, ~1–5 files, one check, a reviewable diff. Tests go in the same task as the code they cover.
- `[claude]` for judgment-heavy work (tricky design, security, cross-cutting refactor); mechanical work is `[agy]`.
- Dependency order. No "run the full check" task: `run-tasks` does that at the end.

## 5. Cross-review, then approval
```bash
agy-run cross-review "Review spec.md, plan.md and tasks.md in .ai/specs/NNN-slug/ against the codebase: gaps, wrong assumptions about existing code, tasks too vague to implement, missing tests. Be concise."
```
Triage per `cross-review` and fix the files. Show the user: goal, key decisions, task titles, rejected and unsure review points. After approval, recommend `/handoff` then `/clear` (the spec folder holds all state) and continue with `run-tasks`.
