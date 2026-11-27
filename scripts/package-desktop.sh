#!/usr/bin/env bash
# Packages the skill for Claude Desktop / claude.ai as dist/ghostwriter.zip.
# Usage: scripts/package-desktop.sh [profile-name]
#   With a profile name, bundles $HOME/.ghostwriter/profiles/<name>.md as
#   ghostwriter/profiles/<name>.md. Raw samples are never included.
# Env: GHOSTWRITER_DIST_DIR overrides the output directory (default: <repo>/dist).
# Portable to macOS bash 3.2 and Linux; requires `zip`.

set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_SRC="$ROOT/skills/ghostwriter"
DIST="${GHOSTWRITER_DIST_DIR:-$ROOT/dist}"
PROFILE="${1:-}"

die() {
  echo "error: $1" >&2
  exit 1
}

command -v zip >/dev/null 2>&1 || die "'zip' not found; install it and retry"
[ -f "$SKILL_SRC/SKILL.md" ] || die "$SKILL_SRC/SKILL.md not found"

case "$PROFILE" in
  */* | *..*) die "invalid profile name '$PROFILE' (no slashes or '..')" ;;
esac

PROFILE_SRC=""
if [ -n "$PROFILE" ]; then
  PROFILE_SRC="$HOME/.ghostwriter/profiles/$PROFILE.md"
  [ -f "$PROFILE_SRC" ] || die "profile not found: $PROFILE_SRC (run /ghostwriter train $PROFILE first)"
fi

STAGE="$(mktemp -d "${TMPDIR:-/tmp}/ghostwriter-package.XXXXXX")" || die "mktemp failed"
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$STAGE/ghostwriter/references"
cp "$SKILL_SRC/SKILL.md" "$STAGE/ghostwriter/SKILL.md"
cp "$SKILL_SRC"/references/*.md "$STAGE/ghostwriter/references/"
if [ -n "$PROFILE_SRC" ]; then
  mkdir -p "$STAGE/ghostwriter/profiles"
  cp "$PROFILE_SRC" "$STAGE/ghostwriter/profiles/$PROFILE.md"
fi

mkdir -p "$DIST"
rm -f "$DIST/ghostwriter.zip"
(cd "$STAGE" && zip -qr "$DIST/ghostwriter.zip" ghostwriter)

echo "Created $DIST/ghostwriter.zip"
if [ -n "$PROFILE" ]; then
  echo "Includes profile '$PROFILE' (private: do not share this zip publicly)."
else
  echo "No profile included; pass a profile name to bundle one."
fi
