# DWIMkit, the open parts

DWIMkit is an Agent Skill that makes coding agents (Claude Code, Codex, Cursor, Gemini CLI, Copilot and
others) do what you mean: keep your standing orders across sessions, ask only questions that
change the work, stay in scope, prove results, and stop before irreversible or paid steps. The skill
itself is paid. This repository holds the parts that are open, under the MIT license:

| Path | What |
|---|---|
| `SPEC.md` | The `.dwim/` project folder and the `<!-- dwim:orders -->` block, version 1.0: an open format for keeping a user's intent, decisions, lessons, taste, checks and standing orders where any agent can read them. |
| `eval/` | The eval harness and its results: the same requests run with and without the skill on a small fixture project, judged from the transcripts. |
| `skills/dwimkit-install/` | The free installer skill. It downloads the paid skill for someone who has an install key; it contains no DWIMkit instructions. |

## The format

`SPEC.md` is written so that any agent, editor or script can implement it, with or without DWIMkit. In
short: a `.dwim/` folder in the project (`intent.md`, `orders.md`, `decisions.md`, `lessons.md`,
`taste.md`, `checks.md`), a person-level profile at `~/.dwim/profile.md`, and standing orders copied into
the files agents always load (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, Cursor rules) inside one marked
block, one order per line. DWIMkit reads and writes this format; so can anything else.

## What is paid

The skill itself (its instructions, references and templates) is not in this repository and is not MIT
licensed. It is sold at https://dwimkit.com: $49 one-time at the launch price until 2027-03-31, $199
regular.

## Run the eval with your own copy

You need the Claude Code CLI (signed in), `git`, `python3` and `node`, and an installed copy of the
`dwimkit` skill.

```bash
DWIMKIT_SKILL=~/.claude/skills/dwimkit eval/run.sh             # every case, with and without the skill
DWIMKIT_SKILL=~/.claude/skills/dwimkit eval/run-sticky.sh      # do standing orders survive a new session
```

`DWIMKIT_SKILL` is the folder that holds the skill's `SKILL.md`. Each case runs two headless sessions on
your account, so a full run uses real quota. Outputs go to `eval/results*/` (git-ignored). Details,
cases and the published results: `eval/README.md`.

## Install the skill

With an install key from https://dwimkit.com/account, copy `skills/dwimkit-install/` into your agent's
skills folder (e.g. `~/.claude/skills/`) and ask the agent to install DWIMkit, or follow
https://dwimkit.com/docs/install.

## License

MIT, see `LICENSE`. That covers the files in this repository only.
