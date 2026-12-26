# Beloch VSCode extension

Syntax highlighting and a formatter. The extension contributes the `beloch`
language id, its TextMate grammar and its bracket/comment configuration, and
`activate()` registers the formatter, which runs on every save. Editor integration beyond
these two (live preview, language server) is to be built on the
`packages/www` playground (the same CodeMirror editor, worker-hosted
evaluator and SVG rendering the docs site already runs) rather than on a
spawned `beloch` binary.

## Layout

- `package.json`: the manifest (language id, grammar, activation).
- `src/extension.ts`: registers the formatter.
- `src/format.ts`: the formatter.
- `language-configuration.json`: `;` comments, brackets. (`--` is a crease sigil, not a comment.)
- `syntaxes/beloch.tmLanguage.json`: the TextMate grammar.
- `test/grammar/*.bel`: grammar assertions, run by `vscode-tmgrammar-test`.

## Formatting

The formatter changes only whitespace and leaves a file alone that it cannot
split into tokens and closed brackets.

- A write of at most 100 characters stands on one line. A longer one gets one
  line per item, each under the verb's first parenthesis, and its `as` or
  `into` on a line of its own.
- Bodies are indented by two spaces. Equals signs are not aligned.
- A blank line opens a section: after `paper`, around a definition and a write
  of several lines, between marks and folds, after two or more writes of one
  verb, and before the bindings the next write uses. A `flip` opens none.
- Blank lines the author adds stay, at most one in a row.
- A trailing comment keeps its column while the code leaves room for it and the
  column is at most 100.
- A comment inside an item's parentheses keeps the whole file as it is.

## Development

- `bun install`
- `bun run compile` (or `bun run watch`)
- `bun run test` (grammar assertions, then the formatter's tests)

## Running the extension

Press **F5**. The repo root `.vscode/launch.json` has a "Run Beloch Extension"
config that starts an Extension Development Host with this folder loaded
(re-run `bun run compile` after edits, there's no `preLaunchTask` wired up).
Or manually:

```bash
code --extensionDevelopmentPath=$(pwd)
```

In the new window, open a `.bel` file (e.g. `packages/core/tests/cases/bases/kite.bel`) and
check that it is highlighted.

To install into your normal VSCode instead of a development host:

```bash
bun run dogfood
```

This packages the extension into `beloch.vsix` (`vsce package
--no-dependencies`; `esbuild` bundles everything, so `vsce` need not vendor
`node_modules`) and installs it with `code --install-extension`.
