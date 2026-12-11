#!/usr/bin/env bash
# Install the AI workflow on this machine: symlinks into ~/.local/bin and ~/.claude/skills.
# Idempotent; existing non-symlink targets are moved to <name>.bak-<timestamp>.
set -euo pipefail
shopt -s nullglob
REPO=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
TS=$(date +%Y%m%d-%H%M%S)

link() {  # src dst
  local src=$1 dst=$2
  mkdir -p "$(dirname "$dst")"
  if [[ -L $dst ]]; then
    [[ $(readlink "$dst") == "$src" ]] && { echo "ok      $dst"; return; }
  fi
  if [[ -e $dst || -L $dst ]]; then
    local bak="$dst.bak-$TS"; [[ -e $bak || -L $bak ]] && bak="$bak-$$"
    mv "$dst" "$bak"; echo "backup  $dst -> $bak"
  fi
  ln -s "$src" "$dst"; echo "linked  $dst -> $src"
}

for dep in agy jq git claude; do
  command -v "$dep" >/dev/null || echo "WARN: '$dep' not found in PATH"
done

for f in "$REPO"/bin/*; do
  if [[ -f $f && -x $f ]]; then link "$f" "$HOME/.local/bin/$(basename "$f")"; fi
done
for d in "$REPO"/claude/skills/*/; do
  d=${d%/}; if [[ -f $d/SKILL.md ]]; then link "$d" "$HOME/.claude/skills/$(basename "$d")"; fi
done

case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "WARN: add ~/.local/bin to PATH";; esac
echo "Done. Check: agy-run (usage), 'agy login --status'."
