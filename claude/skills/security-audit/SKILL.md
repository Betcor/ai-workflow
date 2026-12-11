---
name: security-audit
description: Security review delegated to agy (Gemini Neon). Use for changes touching input parsing, file/process/network handling, auth, secrets, serialization, dependencies or CI config; before releases; or when the user asks for a security check or audit.
---

# Security audit via agy

Security review is agy's job; your job is to verify and fix.

## Scope
- Changed code (default):
  ```bash
  agy-run security "Security review of the uncommitted changes (git diff). Context: <what the change does>."
  agy-run security "Security review of git diff main...HEAD. Context: <...>."
  ```
- Whole repository (slow and expensive; before releases or on request):
  ```bash
  agy-run security-full "Full security audit of this repository." --max-chars 12000 --timeout 30m
  ```

## After the report
1. Save it: copy the `full=` file to `.ai/reports/security-<YYYY-MM-DD>.md`.
2. Verify each CRITICAL/HIGH finding against the code; mark false positives explicitly.
3. Fix confirmed issues (or delegate mechanical fixes via agy-delegate), then rerun `security` on the fix diff.
4. Tell the user: confirmed issues by severity, what was fixed, what was dismissed and why.

Don't run it for changes with no security surface (docs, styling, pure refactors of internal logic).
