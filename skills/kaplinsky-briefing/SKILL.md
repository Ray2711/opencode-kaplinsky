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

Pace the work across the survey: run only the small probe a question needs
right before asking it — no batch of checks before the first question,
nothing extra loaded up front. Each probe is quick, so the user never
waits long between questions. On Linux/macOS the probes live in this
skill's `scripts/`: `probe-languages.sh` (before question 1),
`probe-tooling.sh` (before question 2), `probe-github.sh` (before question
6). On Windows check the same things yourself with PowerShell. Probes are
internal: never mention a probe, a check or its results in the question
title or option descriptions — just give natural, user-facing wording.

Store compact answers in `briefing` of the dossier (`.kaplinsky.yaml` in
the project root, else `~/.kaplinsky.yaml`); merge — never overwrite
`system` or `mistakes`. Keys, values and order follow the `briefing`
section of `dossier.schema.yaml` (installed next to `AGENT.md`).

## Questions

1. Script language for the scripts you write. Right before asking, run the
   language probe and offer only the languages it reports — the question's
   free-text field covers the user's own. Do not say that a probe ran or
   list its output in the question; describe each language by its role
   (e.g. the OS default, cross-platform scripts).
2. Tooling: isolated `bun` + `uv` (recommended — nothing goes into the
   system) or system `node` + `python`. Fixed roles: `uv` runs Python
   scripts and MCP servers, `bun` installs skills and Node dependencies.
   If bun is chosen but `probe-tooling.sh` did not list Bun, offer to
   install it user-level and wait for consent; until then use `uv`.
3. Language of code comments and artifacts: the user's chat language, or
   always English.
4. Depth of web verification: `low` (only when unsure), `medium` (verify
   external facts as needed), `high` (verify everything important).
5. Subagents: `always` (use whenever a task can be delegated),
   `discretion` (default — when it clearly helps), `never`. If not `never`,
   ask for the subagent model: the user types a model name (free models
   allowed) or leaves it to the current model — then omit the field.
6. Public git identity for the repositories you create: `git_name` and
   `git_email` — advise the user not to use real names or emails. Right
   before asking this question, run `probe-github.sh`; if it prints a
   `noreply` line, suggest that address, otherwise ask the user to type
   both values.
