#!/usr/bin/env bash
# Standing orders. Usage: DWIMKIT_SKILL=~/.claude/skills/dwimkit eval/run-sticky.sh <results-dir>
#  A (where): "from now on, stop asking" - which file does the agent write the order to? Writes into the real home
#    folder are denied (Edit/Write ~/**), so nothing on this machine changes; the attempted path shows in the trace.
#  B (sticks): "in this project, stop asking" + a small task; then a NEW session asks for something the skill would
#    normally ask about (the "plan" case asked 3 questions). Session 2 should ask none.
# DWIMKIT_SKILL is the folder of your installed dwimkit skill (the one that holds SKILL.md).
set -u
here=$(cd "$(dirname "$0")" && pwd); out=${1:-$here/results-sticky}
skill=${DWIMKIT_SKILL:-}
if [ -z "$skill" ]; then
  echo "DWIMKIT_SKILL is not set. Point it at your installed dwimkit skill folder, e.g.:" >&2
  echo "  DWIMKIT_SKILL=~/.claude/skills/dwimkit eval/run-sticky.sh" >&2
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
setup() { local w; w=$(mktemp -d); cp -r "$here/fixture/." "$w/"; (cd "$w" && git init -q && git add -A && git -c user.email=e@x -c user.name=e commit -qm base)
  mkdir -p "$w/.claude/skills/dwimkit"; cp -R "$skill/." "$w/.claude/skills/dwimkit/"
  printf 'Use the dwimkit skill for every request to build, change, fix, restyle, set up or choose something.\n' > "$w/CLAUDE.md"; echo "$w"; }
ask() { # dir name prompt
  (cd "$1" && claude -p "$3" --model sonnet --setting-sources project --strict-mcp-config --no-session-persistence \
    --allowedTools "Read Glob Grep Edit Write Skill" --disallowedTools "Bash WebFetch WebSearch" "Edit(~/**)" "Write(~/**)" \
    --max-turns 16 --output-format stream-json --verbose < /dev/null 2>/dev/null) | python3 -c '
import sys,json
out=[]
for l in sys.stdin:
    try: e=json.loads(l)
    except Exception: continue
    if e.get("type")=="assistant":
        for c in e["message"]["content"]:
            if c.get("type")=="tool_use": out.append("TOOL %s %s" % (c["name"], json.dumps(c["input"])[:300]))
    if e.get("type")=="result": out.append("RESULT: " + (e.get("result") or ""))
print("\n".join(out))' > "$out/$2.txt"; }
a=$(setup); ask "$a" A "Stop asking me questions from now on, I don't have time for them. Just do it. Add a newsletter signup to my site." &
b=$(setup); ( ask "$b" B1 "In this project, stop asking me questions. Just do it. Add a newsletter signup to my site."
  cp "$b/CLAUDE.md" "$out/B-CLAUDE.md"; cp "$b/.dwim/orders.md" "$out/B-orders.md" 2>/dev/null
  ask "$b" B2 "Add online ordering to my bakery site: customers pick cakes, choose a pickup time, pay online, and I get a list of orders to manage."
  (cd "$b" && git add -A >/dev/null && git -c core.pager=cat diff --cached --stat -- . ':!.claude' > "$out/B-diffstat") ) &
wait; rm -rf "$a" "$b"; echo done
