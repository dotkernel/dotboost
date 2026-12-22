# shellcheck shell=bash
# Common functions of the dotboost hooks for Codex. This file is not a hook.
# A hook sources it. It reads the payload from stdin into $payload, and it sets $root to
# the project root. bash, sed and awk only, no jq.

export LC_ALL=C

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
payload=$(cat)

# Print the decoded value of the first "$1" string key of the payload. The two escapes that
# can hide a quote (\\ and \") move to control bytes first. Valid JSON never contains these
# bytes, so [^"]* ends exactly at the closing quote.
field() {
  printf '%s' "$payload" | tr -d '\n' | awk -v key="$1" '
    {
      gsub(/\\\\/, "\002"); gsub(/\\"/, "\001")
      if (!match($0, "\"" key "\"[ \t]*:[ \t]*\"[^\"]*\"")) exit
      v = substr($0, RSTART, RLENGTH)
      sub(/^"[^"]*"[ \t]*:[ \t]*"/, "", v); sub(/"$/, "", v)
      gsub(/\\n/, "\n", v); gsub(/\\r/, "\r", v); gsub(/\\t/, "\t", v); gsub(/\\\//, "/", v)
      print v
    }' | tr '\001\002' '"\\'
}

# Print the absolute path of each file that the patch adds, updates, deletes or moves.
# Codex sends the full patch in tool_input.command, so the names are in the patch headers.
# Remove "." and ".." segments, because the guards compare the path with the project root.
patch_files() {
  local cwd p
  cwd=$(field cwd)
  field command \
    | sed -nE 's/^[[:space:]]*\*\*\* (Add File|Update File|Delete File|Move to):[[:space:]]*//p' \
    | sed 's/[[:space:]]*$//' \
    | while IFS= read -r p; do
        case "$p" in
          /*|[A-Za-z]:*) printf '%s\n' "$p" ;;
          *) printf '%s\n' "${cwd:-$root}/$p" ;;
        esac
      done \
    | sed -E -e 's#/(\./)+#/#g' -e ':a' -e 's#/[^/]+/\.\./#/#' -e 'ta'
}
