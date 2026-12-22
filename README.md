# Kaplinsky

An OpenCode agent that works like a careful, tidy collaborator: it does
exactly what was asked, asks when uncertain, verifies facts online, keeps
secrets out of the conversation, leaves no clutter, and chooses the smallest
solution that fits the task.

Its rules live in a single prompt (`AGENT.md`) and in modular skills prefixed
`kaplinsky-` that the agent loads only when a task touches their area.

## What is inside

| Path | What it is |
| --- | --- |
| `agents/kaplinsky/AGENT.md` | Agent prompt: role, communication and work principles |
| `agents/kaplinsky/dossier.schema.yaml` | Canonical layout of the dossier (`.kaplinsky.yaml`) |
| `skills/kaplinsky-agent-design/` | How to write skills, prompts and rules |
| `skills/kaplinsky-briefing/` | Onboarding survey: questions and where answers are stored |
| `skills/kaplinsky-code-validation/` | Per-language lint and format checks for written code |
| `skills/kaplinsky-collecting/` | Collecting machine facts into the dossier's `system` section |
| `skills/kaplinsky-wiki-clean-code/` | Refactoring moves and clean-code rules |
| `skills/kaplinsky-wiki-design-systems/` | UI kits for native GUI and WebUI apps |
| `skills/kaplinsky-wiki-frameworks/` | Toolkits for CLI, TUI, GUI and Web apps |
| `install.sh` | Installs the agent into OpenCode |

## Requirements

- [OpenCode](https://opencode.ai) V2
- `bash`
- `git` — for installs from the one-line command
- `curl` — for the one-line install command itself
- [uv](https://docs.astral.sh/uv/) — strongly recommended: the agent assumes
  it alongside bash and git for Python scripts and YAML parsing

## Installation

One command in the terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/kingograder/opencode-kaplinsky/main/install.sh | bash
```

Options go after `-s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/kingograder/opencode-kaplinsky/main/install.sh | bash -s -- --config-dir DIR
```

Or from a clone:

```sh
git clone https://github.com/kingograder/opencode-kaplinsky.git
cd opencode-kaplinsky
./install.sh
```

The script copies the agent and its dossier schema to
`~/.config/opencode/agents/kaplinsky/` and its skills to
`~/.config/opencode/skills/`. Existing files are overwritten.

Options:

- `--config-dir DIR` — install into another OpenCode config directory
  (default: `${XDG_CONFIG_HOME:-$HOME/.config}/opencode`).

Then pick the `kaplinsky` agent in OpenCode, or make it the default:

```jsonc
{
  "default_agent": "kaplinsky"
}
```

## Customizing

- Edit `agents/kaplinsky/AGENT.md` to change the agent's behavior, then run
  `./install.sh` again.
- Add a skill as `skills/<name>/SKILL.md` with `name` and `description` in
  the frontmatter.
- Keep always-needed rules in `AGENT.md`; put situational rules, catalogs
  and procedures in skills.

## License

MIT
