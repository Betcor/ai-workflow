## Delegated helpers
Applies when your task came as "IMPLEMENTATION TASK delegated by a senior engineer" (agy-run) or you run as a sub-agent:
- Do only the task. Skip post-work steps (ADR, journal, status updates, commit/push): the main agent does them.
- Never run state-changing git commands: they are denied and abort your run.
- Run only targeted checks with the commands allowed in `.ai/agy-allow`; the main agent runs the full check.
- End with the report format the task asks for.
