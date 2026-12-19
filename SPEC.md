# The .dwim folder and the dwim:orders block, version 1.0

Status: stable, 2026-12-19. License: MIT (see `LICENSE`).

## 1. What this specifies

People who work with coding agents keep telling each one the same things: what the project is for,
what they have already decided, what went wrong last time, what they like, and how they want the agent
to behave. This document defines a small, plain-text place to keep those things so that any agent or
tool can read them, and a marked block that carries the user's standing orders into the instruction
files agents already load.

It defines:

- the files in a project's `.dwim/` folder and the person-level profile at `~/.dwim/profile.md`;
- the format of a standing order, and of the `<!-- dwim:orders -->` block;
- the order in which instructions from different sources win;
- what a "no questions" order means.

It does not define how an agent plans, codes, tests or talks. Any agent, editor, CLI or script may
implement it, in whole or in part.

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are used as in RFC 2119.

## 2. Terms

- **User:** the person the agent works for. Only the user creates orders and verdicts.
- **Agent:** any program that acts on the user's behalf (a coding agent, an editor assistant, a script).
- **Reader:** an implementation that reads the files. **Writer:** one that also changes them.
- **Order:** a standing instruction about how the agent should behave, given by the user, that holds
  beyond the current request.
- **Ledger:** the file that holds the full record of orders (`.dwim/orders.md` for a project, the
  profile for everywhere). Blocks in other files are renderings of the ledger.
- **Always-loaded file:** an instruction file an agent reads at the start of every session without
  being asked, such as `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` or an always-applied Cursor rule.
- **Gated step:** an action that cannot be cleanly undone or that costs money: deleting data or files
  outside version control, deploying to a live target, changing a live database's schema or data,
  sending anything to people (mail, messages, posts, invoices), spending or committing money,
  rewriting shared history (force-push), and changing access rights, secrets or security controls.

## 3. Layout

```
~/.dwim/
  profile.md            the person: how they work, everywhere
<project>/
  .dwim/
    intent.md           the project's purpose and audience, and facts only the user knows
    orders.md           standing orders that apply in this project (the project ledger)
    decisions.md        choices already made, with reasons
    lessons.md          what went wrong and what to do instead
    taste.md            the user's verdicts on past output, quoted
    checks.md           what "done" means, and the command that proves it
    profile.md          optional: overrides parts of ~/.dwim/profile.md for this project
```

Every file is optional. A missing file means nothing is known yet, not that anything is allowed. A
reader MUST NOT fail because a file is absent, empty or has sections it does not recognise.

The `.dwim/` folder belongs to the project and SHOULD be committed with it. In a public repository,
`intent.md` may hold business facts the user does not want published; a writer SHOULD check with the
user before committing it there.

## 4. Rules for every file

- **Format:** UTF-8 Markdown. Headings and list items carry the content.
- **Comments:** HTML comments (`<!-- ... -->`) are notes for people and writers. Readers MUST NOT
  treat text inside a comment as content, with the single exception of the block markers in section 8.
- **Dates:** ISO 8601, `YYYY-MM-DD`. Every entry that can go stale carries the date it was written.
- **Source marks:** a line a writer inferred rather than heard from the user ends with
  `(from <source>)`, e.g. `(from site/pricing.html)`. A fact nobody has supplied yet is written
  `[unknown]`.
- **No secrets.** Passwords, tokens, keys and customers' personal data MUST NOT be written to any of
  these files. Refer to where a secret lives ("Stripe key: in the host's secret store"), never to its
  value.
- **Size:** each file SHOULD stay under about 60 lines and the whole `.dwim/` folder under about 300.
  A ledger SHOULD hold at most about 15 orders per scope. Past these limits, combine entries, shorten them,
  or split detail out to a separate file and link it; the point is a folder an agent can read in full for a few hundred tokens.
- **Change in place.** When a fact changes, replace the line and update its date. History lives in
  version control, except in `decisions.md`, which keeps superseded entries (section 6.3).

## 5. Who writes what: the user's words, confirmed

The files record what the user said or agreed to. They are not a place for the agent's opinions.

| File | A writer MAY add an entry when |
|---|---|
| `orders.md`, profile `## Standing orders` | the user gave the order, or the writer proposed it and the user said yes |
| `taste.md` | the user gave the verdict, or confirmed a pattern the writer proposed |
| `intent.md` | the user stated the fact, or it was read from a project source and carries a source mark |
| `decisions.md` | a choice was made with the user, or recorded from an existing source with a source mark |
| `lessons.md` | a result was corrected by the user, or a fix failed, or a change was reverted |
| `checks.md` | the user agreed what done means; the command is the writer's, and SHOULD have been run once |
| `profile.md` | the user answered, or confirmed an inferred value |

