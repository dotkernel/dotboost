#!/usr/bin/env bash
# PreToolUse guard for shell commands that print a secret file. Only Codex needs this hook.
# Claude Code has Read rules in settings.json. Codex reads files with shell commands, and it
# has no permission rule that stops only the agent.
# This matches words, so another command (grep, php) can still read the file.
# Exit 0 = allow, exit 2 = block (Codex gets the text from stderr).

set -u
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

reader=0
set -f
# shellcheck disable=SC2046  # word splitting is the point; globbing is off
for word in $(field command | tr '[:upper:]\r' '[:lower:] ' | tr -d "\"'" \
  | sed 's/[;|&()`]/ ; /g; s/[<>]/ /g; s/$/ ;/'); do
  case "$word" in
    ';') reader=0; continue ;;
    cat|head|tail|sed|tee|less|more|nl|awk|bat|\
    */cat|*/head|*/tail|*/sed|*/tee|*/less|*/more|*/nl|*/awk|*/bat) reader=1; continue ;;
  esac
  [ "$reader" = 1 ] || continue
  case "$word" in
    .env|*/.env|*.local.php|local.php|*/local.php|local.test.php|*/local.test.php|\
    data/oauth/*|*/data/oauth/*)
      printf 'BLOCKED: %s\n%s\n' "$word" \
        "This file holds secrets. Read the .dist template, or ask the user." >&2
      exit 2 ;;
  esac
done

exit 0
