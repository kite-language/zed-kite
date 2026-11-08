#!/bin/bash
# Prepares a *copy* of this extension for "zed: install dev extension", with the grammar taken from your
# local ../tree-sitter-kite checkout instead of GitHub. Your repositories are never modified: the copy lives in
# ${XDG_CACHE_HOME:-~/.cache}/kite-zed-dev and nothing is committed or pushed in your repos.
#
#   scripts/dev-install.sh              use the current commit of ../tree-sitter-kite (must be committed)
#   scripts/dev-install.sh --snapshot   also test UNCOMMITTED grammar changes: the working tree is copied to a
#                                       throw-away git repository inside the cache directory
#
# Then in Zed: Ctrl/Cmd-Shift-P -> "zed: install dev extension" -> select the directory printed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
G="$(cd "$HERE/../tree-sitter-kite" 2>/dev/null && pwd)" || { echo "error: ../tree-sitter-kite not found next to zed-kite" >&2; exit 1; }
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/kite-zed-dev"
OUT="$CACHE/zed-kite"
rm -rf "$OUT"; mkdir -p "$CACHE"

if [ "${1:-}" = "--snapshot" ]; then
  SNAP="$CACHE/tree-sitter-kite"
  rm -rf "$SNAP"; mkdir -p "$SNAP"
  ( cd "$G" && tar --exclude=node_modules --exclude=.git -cf - . ) | tar -C "$SNAP" -xf -
  git -C "$SNAP" init -q
  git -C "$SNAP" add -A
  git -C "$SNAP" -c user.name=kite-dev -c user.email=dev@localhost commit -q -m "snapshot of the working tree for Zed dev testing"
  GRAMMAR_REPO="file://$SNAP"; SHA="$(git -C "$SNAP" rev-parse HEAD)"
  echo "grammar: throw-away snapshot of $G (uncommitted changes included)"
else
  [ -d "$G/.git" ] || { echo "error: $G is not a git repository: use --snapshot" >&2; exit 1; }
  if [ -n "$(git -C "$G" status --porcelain)" ]; then
    echo "error: $G has uncommitted changes; commit them yourself, or run with --snapshot" >&2; exit 1
  fi
  GRAMMAR_REPO="file://$G"; SHA="$(git -C "$G" rev-parse HEAD)"
  echo "grammar: $G at $SHA"
fi

mkdir -p "$OUT"
( cd "$HERE" && tar --exclude=.git --exclude=scripts -cf - . ) | tar -C "$OUT" -xf -
python3 - "$OUT/extension.toml" "$GRAMMAR_REPO" "$SHA" <<'PY'
import re, sys
p, repo, sha = sys.argv[1:]
s = open(p).read()
s = re.sub(r'(\[grammars\.kite\]\s*\nrepository = ")[^"]*(")', lambda m: m.group(1) + repo + m.group(2), s)
s = re.sub(r'(?m)^rev = ".*"', f'rev = "{sha}"', s)
open(p, "w").write(s)
PY
echo
echo "dev extension ready: $OUT"
echo "In Zed: Ctrl/Cmd-Shift-P -> \"zed: install dev extension\" -> select that directory, then open a .ki file."
