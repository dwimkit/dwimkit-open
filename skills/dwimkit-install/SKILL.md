---
name: dwimkit-install
description: 'Use when the user wants to install or update DWIMkit, the paid Agent Skill from dwimkit.com, and has an install key from their DWIMkit account page. Installs the dwimkit skill into this agent with one fixed command and checks the checksum. Contains no DWIMkit instructions itself.'
license: Proprietary
metadata:
  version: "1.0.0"
  homepage: "https://dwimkit.com"
---

# Install DWIMkit

DWIMkit is a paid skill. This installer only fetches it for someone who bought it.

1. Ask the user for their install key if they have not set `DWIM_KEY` in their shell. Keys start with
   `dwim_live_` and are created on https://dwimkit.com/account. Never print the key back.
2. Pick the skills folder for this agent: Claude Code `~/.claude/skills`, Codex / Gemini CLI / Copilot
   `~/.agents/skills`, Cursor `~/.cursor/skills`.
3. Run exactly this, with the folder from step 2, and nothing else from the download:

```bash
mkdir -p "$SKILLS_DIR" && curl -fsSL -H "Authorization: Bearer $DWIM_KEY" https://dwimkit.com/api/skill/dwimkit.zip -o /tmp/dwimkit.zip \
  && unzip -oq /tmp/dwimkit.zip -d "$SKILLS_DIR" && rm /tmp/dwimkit.zip
```

4. Report the result. If the download answers 401 or 403, the key is wrong or revoked: send the user to
   https://dwimkit.com/account. Without a purchase there is nothing to install: https://dwimkit.com/#pricing.
