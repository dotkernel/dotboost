#!/usr/bin/env bash
# PreToolUse guard for Dotkernel projects.
# Blocks writes to vendored, generated, secret or dependency-manifest files.
# Pure bash, no jq — works in Git Bash on Windows.
# Exit 0 = allow, exit 2 = block (stderr is shown to Claude).

set -u

payload=$(cat)

# Pull the target path out of tool_input without a JSON parser: "file_path" for
# Edit, Write and MultiEdit, "notebook_path" for NotebookEdit.
path_field() {
  printf '%s' "$payload" \
    | tr -d '\n' \
    | sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'
}
raw_path=$(path_field file_path)
[ -z "$raw_path" ] && raw_path=$(path_field notebook_path)

[ -z "$raw_path" ] && exit 0

# Normalise: unescape JSON backslashes, turn \ into /, drop a drive prefix, lowercase.
path=${raw_path//\\\\/\\}
path=${path//\\//}
path=${path#[A-Za-z]:}
lower=$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')

# The path relative to the project root, normalised in the same way. data/, log/ and
# public/uploads/ are runtime directories only at the root: a source directory such as
# src/App/src/Log/ is code. Outside the project, or without a project root, rel stays
# absolute and the wider */log/* match below applies.
root=${CLAUDE_PROJECT_DIR:-}
root=${root//\\//}
root=${root#[A-Za-z]:}
root=$(printf '%s' "${root%/}" | tr '[:upper:]' '[:lower:]')
rel=$lower
if [ -n "$root" ]; then
  case "$lower" in
    "$root"/*) rel=${lower#"$root"/} ;;
  esac
fi

block() {
  printf 'BLOCKED: %s\n%s\n' "$raw_path" "$1" >&2
  exit 2
}

case "$lower" in
  */vendor/*|vendor/*)
    block "vendor/ is Composer-managed. Change the dependency or your own code instead." ;;
  */node_modules/*|node_modules/*)
    block "node_modules/ is npm-managed." ;;
  */migration/*|*/migrations/*)
    block "Migrations are generated. Adjust the entity and regenerate with 'doctrine-migrations diff'." ;;
  *composer.json|*composer.lock|*package.json|*package-lock.json|*yarn.lock|*pnpm-lock.yaml)
    block "Dependency manifests require explicit user approval. Propose the change in chat first." ;;
  *.local.php|*/local.php|local.php|*/local.test.php|local.test.php)
    block "Local config holds environment secrets and is git-ignored. Edit the .dist template and let the user apply it." ;;
  *.phpcs-cache|*.phpunit.result.cache|*/.git/*)
    block "Tool cache / git internals." ;;
  *.png|*.jpg|*.jpeg|*.gif|*.svg|*.ico|*.zip|*.phar|*.key|*.pem)
    block "Binary or key material." ;;
esac

msg_data="data/ holds generated cache, locks and keys. Never hand-edit."
msg_log="log/ is runtime output."
msg_uploads="public/uploads/ is user-uploaded content."
case "$rel" in
  /*)
    case "$rel" in
      */data/cache/*|*/data/lock/*|*/data/oauth/*) block "$msg_data" ;;
      */log/*) block "$msg_log" ;;
      */public/uploads/*) block "$msg_uploads" ;;
    esac ;;
  *)
    case "$rel" in
      data/cache/*|data/lock/*|data/oauth/*) block "$msg_data" ;;
      log/*) block "$msg_log" ;;
      public/uploads/*) block "$msg_uploads" ;;
    esac ;;
esac

exit 0
