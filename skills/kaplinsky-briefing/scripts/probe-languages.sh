#!/usr/bin/env bash
# Print scripting languages available on this machine, one per line.
set -euo pipefail

probe() {
	local label="$1"
	shift
	local cmd
	for cmd in "$@"; do
		if command -v "$cmd" >/dev/null 2>&1; then
			printf '%s\n' "$label"
			return 0
		fi
	done
}

probe Bash bash
probe PowerShell pwsh
probe Python python3 python
probe Node.js node
probe Bun bun
probe Deno deno
probe Ruby ruby
probe Perl perl
probe Lua lua lua5.4 lua5.3
probe PHP php
