#!/usr/bin/env bash
# PostToolUse for apply_patch: syntax-check each PHP file of the patch. This is the Codex
# version of .claude/hooks/php-lint.sh. When you change one of them, also change the other.
# Report-only by design. It does not reformat, so the bulk formatting stays a task for
# `composer cs-fix` or $dk-check at the end.
# Exit 2 sends the parse errors to Codex. Codex replaces the result of the tool with this
# text, so the text says that the patch is applied.

set -u
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v php >/dev/null 2>&1 || exit 0

report=""
while IFS= read -r path; do
  case "$path" in
    */vendor/*|*/node_modules/*) continue ;;
    *.php) ;;
    *) continue ;;
  esac
  [ -f "$path" ] || continue
  php -l "$path" >/dev/null 2>&1 </dev/null && continue
  # Codex starts the hooks of one event at the same time, so normalize-file.sh can write
  # this file now. Check the file again before the report.
  sleep 1
  output=$(php -l "$path" 2>&1 </dev/null) && continue
  report="${report}PHP syntax error in $path"$'\n'"$output"$'\n'
done <<< "$(patch_files)"

if [ -n "$report" ]; then
  printf 'Codex applied the patch, but php -l found a problem. Correct it.\n%s' "$report" >&2
  exit 2
fi

exit 0
