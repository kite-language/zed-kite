# Kite for Zed

Syntax highlighting, brackets, indentation and outline for [Kite](https://github.com/kite-language/kite)
(`.ki`) in [Zed](https://zed.dev). The grammar comes from
[tree-sitter-kite](https://github.com/kite-language/tree-sitter-kite).

## Try it locally
```
scripts/dev-install.sh              # grammar = committed state of ../tree-sitter-kite
scripts/dev-install.sh --snapshot   # grammar = your working tree, even uncommitted
```
It prepares a copy in `~/.cache/kite-zed-dev/zed-kite` (your repositories are not touched). Then in Zed:
`Ctrl/Cmd-Shift-P` → **zed: install dev extension** → pick that directory → open a `.ki` file.

## Layout
| path | what |
|---|---|
| `extension.toml` | id, version, grammar repository + commit |
| `languages/kite/config.toml` | file suffix, comments, brackets, indentation |
| `languages/kite/*.scm` | highlights, brackets, indents, outline, overrides queries |
| `scripts/set-grammar-rev.sh` | writes the commit of `../tree-sitter-kite` into `extension.toml` (read-only on git) |
| `scripts/dev-install.sh` | dev copy for Zed |

Publishing to the Zed registry: see `PUBLISHING.md`. Versioned on its own (`CHANGELOG.md`).
