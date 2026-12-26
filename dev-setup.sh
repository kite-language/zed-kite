#!/usr/bin/env bash
#
# One-time local setup for testing the Zed extension without publishing
# anything to GitHub first.
#
# Directory structure:
#
# kite-language/
# ├── tree-sitter-kite/
# └── zed-kite/
#     ├── extension.toml
#     └── dev-setup.sh
#
# Zed's [grammars.kite] configuration requires a Git repository
# containing the grammar. For local development, this repository
# can use a file:// URL instead of a remote GitHub URL.
#
# This script:
#   1. Locates the grammar repository.
#   2. Initializes Git if necessary.
#   3. Commits pending grammar changes.
#   4. Retrieves the current commit SHA.
#   5. Updates extension.toml to reference the local repository.
#
# Usage:
#   ./dev-setup.sh
#
# Then in Zed:
#   Cmd/Ctrl-Shift-P
#   -> zed: install dev extension
#   -> select the zed-kite directory
#
# Re-run this script whenever you modify the grammar.


set -euo pipefail


# ------------------------------------------------------------
# Paths
# ------------------------------------------------------------

# Resolve the directory containing this script.
# This makes the script independent of the current working directory.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Return to the extension directory.
cd "$SCRIPT_DIR"

# Grammar repository location, relative to the extension directory.
GRAMMAR_DIR="../tree-sitter-kite"

# Extension configuration file.
EXTENSION_TOML="$SCRIPT_DIR/extension.toml"


# ------------------------------------------------------------
# Validate paths
# ------------------------------------------------------------

if [ ! -d "$GRAMMAR_DIR" ]; then
    echo "error: grammar directory not found: $GRAMMAR_DIR" >&2
    echo "expected location: $(dirname "$SCRIPT_DIR")/tree-sitter-kite" >&2
    exit 1
fi

if [ ! -f "$EXTENSION_TOML" ]; then
    echo "error: extension.toml not found: $EXTENSION_TOML" >&2
    exit 1
fi

# Convert the grammar directory to an absolute path.
GRAMMAR_DIR="$(cd "$GRAMMAR_DIR" && pwd)"


# ------------------------------------------------------------
# Initialize or update the grammar Git repository
# ------------------------------------------------------------

cd "$GRAMMAR_DIR"

if [ ! -d .git ]; then
    echo "-> tree-sitter-kite is not a Git repository."
    echo "-> initializing a local repository..."

    git init -q

    # Set a local Git identity if no identity is configured.
    # This avoids requiring a global Git configuration.
    if ! git config user.email > /dev/null 2>&1; then
        git config user.email "dev@localhost"
        git config user.name "kite-dev-setup"
    fi

    # Add all grammar files and create the initial commit.
    git add -A
    git commit -q -m "Local grammar checkout for Zed dev-extension testing"

else
    echo "-> existing Git repository detected."

    # Check whether files have changed.
    if [ -n "$(git status --porcelain)" ]; then
        echo "-> committing local grammar changes..."

        # Set a local Git identity if necessary.
        if ! git config user.email > /dev/null 2>&1; then
            git config user.email "dev@localhost"
            git config user.name "kite-dev-setup"
        fi

        # Commit all modified, added and deleted files.
        git add -A
        git commit -q -m "Update local grammar checkout for Zed dev-extension testing"

    else
        echo "-> grammar repository is already up to date."
    fi
fi


# ------------------------------------------------------------
# Retrieve repository information
# ------------------------------------------------------------

# Absolute path to the local grammar repository.
ABS_PATH="$GRAMMAR_DIR"

# Current Git commit SHA.
SHA="$(git rev-parse HEAD)"


# ------------------------------------------------------------
# Update extension.toml
# ------------------------------------------------------------

cd "$SCRIPT_DIR"

echo "-> configuring extension.toml"
echo "   repository: file://$ABS_PATH"
echo "   revision:   $SHA"

# Update the grammar repository URL.
# Supports both the original GitHub URL and an existing file:// URL.
#
# Update the revision to the latest local Git commit.
#
# The -i.bak syntax works with GNU sed and BSD/macOS sed.

sed -i.bak \
    -e "s#^repository = \"https://github.com/[^\"]*/tree-sitter-kite\"#repository = \"file://$ABS_PATH\"#" \
    -e "s#^repository = \"file://[^\"]*\"#repository = \"file://$ABS_PATH\"#" \
    -e "s#^rev = \".*\"#rev = \"$SHA\"#" \
    "$EXTENSION_TOML"

# Remove the temporary backup created by sed.
rm -f "$EXTENSION_TOML.bak"


# ------------------------------------------------------------
# Done
# ------------------------------------------------------------

echo "-> setup completed successfully!"
echo
echo "Zed instructions:"
echo "  1. Open Zed."
echo "  2. Press Cmd/Ctrl-Shift-P."
echo "  3. Run: zed: install dev extension"
echo "  4. Select this directory:"
echo "     $SCRIPT_DIR"
echo
echo "Re-run this script whenever you modify the grammar"
echo "(grammar.js, scanner.c, etc.)."