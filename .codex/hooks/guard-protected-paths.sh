#!/usr/bin/env bash
# PreToolUse guard for apply_patch in Dotkernel projects. This is the Codex version of
# .claude/hooks/guard-protected-paths.sh. When you change one of them, also change the other.
# Blocks a patch that changes a vendored, generated, secret or dependency-manifest file.
# One protected file blocks the full patch.
# Exit 0 = allow, exit 2 = block (Codex gets the text from stderr).

set -u
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

blocked=0

block() {
  printf 'BLOCKED: %s\n%s\n' "$raw_path" "$1" >&2
  blocked=1
}

root=${root#[A-Za-z]:}
root=$(printf '%s' "${root%/}" | tr '[:upper:]' '[:lower:]')

msg_data="data/ holds generated cache, locks and keys. Never hand-edit."
msg_log="log/ is runtime output."
msg_uploads="public/uploads/ is user-uploaded content."

while IFS= read -r raw_path; do
  [ -n "$raw_path" ] || continue

  # Normalise: turn \ into /, drop a drive prefix, lowercase.
  path=${raw_path//\\//}
  path=${path#[A-Za-z]:}
  lower=$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')

  case "$lower" in
    */vendor/*|vendor/*)
      block "vendor/ is Composer-managed. Change the dependency or your own code instead."
      continue ;;
    */node_modules/*|node_modules/*)
      block "node_modules/ is npm-managed."
      continue ;;
    */migration/*|*/migrations/*)
      block "Migrations are generated. Adjust the entity and regenerate with 'doctrine-migrations diff'."
      continue ;;
    *composer.json|*composer.lock|*package.json|*package-lock.json|*yarn.lock|*pnpm-lock.yaml)
      block "Dependency manifests require explicit user approval. Propose the change in chat first."
      continue ;;
    *.local.php|*/local.php|local.php|*/local.test.php|local.test.php)
      block "Local config holds environment secrets and is git-ignored. Edit the .dist template and let the user apply it."
      continue ;;
    *.phpcs-cache|*.phpunit.result.cache|*/.git/*)
      block "Tool cache / git internals."
      continue ;;
    *.png|*.jpg|*.jpeg|*.gif|*.svg|*.ico|*.zip|*.phar|*.key|*.pem)
      block "Binary or key material."
      continue ;;
  esac

  # data/, log/ and public/uploads/ are runtime directories only at the project root: a
  # source directory such as src/App/src/Log/ is code. For a file outside the project, rel
  # stays absolute and the wider */log/* match applies.
  rel=$lower
  case "$lower" in
    "$root"/*) rel=${lower#"$root"/} ;;
  esac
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
done <<< "$(patch_files)"

[ "$blocked" = 1 ] && exit 2
exit 0
