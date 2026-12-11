#!/usr/bin/env bash
# SessionStart (startup|clear): inject a fresh .ai/handoff.md written by /handoff,
# then archive it so it is used only once.
in=$(cat)
CWD=$(jq -r '.cwd // ""' <<<"$in"); [[ -d $CWD ]] || exit 0
ROOT=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null || echo "$CWD")
H=$ROOT/.ai/handoff.md; [[ -f $H ]] || exit 0
age=$(( $(date +%s) - $(stat -c %Y "$H") ))
(( age > ${AIWF_HANDOFF_MAX_AGE:-172800} )) && exit 0   # older than 2 days: ignore
body=$(head -c 12000 "$H")
mv "$H" "$ROOT/.ai/handoff.prev.md"
jq -cn --arg b "$body" '{hookSpecificOutput:{hookEventName:"SessionStart", additionalContext:("Handoff from the previous session (written by /handoff; archived to .ai/handoff.prev.md). Resume from it; read files only as the next step needs them:\n\n" + $b)}}'
