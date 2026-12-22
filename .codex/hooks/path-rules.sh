#!/usr/bin/env bash
# PreToolUse for apply_patch: send the path rules that match a file of the patch to Codex.
# Only Codex needs this hook, because Claude Code loads path-scoped rules itself.
# The rules are the files in .codex/path-rules/dotboost/. The paths: list in the frontmatter
# of a rule holds its globs.
# Exit 0 always. This hook adds context and never blocks.

set -u
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

rules=$root/.codex/path-rules/dotboost

files=$(patch_files)
[ -n "$files" ] || exit 0

# True when a glob of the rule file $1 matches a file of the patch.
rule_matches() {
  local glob file
  while IFS= read -r glob; do
    while IFS= read -r file; do
      # In [[ ]], one * also matches "/", so ** and * do the same thing here.
      # shellcheck disable=SC2053  # the right side is a pattern
      [[ ${file#"$root"/} == ${glob//\*\*/*} ]] && return 0
    done <<< "$files"
  done <<< "$(awk '
    { sub(/\r$/, "") }
    /^---$/ { n++; next }
    n == 1 && sub(/^[ \t]*-[ \t]*/, "") { gsub(/"/, ""); print }
  ' "$1")"
  return 1
}

text=""
for rule in "$rules"/*.md; do
  [ -f "$rule" ] || continue
  rule_matches "$rule" || continue
  text=$text$(awk '
    { sub(/\r$/, "") }
    /^---$/ && n < 2 { n++; next }
    n == 2 && NF && !/^#/
  ' "$rule")$'\n'
done
[ -n "$text" ] || exit 0

text="A dotboost path rule applies to a file of this patch.
If you did not read a skill that the rule names, read it now.
Then correct the patch if it does not agree with the skill.
$text"
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"%s"}}\n' \
  "$(printf '%s' "$text" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\t' ' ' | awk '{ printf "%s\\n", $0 }')"

exit 0
