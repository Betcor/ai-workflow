---
name: handoff
description: Save a compact handoff of the current work to .ai/handoff.md so the user can /clear and continue in a fresh, cheap context (restored automatically on the next session start). Use when the user types /handoff, or agrees to clear context.
---

# Handoff before /clear

Write `<project root>/.ai/handoff.md` (git root, else cwd). First make sure `.ai/` is ignored locally:
`mkdir -p .ai && (grep -qxF '.ai/' .git/info/exclude 2>/dev/null || echo '.ai/' >> .git/info/exclude)` (skip the exclude part outside git).

Content — max ~60 lines, English, facts only, no narration:
```
# Handoff <YYYY-MM-DD HH:MM>
## Goal            — what we're doing and why (1–3 lines)
## Done            — finished steps, with commits/files
## State           — what's in progress, uncommitted changes, failing tests
## Decisions       — choices made and the reason (so they aren't re-litigated)
## Next steps      — ordered, concrete
## Key files       — path — why it matters (only the ones the next step needs)
## Gotchas         — traps discovered, commands that work
```
Don't paste code or long outputs; point to paths and plans in `.ai/` instead.

Then tell the user in one line: handoff saved — run `/clear`, the next session picks it up automatically.
