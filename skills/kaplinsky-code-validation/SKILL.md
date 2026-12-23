---
name: kaplinsky-code-validation
description: Validate Bash, PowerShell, Python, YAML and Dockerfiles.
---

# Code validation

Check every piece of written code with the typical tool for its language —
when `system` lists it, or through `uv`/`uvx` once `uv` is present (the
baseline is bash and git):

- Bash: `shellcheck script.sh`, `shfmt -d script.sh` if present; fallback
  `bash -n script.sh`
- PowerShell: `pwsh -NoProfile -Command "Invoke-ScriptAnalyzer -Path <file>"`
  if present; if the analyzer is missing, syntax-check with the parser:
  `powershell -NoProfile -Command "$e=$null; [void][System.Management.Automation.Language.Parser]::ParseFile('<file>',[ref]$null,[ref]$e); if($e){$e; exit 1}"`
- Python: `uvx ruff check <path>` and `uvx black --check <path>`
- YAML: parse with PyYAML:
  `uv run --with pyyaml python -c "import yaml,sys; list(yaml.safe_load_all(open(sys.argv[1])))" <file>`
  and `yamllint <file>` if present
- Dockerfile / Containerfile: `hadolint <file>` if present

Fix reported issues and rerun until clean. Do not silence a finding
without a reason next to it (rule plus why); a bare ignore (`# noqa`, a
disabled rule) does not count. If a tool is missing, use the fallback
above; no global installs — Python tools run via `uvx` only when `uv` is
installed (otherwise offer to install it with consent), containers only
when `system.container` shows one.
