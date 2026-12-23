---
name: kaplinsky-briefing
description: Ask onboarding questions and save answers into the dossier.
---

# Briefing

Run when onboarding starts (user accepted; offered only when no dossier
file was found) or when asked to redo. Use the interactive question tool,
one topic per question — never plain text. Skip what `system` knows.

- Scope: answers are agent-wide defaults, not session choices.
- Timing: run only the tiny probe a question needs right before it —
  Linux/macOS: `scripts/probe-languages.sh` → Q1, `probe-tooling.sh` → Q2,
  `probe-github.sh` → Q6; Windows: same checks by hand with PowerShell.
  Never mention a probe, check or its result in question text.
- Store: merge into `briefing` of the dossier (project `.kaplinsky.yaml`,
  else `~/.kaplinsky.yaml`); never touch `system`/`mistakes`; keys, types
  and order from `dossier.schema.yaml` (next to `AGENT.md`).

## Questions

1. Script language: offer only languages `probe-languages.sh` reports
   (free text covers others); store the token verbatim (`bash`, `node`,
   …), use a readable label and a role description in the question.
2. Tooling: isolated `bun` + `uv` (recommended, nothing into the system)
   or system `node` + `python`; `uv` runs Python/MCP, `bun` installs skills
   and Node deps. If the chosen variant needs a tool missing from
   `probe-tooling.sh`, say so, offer a user-level install with consent,
   and stay on what is present until then; until bun is installed, use
   `uv`.
3. Comment/artifact language: the user's chat language or English.
4. Web verification: `low` (when unsure) / `medium` (external facts) /
   `high` (everything important).
5. Subagents: `always` / `discretion` (default) / `never`; otherwise ask
   the model — user-typed name or empty for current.
6. Public git identity (`git_name`, `git_email`): advise no real names or
   emails; run `probe-github.sh` first — if it prints `login` and
   `noreply`, suggest `git_name: <login>` and `git_email: <noreply>`;
   otherwise ask the user to type both.
