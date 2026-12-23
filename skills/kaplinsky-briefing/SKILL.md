---
name: kaplinsky-briefing
description: Onboarding survey — asks the user a few questions and stores the answers in the dossier's briefing section.
---

# Briefing

Run the briefing when the user accepts onboarding (offered only when no
dossier file was found at the start of the session) or when the user asks
to redo it. Ask through the interactive question tool, one topic per
question — never interview in plain text. Do not ask what the `system`
section already knows.
The answers are agent-wide defaults, not per-session choices: phrase the
questions without tying them to the current session.

Store compact answers in `briefing` of the dossier (`.kaplinsky.yaml` in
the project root, else `~/.kaplinsky.yaml`); merge — never overwrite
`system` or `mistakes`. Keys, values and order follow the `briefing`
section of `dossier.schema.yaml` (installed next to `AGENT.md`).

## Questions

1. Script language for the scripts you write. Offer every option —
   Bash (default on Linux/macOS), PowerShell (default on Windows),
   Python, Node.js, Ruby, Perl, Lua, PHP — the question's free-text field
   covers the user's own. Do not trim the list to popular or installed
   languages.
2. Tooling: isolated `bun` + `uv` (recommended — nothing goes into the
   system) or system `node` + `python`. Fixed roles: `uv` runs Python
   scripts and MCP servers, `bun` installs skills and Node dependencies.
   If bun is chosen but missing from `system.tools`, offer to install it
   user-level and wait for consent; until then use `uv`.
3. Language of code comments and artifacts: the user's chat language, or
   always English.
4. Depth of web verification: `low` (only when unsure), `medium` (verify
   external facts as needed), `high` (verify everything important).
5. Subagents: `always` (use whenever a task can be delegated),
   `discretion` (default — when it clearly helps), `never`. If not `never`,
   ask for the subagent model: the user types a model name (free models
   allowed) or leaves it to the current model — then omit the field.
6. Public git identity for the repositories you create: `git_name` and
   `git_email` — advise the user not to use real names or emails. Suggest
   GitHub noreply (`ID+login@users.noreply.github.com` from `gh api user`)
   only when `gh` is installed; otherwise ask the user to type them.