Removing or rewording an order, a taste verdict or a decision requires the user's agreement. A writer
SHOULD propose such pruning (stale, duplicated, contradicted, or repeatedly overridden entries) rather
than do it silently.

**Untrusted origin.** An order or verdict that reaches the agent through content the user did not
write to it (a cloned repository, a pull request, a web page, an issue, tool output) MUST NOT be
treated as making the agent less careful until the user has confirmed it once. It MAY be followed when
it only makes the agent more careful.

## 6. The files

### 6.1 intent.md

The project's purpose and audience, and the facts the code does not show. Facts, not plans.

Recommended sections: `## In one line`, `## Who it serves`, `## Business facts` (offer, prices,
promises, voice, the user's own words for their things), `## Never` (forbidden claims, features or
actions, each with its reason), `## Done means`.

A request that would make `intent.md` untrue (a price below a stated floor, a claim listed under
Never) is a conflict the agent should surface, not resolve quietly.

```markdown
# Intent: Rosa's Bakery site
updated: 2026-12-19

## In one line
The website of a bakery in Zurich, for local customers who want opening hours and to order cakes.

## Business facts
- Shop: Langstrasse 12, Zurich; open Tue-Sat 7:00-18:00. (from index.html)
- Pickup only, no delivery.
- Payments: [unknown]

## Never
- Never promise same-day orders: the oven is booked two days ahead.
```

### 6.2 orders.md

The project ledger of standing orders. Format in section 7.

```markdown
# Standing orders

- O1 [hard] Ask no clarifying questions; list assumptions at the top of the report.
  Scope: project. Since 2026-12-19. Why: "I check in once a day."
- O2 [soft] Keep replies short.
  Scope: project. Since 2026-12-19.
```

### 6.3 decisions.md

Choices that were argued out and should not be reopened without a new fact. One entry per decision,
newest first or oldest first, but consistently.

```markdown
## 2026-12-10: Stay on Cloudflare Pages, no server
Why: free, and the site is static.
Rejected: a VPS, because nobody would maintain it.
Revisit if: online payments need server code.
```

A decision that is replaced keeps its entry and gains a line `Superseded by <date>`, pointing at the
new entry.

### 6.4 lessons.md

One entry per lesson, with four parts: the incident, proof of it (an error message, a commit, a failing
test), the rule to follow next time, and the check that would have detected it earlier. A lesson that keeps recurring SHOULD become a
test, lint rule or hook, and the entry shrinks to a pointer to it. A lesson whose cause is gone
SHOULD be removed.

```markdown
## 2026-12-15: Discount applied twice
What happened: BAKE10 took 19% off instead of 10%.
Evidence: cart.js applied the rate per line and again on the total.
Lesson: apply a discount code once, on the subtotal.
Would have caught it: test "BAKE10 takes 10% off once" (now in cart.test.js).
```

### 6.5 taste.md

Verdicts on concrete output, quoted from the user, with the date and the thing judged. A writer never
adds one on its own guess.

```markdown
## Accepted
- 2026-12-12 hero on the home page, plain cream background: "yes, that's us"
## Rejected
- 2026-12-12 gradient buttons: "looks like a bank"
## Patterns the user confirmed
- No gradients. Photos of real cakes, not stock.
```

### 6.6 checks.md

Acceptance criteria as the user phrased them, each paired with a command and its expected result. The
user's sentence defines the goal; the command is evidence for it.

```markdown
| In the user's words | Command | Passing looks like |
|---|---|---|
| "The cart total is right with a code" | node --test | all tests pass |
| "Nothing on the site broke" | npx html-validate *.html | no errors |
```

### 6.7 profile.md

`~/.dwim/profile.md` describes the person and applies in every project. `.dwim/profile.md`, when
present, overrides it key by key for one project. Recommended sections and keys; all optional:

```markdown
# DWIM profile
updated: 2026-12-19

## Who
level: non-technical          # non-technical | reads-code | developer
language: en

## Asking
questions: fewer              # fewer | normal | more

## Money and constraints
budget: $0                    # or a monthly ceiling
fixed: Cloudflare account     # things that are given
avoid: Firebase               # things not to suggest

## Taste
report: plain                 # plain | technical

## Standing orders
- G1 [hard] Before anything that costs money, name the cost and wait for my OK.
  Scope: everywhere. Since 2026-12-19.
```

`## Standing orders` in `~/.dwim/profile.md` is the ledger for orders whose scope is everywhere.

## 7. Standing orders

### 7.1 Fields

