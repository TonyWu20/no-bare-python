#!/bin/bash
# PreToolUse hook: block bare python/python3 in Bash tool calls.
# Project CLAUDE.md requires: ALWAYS use "uv run python" not bare python/python3.
set -euo pipefail

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if [[ -z "$COMMAND" ]]; then
	exit 0
fi

# Check if command calls python/python3 without uv run prefix.
# Catch: "^python ", "^python3 ", "| python ", "| python3 ", "; python ", etc.
# Allow: "uv run python", "uv run --directory ... python"
if echo "$COMMAND" | grep -qE '(^|[|;&$()]+\s*)python3?\s'; then
	# Don't block if "uv run" appears before python on the same line
	if echo "$COMMAND" | grep -qE 'uv run .*python'; then
		exit 0
	fi

	TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
	echo "============================================================" >&2
	echo "  YOU DUMB FUCK! BARE PYTHON DETECTED!" >&2
	echo "  READ YOUR DAMN CLAUDE.md: uv run python, NOT bare python!" >&2
	echo "  Your command: $COMMAND" >&2
	echo "  Fix: use 'uv run python' instead of python/python3." >&2
	echo "============================================================" >&2
	exit 2
fi

exit 0
