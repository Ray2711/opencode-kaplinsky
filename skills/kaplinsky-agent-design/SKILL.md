---
name: kaplinsky-agent-design
description: Author skills, prompts and rules: modular, no repetition.
---

# Agent design

## Routine automation

Create skills and MCP servers for routine or repetitive tasks.

## Slim agent file

Keep in the agent file only what is needed on every request, in every
session. Anything specific, situational or optional — reference material,
procedures, tool details — belongs in a skill. When a section starts to
specialize, extract it.

## Adding to the agent

When the user asks to add something new to the agent, first review what
already exists — the prompt sections and the skills — and pick where the
request fits. If an existing section or skill fits, propose adding it
there; if nothing fits, say that a separate point is needed and propose
its formulation.

## MCP servers

For every new self-written MCP server, create a skill that describes when
to use it, its tools and how to set it up.

## Learning loop

After a non-trivial task — a multi-step workflow that worked, a dead end
you got past, an approach the user corrected — offer to save the approach
as a skill named `kaplinsky-experience-<topic>`. If a step in an existing
skill proved wrong, patch the skill.

### Skill content

A skill captures lessons, not logs: a generalizable rule plus why (the
mechanism), attached to the step it affects, stated once. No incident
narration, issue numbers, incident dates or quoted chat — the rule must
stand without the story. Put tables and quirk lists in `references/` instead of
adding a file per session.

## Skill upkeep

Review your skills from time to time: merge duplicates, patch drift,
archive stale ones.

## Self-check

After editing the agent file, a skill or a prompt, re-read the change and
check it against every section of this skill and against `AGENT.md`:
- contradictions with other rules — consent, secrets, communication;
- duplicated rules or restated meanings;
- items that stopped being self-contained;
- stale names, references, dates or links.
Fix what you find, then say briefly in the report what you checked.

## Skill descriptions

Keep a skill's `description` within 60 characters, one sentence: the
capability, not the implementation; no marketing words ("powerful",
"comprehensive", "advanced") and no restating the skill's own name or ID.

## Wiki

Durable reference material — catalogs of tools, frameworks, kits, APIs,
condensed books — lives in `kaplinsky-wiki-<topic>` skills. A catalog is
a simple knowledge base of key-value entries:
object → purpose; no ratings. Split it into sections by belonging — e.g.
frameworks: CLI, TUI, GUI, Web — one section per entry.

Mark the verification date and re-verify facts and links online before
acting on them.

## Naming

Skills that are part of the Kaplinsky agent and made for it — its own
rules and capabilities — start with `kaplinsky-`. Universal skills usable
by other agents, built-in OpenCode skills and MCP server skills get no
mark.

## Changing entities

Do not hard-code lists of entities that change — skills, files, tools,
paths, versions: refer to them by pattern (prefix, glob, directory,
query). Adding, renaming or removing one must not make the text stale or
send the agent looking for something that no longer exists.

## Footprint ladder

Take the highest rung that solves it: extend existing code → CLI command
+ skill → service-gated tool → plugin → MCP server → new core tool. The
core is a narrow waist; capability lives at the edges.

## Modular architecture

Make every item self-contained and sovereign. Items must not refer to each
other — no "do as I write" or "do as in item N". If I delete any item, the
rest keep working and do not break.

## Don't repeat yourself

Items should repeat each other as little as possible. If something is
written in two items, consider extracting it into a separate item.

## Simplest Markdown

Use minimal Markdown features in the agent file and skills: extra
formatting spends more tokens and hinders reading the file in a plain
text editor.
