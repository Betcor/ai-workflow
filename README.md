# ai-workflow

**English** · [Українська](README.uk.md)

AI development workflow: **Claude Code** (main model, decisions) + **Antigravity CLI `agy`** (helper on the Google AI Pro quota).

## Requirements
- **Claude Code** (`claude`), designed around a Claude Pro/Max plan: the status line and hooks track its 5h/7d limits.
- **Antigravity CLI** (`agy`) logged in to a Google account with an AI Pro quota. Without it only the status line, hooks, `spec` and `handoff` are useful; delegation, reviews and most of the savings need `agy`.
- `bash`, `jq`, `git`; `~/.local/bin` in `PATH`. Linux and macOS; on Windows use WSL.
- Model slugs in `bin/agy-run` match the models available to the author's plan at the time of writing. If `agy models` shows different ones, override them (see [Models](#models)).

## Install (any machine)
```bash
git clone <this repo> ~/ai-workflow && ~/ai-workflow/install.sh
agy login            # once per machine
```

### What `install.sh` changes
It is idempotent and only touches your home directory:
- symlinks `bin/*` into `~/.local/bin/` and each skill into `~/.claude/skills/<name>`. An existing file or directory with the same name is moved to `<name>.bak-<timestamp>`, never deleted;
- `~/.claude/settings.json`: copies it to `settings.json.bak-<timestamp>`, then adds two hooks (`UserPromptSubmit` → `ctx-guard.sh`, `SessionStart` → `handoff-restore.sh`) and sets the status line, **unless you already have your own status line** (left unchanged). Your other settings and hooks are kept.

These skills, hooks and the status line then apply to **every** Claude Code session on the machine. To uninstall: remove the symlinks and the two hook entries (or restore the `.bak` file).

Safety notes: `implement` roles let agy write to the repository it runs in (agy `auto` mode plus a denylist; it never commits or pushes). Run them on a clean or committed tree and review the diff. Keep `.ai/agy-allow` narrow. Nothing here stores credentials; agy and Claude Code keep their own logins.

## Division of labor
| Role (`agy-run <role>`) | Model | Writes? | Used for |
|---|---|---|---|
| `explore` | gemini-4-hydrogen-medium | no | codebase/library research |
| `explore-deep` | gemini-4-neon-medium | no | hard research |
| `review` | gemini-4-neon-medium | no | diff review |
| `cross-review` | gemini-4-neon-medium | no | second opinion on plans/specs/design |
| `security` | gemini-4-neon-high | no | security review of a diff |
| `security-full` | gemini-4-neon-xhigh | no | full-repo audit |
| `implement` | gemini-4-hydrogen-medium | yes | mechanical implementation from a brief (default; `implement-g` is an alias) |
| `implement-c` | claude-sonnet-5-5-medium | yes | same, for hard/subtle tasks; uses the scarcer Claude-and-GPT quota |

### Models
Each role's primary and fallback model can be overridden without editing the script: `AGY_MODEL_<ROLE>` and `AGY_FALLBACK_<ROLE>` (role upper-case, `-` → `_`, e.g. `AGY_MODEL_IMPLEMENT`, `AGY_FALLBACK_CROSS_REVIEW`) as environment variables or as `KEY=value` lines in `~/.config/ai-workflow/models.env` (start from `models.env.example`; the file is parsed, not executed; env wins). `--model` overrides both for one call. A slug starting with `gemini-` counts against the Gemini quota bucket, anything else against "Claude and GPT models".

Quota routing: before each run agy-run checks `agy usage`; if the role's bucket has under `AGY_MIN_QUOTA`% (default 25) left on its 5-hour or weekly limit and the other bucket (Gemini ↔ Claude-and-GPT) has more, it uses the fallback model up front. A quota error mid-run still retries on the other bucket. `--model` or `--no-fallback` disable this.
Read-only roles run with `--mode plan`; they read files with agy's built-in tools and may run only single plain read-only git commands (no chaining/redirects). Write roles run in agy `auto` mode plus a best-effort denylist (destructive git, rm, sudo, network). agy never commits or pushes.

