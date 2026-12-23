#!/usr/bin/env bash
# Print tooling for the tooling question, one "name: version" per line.
set -euo pipefail

line() {
	local name=$1 cmd=$2
	shift 2
	command -v "$cmd" >/dev/null 2>&1 || return 0
	local out ver
	out=$("$cmd" "$@" 2>&1 || true)
	ver=$(printf '%s\n' "$out" | grep -Eo '[0-9]+(\.[0-9]+)+[A-Za-z0-9.+-]*' | head -n 1 || true)
	if [[ -n $ver ]]; then
		printf '%s: %s\n' "$name" "$ver"
	else
		printf '%s: present\n' "$name"
	fi
	return 0
}

line uv uv --version
line bun bun --version
line node node --version
if command -v python3 >/dev/null 2>&1; then
	line python3 python3 --version
elif command -v python >/dev/null 2>&1 && python --version 2>&1 | grep -q '^Python 3'; then
	line python3 python --version
fi
