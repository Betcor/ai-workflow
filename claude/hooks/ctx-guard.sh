#!/usr/bin/env bash
# UserPromptSubmit: warn (once per level) when context is large or the prompt cache
# has expired, so the user can /handoff + /clear instead of paying for a huge context.
# Thresholds (tokens): AIWF_CTX_WARN (default 100000), AIWF_CTX_HIGH (default 180000),
# AIWF_COLD_MIN (default 50000) — min context for the "cache cold" warning.
in=$(cat)
SID=$(jq -r '.session_id // ""' <<<"$in"); [[ -z $SID ]] && exit 0
PROMPT=$(jq -r '.prompt // ""' <<<"$in")
[[ $PROMPT == /* ]] && exit 0                      # slash commands: stay quiet
STATE=${XDG_STATE_HOME:-$HOME/.local/state}/ai-workflow
F=$STATE/sessions/$SID.json; [[ -f $F ]] || exit 0
WARN=${AIWF_CTX_WARN:-100000} HIGH=${AIWF_CTX_HIGH:-180000} COLD=${AIWF_COLD_MIN:-50000}

TOK=$(jq -r '.tok // 0' "$F"); EXP=$(jq -r '.cache_expires // ""' "$F")
MARK=$STATE/sessions/$SID.warned; LAST=$(cat "$MARK" 2>/dev/null || echo 0)
now=$(date +%s); msg="" level=0

exp_s=0; [[ -n $EXP && $EXP != null ]] && exp_s=$(date -d "$EXP" +%s 2>/dev/null || echo 0)
if (( exp_s > 0 && now > exp_s && TOK >= COLD )); then
  msg="Кэш промпта истёк: следующий ответ заново прочитает ~$((TOK/1000))k токенов по полной цене. Если это новая задача — /handoff, затем /clear."
  rm -f "$MARK"   # re-arm size warnings after a break
elif (( TOK >= HIGH )); then level=2
  msg="Контекст ~$((TOK/1000))k токенов — каждый ответ дорогой. Рекомендую /handoff, затем /clear."
elif (( TOK >= WARN )); then level=1
  msg="Контекст ~$((TOK/1000))k токенов. Если переходишь к другой задаче — /handoff, затем /clear."
fi
[[ -z $msg ]] && exit 0
if (( level > 0 )); then (( level <= LAST )) && exit 0; echo "$level" > "$MARK"; fi

ctx="Context is ~$((TOK/1000))k tokens (cost/limit pressure on Claude Pro). If the user's new prompt starts work unrelated to the current thread, first say in one line that they should run /handoff then /clear, then proceed only if it's small. If it continues the current work, just continue."
jq -cn --arg m "⚠ $msg" --arg c "$ctx" \
  '{systemMessage:$m, hookSpecificOutput:{hookEventName:"UserPromptSubmit", additionalContext:$c}}'
