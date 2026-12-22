#!/usr/bin/env bash
# PostToolUse normaliser for apply_patch in Dotkernel projects. This is the Codex version of
# .claude/hooks/normalize-file.sh. When you change one of them, also change the other.
# Enforces: UTF-8 without BOM, LF line endings, no trailing whitespace, exactly one
# trailing newline, in each file of the patch.
# Rewrites the file in place, so its permissions, owner and links survive.
# Exit 0 always. This hook fixes silently and never blocks.

set -u
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

tmp=$(mktemp "${TMPDIR:-/tmp}/dk-normalize.XXXXXX") || exit 0
trap 'rm -f "$tmp"' EXIT

# Copy the fixed text back over the original. Writing through the existing file, rather
# than moving a new one into place, keeps its mode (an executable script stays
# executable), its owner, and any symlink or hard link to it.
write_back() { { cat "$tmp" > "$path"; } 2>/dev/null; }

normalize() {
  local path=$1 lower bom
  [ -f "$path" ] || return 0
  lower=$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')

  # Skip anything not ours.
  case "$lower" in
    */vendor/*|*/node_modules/*|*/.git/*|*/data/*|*/log/*) return 0 ;;
  esac

  # Text files only.
  case "$lower" in
    *.php|*.phtml|*.twig|*.md|*.json|*.xml|*.neon|*.yml|*.yaml|*.sh|*.txt|*.dist|*.html|*.css|*.js|*.sql|*.editorconfig|*.gitattributes|*.gitignore) ;;
    *) return 0 ;;
  esac

  # 1. Strip UTF-8 BOM.
  bom=$(printf '\357\273\277')
  if [ "$(head -c 3 "$path" 2>/dev/null)" = "$bom" ]; then
    tail -c +4 "$path" > "$tmp" && write_back
  fi

  # 2. CRLF -> LF, then a lone CR (classic Mac line ending) -> LF.
  if grep -qU $'\r' "$path" 2>/dev/null; then
    sed $'s/\r$//' "$path" | tr '\r' '\n' > "$tmp" && write_back
  fi

  # 3. Trailing whitespace (skip markdown: two trailing spaces are a hard line break).
  case "$lower" in
    *.md) ;;
    *)
      if grep -q '[[:space:]]$' "$path"; then
        sed 's/[[:space:]]*$//' "$path" > "$tmp" && write_back
      fi ;;
  esac

  # 4. Exactly one trailing newline: add a missing one, drop blank or whitespace-only lines
  #    at the end. A file with nothing but whitespace is left alone.
  if [ -s "$path" ]; then
    awk '
      /^[ \t\f\v]*$/ { held = held $0 "\n"; next }   # blank: hold until a line follows
      { printf "%s%s\n", held, $0; held = "" }        # still held at the end: dropped
    ' "$path" > "$tmp"
    if [ -s "$tmp" ] && ! cmp -s "$tmp" "$path"; then write_back; fi
  fi
  return 0
}

while IFS= read -r file; do
  normalize "$file"
done <<< "$(patch_files)"

exit 0
