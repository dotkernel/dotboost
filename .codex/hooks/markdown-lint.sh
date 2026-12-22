#!/usr/bin/env bash
# PostToolUse for apply_patch: markdownlint each .md file of the patch. This is the Codex
# version of .claude/hooks/markdown-lint.sh. When you change one of them, also change the
# other.
# Report-only by design. It does not run --fix, so the bulk fixes stay a task for the end.
# Exit 2 sends the violations to Codex. Codex replaces the result of the tool with this
# text, so the text says that the patch is applied.
# Silent exit 0 when markdownlint-cli2 is not installed, so the hook has no npm requirement.

set -u
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

cd "$root" || exit 0

config=$root/.codex/markdownlint.jsonc
[ -f "$config" ] || exit 0

bin=""
if [ -x ./node_modules/.bin/markdownlint-cli2 ]; then
  bin=./node_modules/.bin/markdownlint-cli2
elif command -v markdownlint-cli2 >/dev/null 2>&1; then
  bin=markdownlint-cli2
fi
[ -z "$bin" ] && exit 0

report=""
while IFS= read -r path; do
  lower=$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')
  case "$lower" in
    */vendor/*|*/node_modules/*|*/.git/*|*/data/*|*/log/*) continue ;;
    *.md|*.markdown) ;;
    *) continue ;;
  esac
  [ -f "$path" ] || continue
  "$bin" --config "$config" "$path" >/dev/null 2>&1 </dev/null && continue
  # Codex starts the hooks of one event at the same time, so normalize-file.sh can write
  # this file now. Check the file again before the report.
  sleep 1
  output=$("$bin" --config "$config" "$path" 2>&1 </dev/null) && continue
  report="${report}markdownlint violations in $path"$'\n'"$output"$'\n'
done <<< "$(patch_files)"

if [ -n "$report" ]; then
  printf 'Codex applied the patch, but markdownlint found a problem. Correct it.\n%s' "$report" >&2
  exit 2
fi

exit 0
