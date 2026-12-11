---
name: run-tasks
description: Execute an approved .ai/specs/NNN-slug/tasks.md task by task — [agy] tasks via agy-run implement, [claude] tasks yourself — verifying each before moving on. Use after the spec skill's plan is approved or when the user says to implement the tasks.
---

# Running tasks.md

agy types, you verify. A task is done only on check output you ran yourself, never on agy's report.

## Before starting
- Be on a topic branch (per AGENTS.md), working tree clean. If there are pre-existing changes, stop and ask: they aren't yours and must not be staged or reverted.
- Read `tasks.md` and `plan.md` (in a fresh session also skim `spec.md`); note what `.ai/agy-allow` already permits.
- State lives in task headings: `[ ]` todo, `[x]` done, `[!]` blocked. You can `/handoff` + `/clear` between tasks at any time.

## Per task (dependency order)
1. **[agy]**
   ```bash
   agy-run implement "Implement task T<n> from .ai/specs/NNN-slug/tasks.md (read plan.md there and the task's Refs). Touch only the task's Files. Do not edit tasks.md, plan.md or spec.md. <CHECK>"
   ```
   `<CHECK>`: "Run: <check command>." if agy can run it (allowed in `.ai/agy-allow` or via `--allow` with an anchored rule excluding shell metacharacters, see `agy-delegate`); otherwise "Do not run builds or tests; they are run separately." — always the latter for Gradle (its `~/.gradle` is read-only in agy's sandbox).
   Narrow the context: append "Read only: <task's Files + exact Refs, with line ranges>. Do not read other files." Token cost tracks what agy reads, not the task size (measured: narrow brief 59k vs 95–200k for open ones).
   agy-run picks the bucket with quota left by itself (before the run and on quota errors); no need to switch manually. Use `implement-c` (Sonnet) only for a task Gemini failed once or one marked hard. Failed/empty run: read the stderr it printed, fix the brief once or do the task yourself; don't loop.
2. **[claude]**: implement it yourself.
3. **Verify** (always you): `git status --short` + `git diff` (unstaged = this task only; includes new files via status). Read logic, skim tests, run the task's check. Revert out-of-scope unstaged edits.
   Logic change (not pure tests/boilerplate)? Also run a narrow `agy-run review` on this task's diff (see `cross-review`): Gemini implement misses edge cases, and a narrow review costs ~10–15k.
4. Small defects: fix yourself. Larger: one self-contained follow-up brief (task id, files, exact failure/diff excerpt: agy has no memory of the previous run). Fails again → do it yourself or mark `[!]` and tell the user.
5. Accept: `git add -- <task's files>`, mark `[x]`, add a line under the task `→ <check> green; <note>`.
6. Deviated from plan (signature, path, decision)? Update `plan.md` and the affected later tasks now, before the next agy run.

Optional: batch 2–3 small independent `[agy]` tasks on disjoint files in one run; if it aborts, inspect all their files before redoing.

## Finish
1. Full project check (AGENTS.md §5); fix or report failures honestly.
2. Significant change: `agy-run review "Review git diff --cached against .ai/specs/NNN-slug/spec.md: unmet behavior, bugs, missing tests."`, triage.
3. Update spec.md Decisions if a decision changed. Report: tasks done/blocked, check result, deviations. Then the project's after-work steps; commit only with the user's approval.
