#!/usr/bin/env bash
# Claude Code status line: model/effort, context size, Pro rate limits, cache state.
# Also snapshots context + cost per session for ctx-guard.sh and aiwf-stats.
in=$(cat)
STATE=${XDG_STATE_HOME:-$HOME/.local/state}/ai-workflow
mkdir -p "$STATE/sessions"

eval "$(jq -r '
  @sh "SID=\(.session_id // "")",
  @sh "MODEL=\(.model.display_name // "?")",
  @sh "EFFORT=\(.effort.level // "")",
  @sh "TOK=\(.context_window.total_input_tokens // 0)",
  @sh "PCT=\(.context_window.used_percentage // 0 | floor)",
  @sh "H5=\(.rate_limits.five_hour.used_percentage // "" | tostring)",
  @sh "D7=\(.rate_limits.seven_day.used_percentage // "" | tostring)",
  @sh "WARM=\(.prompt_cache.warm | if . == null then "" else tostring end)",
  @sh "EXP=\(.prompt_cache.expires_at // "" | tostring)",
  @sh "COST=\(.cost.total_cost_usd // 0)",
  @sh "CWD=\(.workspace.project_dir // .cwd // "")"
' <<<"$in" 2>/dev/null)"

if [[ -n ${SID:-} ]]; then
  jq -cn --arg sid "$SID" --argjson tok "${TOK:-0}" --argjson pct "${PCT:-0}" \
     --arg exp "$EXP" --arg warm "$WARM" --argjson cost "${COST:-0}" --arg cwd "$CWD" \
     --arg h5 "$H5" --arg d7 "$D7" --argjson ts "$(date +%s)" \
     '{sid:$sid,tok:$tok,pct:$pct,cache_expires:$exp,cache_warm:$warm,cost:$cost,cwd:$cwd,h5:$h5,d7:$d7,ts:$ts}' \
     > "$STATE/sessions/$SID.json.tmp" 2>/dev/null && mv "$STATE/sessions/$SID.json.tmp" "$STATE/sessions/$SID.json"
fi

k=$(( ${TOK:-0} / 1000 ))
c_ctx=32; (( k >= 80 )) && c_ctx=33; (( k >= 150 )) && c_ctx=31
out="${MODEL}${EFFORT:+·$EFFORT}  \e[${c_ctx}mctx ${k}k\e[0m"
[[ -n $H5 && $H5 != null ]] && out+="  5h ${H5%.*}%"
[[ -n $D7 && $D7 != null ]] && out+="  7d ${D7%.*}%"
[[ $WARM == false ]] && out+="  \e[33mcache cold\e[0m"
printf '%b' "$out"
