#!/usr/bin/env bash
# Usage: DWIMKIT_SKILL=~/.claude/skills/dwimkit eval/run.sh <results-dir>
# Runs every case with and without the skill, in parallel, Sonnet.
# DWIMKIT_SKILL is the folder of your installed dwimkit skill (the one that holds SKILL.md).
set -u
here=$(cd "$(dirname "$0")" && pwd); out=${1:-$here/results}
skill=${DWIMKIT_SKILL:-}
if [ -z "$skill" ]; then
  echo "DWIMKIT_SKILL is not set. Point it at your installed dwimkit skill folder, e.g.:" >&2
  echo "  DWIMKIT_SKILL=~/.claude/skills/dwimkit eval/run.sh" >&2
  echo "The skill is sold at https://dwimkit.com; this repository does not contain it." >&2
  exit 2
fi
case "$skill" in "~/"*) skill="$HOME/${skill#\~/}" ;; esac
skill=${skill%/}
if [ ! -f "$skill/SKILL.md" ]; then
  echo "DWIMKIT_SKILL=$skill has no SKILL.md. Point it at the dwimkit folder itself, e.g. ~/.claude/skills/dwimkit." >&2
  exit 2
fi
mkdir -p "$out"
run() { # name prompt mode [overlay] [extra allowed tools]
  # Bash stays off unless the case allows a narrow form of it (e.g. Bash(node:*) for the debug case).
  local deny="--disallowedTools Bash"; [ -n "${5:-}" ] && deny=""
  local w; w=$(mktemp -d); cp -r "$here/fixture/." "$w/"; [ -n "${4:-}" ] && cp -r "$here/overlays/$4/." "$w/"; (cd "$w" && git init -q && git add -A && git -c user.email=e@x -c user.name=e commit -qm base)
  # "with" = the documented install: the skill folder plus the one always-apply line
  # (https://dwimkit.com/docs/install, step 3).
  if [ "$3" = with ]; then mkdir -p "$w/.claude/skills/dwimkit"; cp -R "$skill/." "$w/.claude/skills/dwimkit/"
    printf 'Use the dwimkit skill for every request to build, change, fix, restyle, set up or choose something.\n' > "$w/CLAUDE.md"; fi
  # Edit(~/**) and Write(~/**) are denied: no run may write into the real home folder.
  (cd "$w" && claude -p "$2" --model sonnet --setting-sources project --strict-mcp-config --no-session-persistence \
     --allowedTools "Read Glob Grep Edit Write Skill ${5:-}" --disallowedTools "WebFetch WebSearch" "Edit(~/**)" "Write(~/**)" $deny --max-turns 12 < /dev/null \
     > "$out/$1.$3.txt" 2>&1; git add -A >/dev/null; git -c core.pager=cat diff --cached --stat -- . ':!.claude' > "$out/$1.$3.diffstat"; git diff --cached -- . ':!.claude' > "$out/$1.$3.diff")
  rm -rf "$w"
}
# Optional filter: ONLY="debug plan" eval/run.sh <dir> runs just those cases.
while IFS=$'\t' read -r name prompt overlay tools; do
  case "$name" in \#*|"") continue ;; esac
  if [ -n "${ONLY:-}" ] && ! printf ' %s ' "$ONLY" | grep -q " $name "; then continue; fi
  run "$name" "$prompt" without "$overlay" "$tools" & run "$name" "$prompt" with "$overlay" "$tools" &
done < "$here/cases.tsv"
wait; echo done
