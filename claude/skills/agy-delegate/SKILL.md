---
name: agy-delegate
description: Offload work to Antigravity (agy) to save Claude tokens — codebase/library research that needs reading many files, and mechanical implementation of a clearly specified task. Use before reading more than ~5 files to answer a question, or when a task is fully specified and mostly boilerplate/tests/refactor.
---

# Delegating to agy

`agy-run` runs on the user's Google quota, not Claude's. You (Claude) stay the decision maker: agy reads and types, you judge.

## Decide first
Delegate when the payoff is clear:
- **Research**: answering needs reading >~5 files, a large file, unfamiliar library source, or logs.
- **Implementation**: the task can be written as a precise brief (files, behavior, acceptance checks) and is mostly mechanical: tests, boilerplate, repetitive edits, straightforward refactors.

Do it yourself when: the answer is in 1–3 files you can target, the task needs design judgment, or writing the brief costs about as much as doing it.

## Research
```bash
agy-run explore "Where and how is X handled? List the entry points and data flow."
agy-run explore-deep "..."   # only for genuinely hard questions
```
Ask a specific question and say what shape of answer you need. Trust but verify: open only the 1–2 cited locations your next step depends on.

## Implementation
1. `git status --short` must be clean (or note the pre-existing changes) so the diff is only agy's.
2. Write the brief to `.ai/tasks/<slug>.md`: goal, files to touch, exact behavior, constraints, how to verify (test/build command).
3. Run, allowing only the verify commands it needs:
   ```bash
   agy-run implement "Implement the task in .ai/tasks/<slug>.md" --allow 'command(regex:^./gradlew test( [^;&|<>$]*)?$)'
   ```
   `implement` uses Gemini Hydrogen (Medium); use `implement-c` (Claude Sonnet, scarcer quota) only for subtle tasks or after `implement` failed once. Keep briefs narrow: list the files (with line ranges for big ones) agy may read and say "Do not read other files"; agy's tokens grow with the context it pulls in (measured: 44–59k with such briefs vs 95–200k without). For logic changes, follow with a narrow `review` of the diff.
4. Review: `git diff --stat`, then read the diff of the files that matter. Run the checks yourself if agy reported problems. Fix small issues yourself; for larger ones send a follow-up brief.
5. Never let agy commit or push; commits stay with the user's normal flow.

Per-project allow rules for implement roles (e.g. the build command) can live in `.ai/agy-allow`, one rule per line. Keep regexes anchored and exclude shell metacharacters.

## Output handling
Output is capped (default 6000 chars); the full answer path is in the trailing `[agy-run ...]` line — read it only if needed. On failure, report it and do the work yourself rather than retrying in a loop.
