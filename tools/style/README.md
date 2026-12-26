# Style check

`blood lint` finds unused and unsafe code, but it has no rules for names and size. This tool has them. It only reports, because a person must choose the better name or cut the function.

```sh
make style   # fails when it finds a problem
```

| Rule | Limit | Source |
|---|---|---|
| A name is a full word: no single letter except `x` and `y`, and no short form such as `idx` or `tmp` | | Clippy `min_ident_chars`, and the owner |
| Code lines in the body of a function or a test, without comments and blank lines | 50 | ESLint `max-lines-per-function`, SwiftLint `function_body_length` |
| Blocks of `if`, `for`, `while`, `loop` and `match` that contain each other. A block on one line does not count | 3 | RuboCop `Metrics/BlockNesting` |
| A loop must not have all its code in one `if` with 3 or more lines. Use `continue` | 3 | RuboCop `Style/Next` |

Other tools have other line limits: 40 in the Google C++ guide, 60 in detekt and golangci-lint, 100 in Clippy. The next main version of RuboCop turns its size rules off by default, because many projects reject them. So these limits are high, and stop only clear mistakes.

The tool reads the indent, so the files must have the format of `make format`. It uses the scanner of `tools/format/`. It cannot find a short form that is not on its list in `src/names.blood`.