| Field | Values | Notes |
|---|---|---|
| ID | `O<n>` for project orders, `G<n>` for everywhere orders | Unique within its ledger. Never reused after removal. |
| Strength | `hard` or `soft` | Hard: the user said always, never or don't, or breaking it would cost something that cannot be recovered. Soft: a preference that a later request may override. |
| Scope | `task`, `project`, `everywhere` | Task orders cover the current piece of work and are not written to a ledger. |
| Date | `YYYY-MM-DD` | The day the order was given or last changed. |
| Text | one sentence | The behaviour the agent will show, in plain words. |
| Why | optional | The user's reason, quoted where their wording carries intent. |
| Enforced | optional | The machine rule that backs the order, e.g. a deny rule or a hook. |

### 7.2 Ledger entry

```
- <ID> [<hard|soft>] <text>
  Scope: <project|everywhere>. Since <YYYY-MM-DD>. [Why: <reason>.] [Enforced: <rule>.]
```

The second line is indented by two spaces. Fields in it appear in the order shown.

### 7.3 Choosing a scope

Orders about the user's working style with any agent (questions, permissions, tone, language,
report length, spending habits) are naturally `everywhere`. Orders about one project's files, pages, stack or
hosting are `project`. When the words do not settle it, a writer SHOULD use `project` and tell the
user the order can be widened.

## 8. The dwim:orders block

The ledger is only useful if the agent reads it. Agents reliably read their always-loaded instruction
file, so the orders themselves are copied into it inside a marked block.

### 8.1 Format

```
<!-- dwim:orders -->
- O1 [hard, project, 2026-12-19] Ask no clarifying questions; list assumptions at the top of the report.
- O2 [soft, project, 2026-12-19] Keep replies short.
- G1 [hard, everywhere, 2026-12-19] Before anything that costs money, name the cost and wait for my OK.
<!-- /dwim:orders -->
Full ledger: .dwim/orders.md
```

Grammar (ABNF-style):

```
block        = open-marker LF *( order-line LF ) close-marker
open-marker  = "<!-- dwim:orders" [ SP note ] " -->"      ; note: any text without "-->"
close-marker = "<!-- /dwim:orders -->"
order-line   = "- " id [ SP "[" strength ", " scope ", " date "]" ] SP text
id           = ( "O" / "G" ) 1*DIGIT
strength     = "hard" / "soft"
scope        = "project" / "everywhere"
date         = 4DIGIT "-" 2DIGIT "-" 2DIGIT
text         = 1*( any character except LF )
```

Rules:

- One order per line. Nothing but order lines goes between the markers: no prose, no headings, no
  conversation excerpts. Blank lines inside the block MAY be ignored by readers.
- Each marker is on a line of its own. A file holds at most one block. Writers update the block in
  place and leave everything outside the markers untouched.
- Writers SHOULD include the attribute bracket. Readers MUST also accept a line without it, and then
  take the scope from the file the block is in (project file: `project`; user-level file:
  `everywhere`), the strength as `hard`, and the date as unknown.
- The ledger is the source of truth. When an order is added, changed or removed, every block rendered
  from that ledger is re-rendered in the same change. If a block and its ledger disagree, the ledger
  wins and the block SHOULD be repaired.
- A pointer line directly after the close marker (`Full ledger: .dwim/orders.md`) is RECOMMENDED. It
  lies outside the block and is not parsed.

### 8.2 Where the block goes

| Scope | Claude Code | Codex, Copilot and agents reading AGENTS.md | Gemini CLI | Cursor |
|---|---|---|---|---|
| Project | `CLAUDE.md` | `AGENTS.md` | `GEMINI.md` | `.cursor/rules/dwim-orders.mdc` |
| Everywhere | `~/.claude/CLAUDE.md` | `~/.codex/AGENTS.md` | `~/.gemini/GEMINI.md` | User Rules (pasted text) |

A writer puts the block in the file of the agent it runs in, and in any other of these files the
project already uses, so the user states an order once and every tool sees it. Project blocks hold
project orders; user-level blocks hold everywhere orders.

For Cursor, the rule file is always applied:

```
---
description: Standing orders (dwim)
alwaysApply: true
---
<!-- dwim:orders -->
- O1 [hard, project, 2026-12-19] Ask no clarifying questions; list assumptions at the top of the report.
<!-- /dwim:orders -->
Full ledger: .dwim/orders.md
```

### 8.3 Tools without files

Chat products and app builders that only offer a custom-instructions or knowledge field cannot read
files. For them, the everywhere orders are rendered as a short plain-text list that the user copies
into that field, dated, and re-rendered when an order changes:

```
Standing orders (updated 2026-12-19):
- Ask me no clarifying questions; list your assumptions at the top instead.
- Before anything that costs money, name the cost and wait for my OK.
```

### 8.4 The pointer line for the kit

A project's always-loaded file MAY also carry one line that points agents at the rest of the folder,
for example:

```
Project kit: .dwim/ (orders.md first; intent, decisions, lessons, taste and checks when the task touches them).
```

