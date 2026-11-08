#!/bin/bash
# Writes the commit of ../tree-sitter-kite (or the SHA given as argument) into extension.toml.
# It only READS git; it never commits, pushes or changes any repository.
#   usage: scripts/set-grammar-rev.sh [SHA]
set -euo pipefail
cd "$(dirname "$0")/.."
SHA="${1:-}"
if [ -z "$SHA" ]; then
  G="../tree-sitter-kite"
  [ -d "$G/.git" ] || { echo "error: $G is not a git repository (pass the SHA as argument)" >&2; exit 1; }
  if [ -n "$(git -C "$G" status --porcelain)" ]; then
    echo "error: $G has uncommitted changes: commit them first (this script never commits for you)," >&2
    echo "       or use scripts/dev-install.sh --snapshot to test uncommitted grammar changes locally." >&2
    exit 1
  fi
  SHA="$(git -C "$G" rev-parse HEAD)"
  git -C "$G" branch -r --contains "$SHA" 2>/dev/null | grep -q . || \
    echo "warning: $SHA is not on any remote branch yet: push tree-sitter-kite before publishing the extension" >&2
fi
[[ "$SHA" =~ ^[0-9a-f]{40}$ ]] || { echo "error: not a full 40-character commit SHA: $SHA" >&2; exit 1; }
sed -i -E "s/^rev = \".*\"/rev = \"$SHA\"/" extension.toml
echo "extension.toml: rev = $SHA"
