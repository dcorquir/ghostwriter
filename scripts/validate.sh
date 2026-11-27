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
  for entry in 'profiles/' 'samples/' '*.zip' 'dist/' '.superpowers/'; do
    grep -qxF "$entry" "$ROOT/.gitignore" 2>/dev/null \
      || fail ".gitignore must contain '$entry'"
  done
}

check_no_private_files_tracked() {
  local tracked
  tracked="$(cd "$ROOT" && git ls-files -- profiles samples 2>/dev/null)"
  [ -z "$tracked" ] || fail "private files are tracked by git: $(echo "$tracked" | tr '\n' ' ')"
}

check_manifests_parse() {
  local f
  if ! command -v python3 >/dev/null 2>&1; then
    echo "NOTE: python3 not found; skipping JSON manifest checks"
    return 0
  fi
  for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json; do
    [ -f "$ROOT/$f" ] || { fail "$f missing"; continue; }
    python3 -m json.tool "$ROOT/$f" >/dev/null 2>&1 || fail "$f is not valid JSON"
  done
}

# Builds a zip with a fake profile while a samples dir exists (temp HOME);
# asserts the profile is in the zip and no samples are.
check_package_excludes_samples() {
  local pkg="$ROOT/scripts/package-desktop.sh" tmp listing
  [ -f "$pkg" ] || { fail "scripts/package-desktop.sh missing"; return 0; }
  command -v zip >/dev/null 2>&1 && command -v unzip >/dev/null 2>&1 \
    || { echo "NOTE: zip/unzip not found; skipping package check"; return 0; }
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/ghostwriter-validate.XXXXXX")" || { fail "mktemp failed"; return 0; }
  mkdir -p "$tmp/home/.ghostwriter/profiles" "$tmp/home/.ghostwriter/samples/fake" "$tmp/out"
  printf '# Voice profile: fake\n' > "$tmp/home/.ghostwriter/profiles/fake.md"
  printf 'secret sample\n' > "$tmp/home/.ghostwriter/samples/fake/sample1.txt"
  if ! HOME="$tmp/home" GHOSTWRITER_DIST_DIR="$tmp/out" bash "$pkg" fake >/dev/null 2>&1; then
    fail "package-desktop.sh fake failed"
  elif [ ! -f "$tmp/out/ghostwriter.zip" ]; then
    fail "package-desktop.sh did not produce ghostwriter.zip"
  else
    listing="$(unzip -Z1 "$tmp/out/ghostwriter.zip")"
    echo "$listing" | grep -q 'ghostwriter/SKILL.md' || fail "zip missing ghostwriter/SKILL.md"
    echo "$listing" | grep -q 'ghostwriter/profiles/fake.md' || fail "zip missing ghostwriter/profiles/fake.md"
    echo "$listing" | grep -qi 'samples' && fail "zip contains samples"
    echo "$listing" | grep -q 'sample1' && fail "zip contains sample files"
  fi
  rm -rf "$tmp"
}

CHECKS="check_skill_exists check_frontmatter check_reference_links check_gitignore check_no_private_files_tracked check_manifests_parse check_package_excludes_samples"

for c in $CHECKS; do
  "$c"
done

exit "$FAILED"
