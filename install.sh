#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
REPO_URL="${KAPLINSKY_REPO_URL:-https://github.com/kingograder/opencode-kaplinsky.git}"

usage() {
	cat <<'EOF'
Install the Kaplinsky agent into OpenCode.

Usage: ./install.sh [--config-dir DIR]
       curl -fsSL https://raw.githubusercontent.com/kingograder/opencode-kaplinsky/main/install.sh | bash -s -- [--config-dir DIR]

  --config-dir DIR  OpenCode config directory
                    (default: ${XDG_CONFIG_HOME:-$HOME/.config}/opencode)
  -h, --help        Show this help
EOF
}

while [[ $# -gt 0 ]]; do
	case "$1" in
	--config-dir)
		if [[ $# -lt 2 ]]; then
			echo "error: --config-dir needs a directory" >&2
			exit 2
		fi
		CONFIG_DIR="$2"
		shift 2
		;;
	-h | --help)
		usage
		exit 0
		;;
	*)
		echo "error: unknown option: $1" >&2
		usage >&2
		exit 2
		;;
	esac
done

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
	SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/agents/kaplinsky/AGENT.md" ]]; then
	SRC_DIR="$SCRIPT_DIR"
else
	TMP_DIR="$(mktemp -d)"
	trap 'rm -rf "$TMP_DIR"' EXIT
	git clone --quiet --depth 1 "$REPO_URL" "$TMP_DIR/repo"
	SRC_DIR="$TMP_DIR/repo"
fi

mkdir -p "$CONFIG_DIR/agents/kaplinsky"
cp "$SRC_DIR/agents/kaplinsky/AGENT.md" "$CONFIG_DIR/agents/kaplinsky/AGENT.md"
echo "Installed agent: $CONFIG_DIR/agents/kaplinsky/AGENT.md"
cp "$SRC_DIR/agents/kaplinsky/dossier.schema.yaml" "$CONFIG_DIR/agents/kaplinsky/dossier.schema.yaml"
echo "Installed schema: $CONFIG_DIR/agents/kaplinsky/dossier.schema.yaml"

for skill in "$SRC_DIR"/skills/kaplinsky-*/; do
	name="$(basename "${skill%/}")"
	mkdir -p "$CONFIG_DIR/skills/$name"
	cp "$skill/SKILL.md" "$CONFIG_DIR/skills/$name/SKILL.md"
	echo "Installed skill: $name"
done

echo
echo 'Done. Select the "kaplinsky" agent in OpenCode.'
