#!/bin/bash
# PostToolUse hook (Edit|Write): format the file Claude just changed with Prettier.
# Reads the hook JSON on stdin; only touches client/ source files; never blocks Claude.

FILE=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -z "$FILE" ] && exit 0

case "$FILE" in
  "$CLAUDE_PROJECT_DIR"/client/*.js|"$CLAUDE_PROJECT_DIR"/client/*.vue|"$CLAUDE_PROJECT_DIR"/client/*.css|"$CLAUDE_PROJECT_DIR"/client/*.json) ;;
  *) exit 0 ;;
esac
case "$FILE" in */node_modules/*|*/dist/*|*package-lock.json) exit 0 ;; esac

PRETTIER="$CLAUDE_PROJECT_DIR/client/node_modules/.bin/prettier"
[ -x "$PRETTIER" ] || exit 0

"$PRETTIER" --config "$CLAUDE_PROJECT_DIR/client/.prettierrc.json" --write "$FILE" >/dev/null 2>&1 || true
exit 0
