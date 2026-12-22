#!/usr/bin/env bash
# Launch Slime Party from this project folder.
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
cd "$PROJECT_DIR"

GODOT_BIN="${GODOT_BIN:-}"
if [ -z "$GODOT_BIN" ]; then
	GODOT_BIN="$(command -v godot || true)"
fi
if [ -z "$GODOT_BIN" ] && [ -x "$HOME/.local/bin/godot" ]; then
	GODOT_BIN="$HOME/.local/bin/godot"
fi
if [ -z "$GODOT_BIN" ]; then
	echo "Slime Party needs Godot 4.7.2, but 'godot' was not found." >&2
	echo "Install Godot or set GODOT_BIN to its executable path." >&2
	exit 1
fi

exec "$GODOT_BIN" --path "$PROJECT_DIR" "$@"
