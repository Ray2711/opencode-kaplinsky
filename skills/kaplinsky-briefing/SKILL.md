---
name: kaplinsky-briefing
description: Onboarding survey stored in the dossier's briefing section.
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
  and order from `dossier.schema.yaml`.

## Questions

1. Script language: offer only languages `probe-languages.sh` reports
   (free text covers others); describe each by role.
2. Tooling: isolated `bun` + `uv` (recommended, nothing into the system)
   or system `node` + `python`; `uv` runs Python/MCP, `bun` installs skills
   and Node deps. Bun chosen but absent from `probe-tooling.sh` → offer
   user-level install with consent; until then `uv`.
3. Comment/artifact language: the user's chat language or English.
4. Web verification: `low` (when unsure) / `medium` (external facts) /
   `high` (everything important).
5. Subagents: `always` / `discretion` (default) / `never`; otherwise ask
   the model — user-typed name or empty for current.
6. Public git identity (`git_name`, `git_email`): advise no real names or
   emails; run `probe-github.sh` first — use its `noreply` if printed,
   else ask the user.
