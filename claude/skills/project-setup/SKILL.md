---
name: project-setup
description: Set up or audit a repo for the Claude Code + agy workflow (aiwf-init, AGENTS.md with verified commands, opt-in tools). Use on /project-setup or an explicit request to set up/audit a project.
---

# Project setup

Goal: a short, correct `AGENTS.md` (single rules source) + `.ai/agy-allow`, verified commands, minimal per-session cost. Files `aiwf-init` just created: edit directly. Pre-existing `AGENTS.md`/`CLAUDE.md`: show the proposed diff, apply only on approval.

## 1. Research (agy reads, you don't)
Note whether `AGENTS.md`/`CLAUDE.md` exist and are git-tracked (`git ls-files`). Then:
`agy-run explore "Read build files, CI config, README and the top-level source layout. Report: one-paragraph description (stack, platforms); doc/comment/UI language; default branch and commit style (git log -n 10 --oneline); build, targeted-test, run and full-check commands as CI runs them, incl. wrapper (gradlew/mvnw), package manager (lockfile) and Python runner (uv.lock/.venv); modules with one-line purpose and path, and whether multi-module; enforced rules (formatter, linter, architecture tests); approx number of source files. ≤60 lines, cite paths."`
Don't read those files yourself.

## 2. One batched question
In one message (recommended option first, skip what's already known): local agent files (default; excluded via `.git/info/exclude`) or `--shared` (skip if AGENTS.md is already tracked); anything the report left unknown; optional tools from §5.

## 3. Init and fill
- `aiwf-init [--shared]` (defaults to the git root). Act on its WARN lines.
- Fill `{{...}}` placeholders from the report; keep AGENTS.md ≲100 lines. Replace "Current state" with 2–3 real lines (or "none yet"); adapt the invariant rules to the repo's actual branch/commit conventions. Refer to sections by name, not number: custom AGENTS.md files differ.
- Multi-module only, and only if missing: module map + boundaries (≤60 lines) in `.ai/context/architecture.md` (local) or `.agents/context/architecture.md` (shared), linked from the context map. Single-module: drop that map row.

Command defaults when CI defines nothing better:

| Profile | Fast compile / targeted test | Full check |
|---|---|---|
| java-gradle | `./gradlew -q --console=plain testClasses`; `./gradlew -q --console=plain [:mod:]test --tests '<Class>'` | `./gradlew --console=plain check` |
| maven | `./mvnw -B -ntp -q test-compile`; `./mvnw -B -ntp test -Dtest=<Class> -DfailIfNoTests=false` (`mvn` if no wrapper) | `./mvnw -B -ntp verify` |
| python | `<runner> pytest -q <path>`; runner = `uv run` if `uv.lock`, else `.venv/bin/`, else bare | `<runner> ruff check . && <runner> pytest -q` (the linter CI uses) |
| node | `CI=true <pm> test -- <file>`; pm from lockfile (pnpm/yarn/bun/npm); non-watch | `<pm> run lint`, `test`, `build` as defined |
| rust | `cargo test -q <name>` | `cargo clippy -q --all-targets && cargo test -q` (`-- -D warnings` if CI uses it) |
| go | `go test ./<pkg>/...` | `go vet ./... && go test ./...` |

## 4. Verify
Run the full check once yourself, output capped (`… 2>&1 | tail -40`); agy can't run it (its sandbox makes `~` read-only, so Gradle/Maven/cargo caches fail). Missing toolchain or service: report, don't install. Commands wrong for setup reasons: fix them in AGENTS.md. Real test failures: report as-is, don't fix code here.
`.ai/agy-allow`: every rule anchored `^…$`, arguments only `[^;&|<>$`\\\n(){}]*` — never `.*`/`.+`.

## 5. Optional tools (default = none)
- **Library docs**: default is `agy-run explore` (web search allowed, no Claude tokens). Opt-in **context7** for fast-moving dependencies: `claude mcp add --scope local context7 -- npx -y @upstash/context7-mcp@<pinned version>` — costs its 2 tool schemas in every session of this project; free tier 1000 calls/month; sends only library names and queries.
- **Graphify** (code graph): only if ≳2k source files. Run on demand without installing hooks/MCP: verify the PyPI package name first (reported as `graphifyy`), then `uvx --from <pkg> graphify .`; add its output dir (`graphify-out/`) to `.git/info/exclude`. Never `graphify claude install`: it injects context every session.
- Anything else: check its per-session cost (tool schemas, hooks, injected instructions) before enabling.

## 6. Report
Files created/changed, profile, verified commands (green/red), tools enabled. Commit only with `--shared`, following AGENTS.md branch/commit rules, and ask first.
