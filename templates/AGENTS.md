# AGENTS.md — {{PROJECT}}

Single source of rules for every agent (Claude Code imports it via CLAUDE.md; agy/Gemini load it directly).
Keep this file short: it is in every agent's context. Put details in `.agents/context/*.md` and link them from the map below.

{{One paragraph: what the project is, stack, target platforms.}}

- Language of docs/comments/UI: {{...}}. Identifiers, branches, commits: English.

## 1. Context economy (mandatory)
1. Don't read files "just in case": decide which modules the task touches, read only those and the context files listed below.
2. Code: search (grep/find) for the symbol, read only the needed line range; don't re-read a file you just edited.
3. Build/test via {{quiet build command}}; run targeted tests while iterating, the full check once at the end.
4. Don't paste file contents back in replies: conclusions, `path:line`, decisions.

## 2. Context map
| File | Read when |
|---|---|
| `.agents/context/architecture.md` | {{new module, dependency, boundaries}} |

## 3. Current state
> ≤ 25 lines: what is done, what is next, known problems.

## 4. Invariant rules
- Git: {{branch policy}}; Conventional Commits; never commit to `main` directly; no force-push.
- {{architecture/testing invariants}}
- Ambiguous design: ask, don't invent.

## 5. After work
1. Done only when {{full check command}} is green; say so honestly if not.
2. Update §3 and the relevant context files.
3. Commit on a topic branch (ask first), report briefly: what, why, check result, branch/commit.

{{DELEGATION}}

## 6. Commands
```
{{build / test / run commands}}
```
