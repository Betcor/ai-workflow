---
name: cross-review
description: Get an independent second opinion from a different model family (Gemini via agy) on a plan, spec, design or code diff. Use after writing a non-trivial plan/spec, before finishing a significant change, or when the user asks for a review.
---

# Cross-review with agy

A different model catches different mistakes. agy runs on the user's Google quota.

## Plan / spec / design
Save the plan to a file if it isn't one (e.g. `.ai/plans/<slug>.md`), then:
```bash
agy-run cross-review "Review the plan in .ai/plans/<slug>.md against the current codebase. Context: <1–3 lines on goal and constraints>."
```

## Code diff
```bash
agy-run review "Review the uncommitted changes (git diff). Intent: <one line>."
agy-run review "Review git diff main...HEAD. Intent: <one line>."
```
Use `cross-review` instead of `review` for risky or architectural changes.

Keep it narrow: tokens grow with what agy reads (a whole-branch review cost ~180–240k; a narrow one ~12k). Prefer passing the diff inline (`git diff -- <files>` in the prompt) and add: "Read ONLY the diff and, if needed, <file> lines <a-b>. Do not read other files, do not run builds. Correctness bugs only, max 5 findings, each with a concrete failing scenario." Review per task/change, not the whole branch at the end.

## Triage — mandatory
Don't apply findings blindly. For each one decide **accept / reject / unsure**, checking the cited code yourself when it matters. Apply the accepted ones and tell the user briefly what was rejected and why. If agy contradicts something you're sure of, say so instead of deferring.

Skip cross-review for trivial changes (typos, one-line fixes, pure renames).
