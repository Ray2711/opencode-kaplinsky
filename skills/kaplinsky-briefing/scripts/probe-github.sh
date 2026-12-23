#!/usr/bin/env bash
# Print gh version and GitHub identity (login, id, noreply) when authenticated.
set -euo pipefail

command -v gh >/dev/null 2>&1 || exit 0
who=$(gh api user --jq '"\(.login)\t\(.id)"' 2>/dev/null) || exit 0
login=${who%%$'\t'*}
user_id=${who#*$'\t'}
[[ -n $login && -n $user_id ]] || exit 0
version=$(gh --version 2>/dev/null | head -n 1 | grep -Eo '[0-9]+(\.[0-9]+)+' | head -n 1 || true)
printf 'gh: %s\n' "${version:-installed}"
printf 'login: %s\n' "$login"
printf 'id: %s\n' "$user_id"
printf 'noreply: %s+%s@users.noreply.github.com\n' "$user_id" "$login"