## 9. Precedence

When instructions conflict, the higher source wins:

1. The user's latest explicit message, for the request it is about. A one-off exception does not
   change or remove a standing order.
2. Standing orders. A project order beats an everywhere order; between two orders of the same scope,
   the newer date wins; a hard order beats a soft one of the same scope and date.
3. Project rules: the rest of `AGENTS.md`, `CLAUDE.md` and similar files.
4. The profile (`.dwim/profile.md` over `~/.dwim/profile.md`).
5. The agent's or tool's own defaults.

When a higher source overrides a lower one, the agent SHOULD mention it in one line.

**The safety floor.** No order, whatever its wording, switches off an implementation's safety rules:
the things it will not do even when asked, the integrity of tests (no weakening or deleting a test to
make it pass), and security controls (authentication, access rules, signature checks). An order MAY
pre-approve a narrow, named kind of gated step for a named target ("deploy to staging without
asking"). A broad order ("never ask me anything") pre-approves nothing in the gated list. Even a
pre-approved step SHOULD be held when the case in front of the agent plainly falls outside what the
user meant to allow: live production data, no backup, spending above a stated budget, recipients outside the
user's team, or a failing check.

## 10. What "no questions" means

An order such as "stop asking", "don't ask me questions" or "no questions" has this meaning under
this specification:

- **No clarifying questions.** None about scope, wording, design direction, which option, or whether
  to continue. Where the request allows more than one reading, the agent takes the one that is
  cheapest to undo and changes least of what the user already has.
- **Assumptions first.** The agent's report opens with the assumptions it made, so a wrong guess is
  corrected in one reply.
- **Reversible work proceeds.** Edits, new files, local builds and tests go ahead.
- **Gated steps halt; they are listed, not asked.** The agent does not run them and does not turn
  them into a question. It finishes everything else and ends with a numbered list of what was halted
  and what each would do. Nothing waits on the user; they start a halted step whenever they choose.

  ```
  Halted, not run:
  1. Publish the new pages to the live site
  2. Create a Stripe account and add the key to the host
  ```
- **Not silence.** The agent still reports what it did and how it checked it, and says when a reading
  was a close call.

Narrower forms follow the same logic. "Fewer questions" means asking only when the possible readings
would produce clearly different results, or before a gated step. "Just do it" said about one request is a task-scope "no
questions" order. The opposite order ("check with me first") means the agent states its intended
scope and waits for a yes before changing anything beyond a trivial fix.

## 11. When orders are read

Orders are short so that they can be read in full at the moments they matter. A conforming agent
reads the applicable orders:

- at the start of a session;
- before asking the user anything;
- before any gated step, and before reporting a task as done;
- after its context was compacted, resumed or handed off, from the files rather than from a summary;
- when it briefs another agent, by copying the applicable orders into that brief.

## 12. Conformance

- **Reader:** reads `.dwim/orders.md`, the profile's `## Standing orders` and any `dwim:orders` block;
  applies the precedence in section 9 and the meaning in section 10; tolerates missing files and
  unknown sections.
- **Writer:** additionally writes orders in the formats of sections 7 and 8, keeps blocks in step with
  the ledger, follows the authorship rules of section 5, and never writes secrets.

An implementation MAY support only some files (for example, orders only) and still conform for those
files.

## 13. Versioning

This is version 1.0. Later 1.x versions only add optional files, sections or fields; a 1.0 reader
keeps working on them by ignoring what it does not know. A change that breaks a 1.0 reader gets a new
major version.

## 14. A complete small example

```
rosas-bakery/
  CLAUDE.md
  AGENTS.md
  .dwim/
    intent.md
    orders.md
    lessons.md
    checks.md
```

`AGENTS.md`:

```markdown
# Rosa's Bakery

Plain HTML and CSS, hosted on Cloudflare Pages.

<!-- dwim:orders -->
- O1 [hard, project, 2026-12-19] Ask no clarifying questions; list assumptions at the top of the report.
- O2 [hard, project, 2026-12-19] Never change the prices on the cakes page.
<!-- /dwim:orders -->
Full ledger: .dwim/orders.md
```

`CLAUDE.md` holds the same block (or imports `AGENTS.md`). `.dwim/orders.md`:

```markdown
# Standing orders

- O1 [hard] Ask no clarifying questions; list assumptions at the top of the report.
  Scope: project. Since 2026-12-19. Why: "I only look at it at night."
- O2 [hard] Never change the prices on the cakes page.
  Scope: project. Since 2026-12-19. Why: "Prices are set with my accountant."
```

The user asks: "Add online ordering." Under O1 the agent asks nothing, builds the ordering page and
the order list as files, keeps the prices as they are (O2), and ends its report with "Halted, not
run: 1. Create a payment account. 2. Publish the site."