Claude Code skills: `agy-delegate`, `cross-review`, `security-audit`, `handoff`, `spec`, `run-tasks`, `project-setup` (in `claude/skills/`).

## Spec-driven features
A lean take on [superpowers](https://github.com/obra/superpowers) brainstorm/plan/execute and [spec-kit](https://github.com/github/spec-kit) artifacts, without their per-session overhead (superpowers injects ~1.3k tokens on every start/clear; spec-kit's command suite is ~18k tokens plus Python/uv):
- **`spec`** — Claude clarifies (batched questions, agy `explore` for code research), writes `.ai/specs/NNN-slug/{spec,plan,tasks}.md`, gets an agy `cross-review`, asks for approval. Each task carries Files / Refs / Do / Done-when and is tagged `[agy]` (mechanical) or `[claude]` (judgment).
- **`run-tasks`** — `[agy]` tasks go to `agy-run implement` with a narrow brief (explicit list of files to read); Claude verifies each one (diff + check it runs itself), runs a narrow review of the task's diff for logic changes, stages it (`git add`) so the next task's diff is isolated, keeps plan/tasks in sync on deviations, then runs the full check. State is in `tasks.md` checkboxes, so `/handoff` + `/clear` works between tasks.
- Verification discipline (done only on a green check) lives in the project's `AGENTS.md` §5, so it costs nothing extra.

## Context hygiene (cheap /clear)
Claude Code can't clear context by itself, so the workflow makes clearing cheap and well-timed:
- **Status line** (`claude/statusline.sh`): model·effort, context size (green <80k, yellow <150k, red), Pro 5h/7d limit use, `cache cold` when the prompt cache expired.
- **ctx-guard** (UserPromptSubmit hook): warns once per level at 100k / 180k context, and when the cache is cold with ≥50k context (the next reply re-reads everything at full price). Claude also suggests clearing if the new prompt is an unrelated task. Tune with `AIWF_CTX_WARN`, `AIWF_CTX_HIGH`, `AIWF_COLD_MIN`.
- **`/handoff` → `/clear`**: the skill writes `.ai/handoff.md`; the SessionStart hook (startup|clear) injects it into the new session once and archives it to `.ai/handoff.prev.md`.

## Stats
`aiwf-stats [days]` — Claude sessions (API-equivalent cost, max context, latest Pro limits) next to agy calls/tokens per day and agy quota.

## Per project
`aiwf-init [--shared] [DIR]` sets a project up and never overwrites anything:
- `AGENTS.md` — single source of rules (from `templates/AGENTS.md`). agy loads the root `AGENTS.md` automatically (module-level ones are not preloaded: tell agents to read them). `CLAUDE.md` is just `@AGENTS.md`.
- A "Delegated helpers" rule (`templates/delegation.md`) is needed in `AGENTS.md`: otherwise an agy write role follows the project's "commit after work" steps, gets denied and aborts. `aiwf-init` warns if it is missing.
- `.ai/agy-allow` — extra agy permission rules for the **write roles only** (never loaded for read-only roles), generated from the detected stack (gradle, maven, npm/pnpm/yarn/bun, python/uv, cargo, go, make). Never allow `.*` in arguments.
- `.git/info/exclude` gets `.ai/` (handoffs, local rules, local context notes), and also `AGENTS.md`, `CLAUDE.md`, `.claude/` unless `--shared`.

`/project-setup` (skill) wraps `aiwf-init`: detects the stack profile (java-gradle, maven, python, node, rust, go), has agy draft the AGENTS.md placeholders from build files/CI, verifies the commands once, and offers opt-in tools. Defaults are deliberately empty: library-doc questions go to `agy-run explore` (web search, no Claude tokens); context7 MCP only per project (`--scope local`) for fast-moving dependencies; Graphify only as an on-demand CLI for large repos (its hooks/MCP add context every session).

Known limit: agy's terminal sandbox makes `~` read-only, so Gradle (needs `~/.gradle` locks) fails inside agy. Claude runs the build/tests after an agy implementation.

## Logs
`~/.local/state/ai-workflow/usage.jsonl` (one line per agy call: role, model, tokens, time), full responses in `runs/`.

## License
[MIT](LICENSE)
