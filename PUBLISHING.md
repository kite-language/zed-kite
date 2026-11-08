# Publishing to the Zed extension registry

Everything below is done by hand (nothing in this repository pushes or opens pull requests).

1. Push `tree-sitter-kite` and note its commit: `git -C ../tree-sitter-kite rev-parse HEAD`.
2. `scripts/set-grammar-rev.sh` → writes that commit into `extension.toml` (`[grammars.kite] rev`).
3. Bump `version` in `extension.toml` and add a line to `CHANGELOG.md`; commit and push `zed-kite`.
4. In your fork of [`zed-industries/extensions`](https://github.com/zed-industries/extensions):
   - add this repository as a submodule: `git submodule add https://github.com/kite-language/zed-kite.git extensions/kite`
   - add to `extensions.toml`:
     ```toml
     [kite]
     submodule = "extensions/kite"
     version = "1.0.0"          # same as extension.toml
     ```
   - run `pnpm sort-extensions`, commit, open the pull request.
5. For later updates: bump `version` in this repo, then update the submodule pointer and `version` in the registry PR.

Requirements checked by the registry: an open-source `LICENSE` file in this repo, a unique extension `id`,
and a grammar pinned by full commit SHA.
