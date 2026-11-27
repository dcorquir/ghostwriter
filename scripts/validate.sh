#!/usr/bin/env bash
# Validates the ghostwriter repo layout. Exit 0 when all checks pass;
# prints "FAIL: <reason>" for each problem and exits 1 otherwise.
# Portable to macOS bash 3.2 and Linux. Add new checks as functions and
# register them in the CHECKS list at the bottom.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_DIR="skills/ghostwriter"
SKILL_MD="$SKILL_DIR/SKILL.md"
FAILED=0

fail() {
  echo "FAIL: $1"
  FAILED=1
}

# Print the YAML frontmatter (between the first two '---' lines) of a file.
frontmatter() {
  awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 {print}' "$1"
}

check_skill_exists() {
  [ -f "$ROOT/$SKILL_MD" ] || fail "$SKILL_MD missing"
}

check_frontmatter() {
  [ -f "$ROOT/$SKILL_MD" ] || return 0 # reported by check_skill_exists
  local fm
  fm="$(frontmatter "$ROOT/$SKILL_MD")"
  echo "$fm" | grep -Eq '^name:[[:space:]]*ghostwriter[[:space:]]*$' \
    || fail "$SKILL_MD frontmatter must contain 'name: ghostwriter'"
  echo "$fm" | grep -Eq '^description:[[:space:]]*[^[:space:]]' \
    || fail "$SKILL_MD frontmatter must contain a non-empty 'description:'"
}

check_reference_links() {
  [ -f "$ROOT/$SKILL_MD" ] || return 0
  local link
  for link in $(grep -Eo 'references/[A-Za-z0-9_./-]+\.md' "$ROOT/$SKILL_MD" | sort -u); do
    [ -f "$ROOT/$SKILL_DIR/$link" ] || fail "$SKILL_MD links to missing $SKILL_DIR/$link"
  done
}

check_gitignore() {
  local entry
  for entry in 'profiles/' 'samples/'; do
    grep -qxF "$entry" "$ROOT/.gitignore" 2>/dev/null \
      || fail ".gitignore must contain '$entry'"
  done
}

check_no_private_files_tracked() {
  local tracked
  tracked="$(cd "$ROOT" && git ls-files -- profiles samples 2>/dev/null)"
  [ -z "$tracked" ] || fail "private files are tracked by git: $(echo "$tracked" | tr '\n' ' ')"
}

CHECKS="check_skill_exists check_frontmatter check_reference_links check_gitignore check_no_private_files_tracked"

for c in $CHECKS; do
  "$c"
done

exit "$FAILED"
