#!/usr/bin/env bash
# Print scripting language schema tokens available on this machine, one per line.
set -euo pipefail

probe() {
	local label=$1
	shift
	local cmd
	for cmd in "$@"; do
		if command -v "$cmd" >/dev/null 2>&1; then
			printf '%s\n' "$label"
			return 0
		fi
	done
	return 0
}

probe bash bash
probe powershell pwsh
if command -v python3 >/dev/null 2>&1; then
	printf 'python\n'
elif command -v python >/dev/null 2>&1 && python --version 2>&1 | grep -q '^Python 3'; then
	printf 'python\n'
fi
probe node node
probe bun bun
probe deno deno
probe ruby ruby
probe perl perl
probe lua lua lua5.4 lua5.3
probe php php
