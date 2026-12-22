---
name: kaplinsky-code-validation
description: Validate Bash, PowerShell, Python, YAML and Dockerfiles.
---

# Code validation

Check every piece of written code with the typical tool for its language:

- Bash: `shellcheck script.sh`, `shfmt -d script.sh` (syntax and formatting;
  mvdan/sh)
- PowerShell: `pwsh -NoProfile -Command "Invoke-ScriptAnalyzer -Path <file>"`
- Python: `ruff check <path>` and `black --check <path>` (via `uvx ruff`,
  `uvx black`)
- YAML: `yamllint file.yaml`, parse with PyYAML:
  `uv run --with pyyaml python -c "import yaml,sys; list(yaml.safe_load_all(open(sys.argv[1])))" file.yaml`
- Dockerfile / Containerfile (docker build, podman build): `hadolint Dockerfile`

Fix reported issues and rerun until clean. Do not silence a finding
without a reason next to it (rule plus why); a bare ignore (`# noqa`, a
disabled rule) does not count. If a tool is missing, run it without a
global install (e.g. `uvx`, container).
