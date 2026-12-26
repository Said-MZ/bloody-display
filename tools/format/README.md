# Formatter

Blood has no formatter yet ([issue 1166](https://github.com/anomalyco/blood/issues/1166)), so this folder has a small one. It is its own package, and the app does not use it.

```sh
make format         # changes the files
make format-check   # changes nothing, and fails when a file is not formatted
```

## Rules

- It changes only spaces and blank lines. It never moves a word to another line, and never changes a string or a comment.
- Four spaces for each open bracket, no tabs, no spaces at the end of a line.
- At most one blank line, and none at the start or the end of a block.
- Neighbor lines of the same kind have their equal parts in one column:

| Lines | Parts in one column |
|---|---|
| `let`, `const`, fields, assignments | the value after `:`, then `=`, `+=` and similar |
| `match` arms | `=>` |
| functions of one line | `fn` after an attribute, `->`, `needs`, `fails`, `=`, `{`, `}` |
| `if` of one line | the comparison, `{`, `else`, `}` |
| `for` and `while` of one line | the comparison, `{`, `}` |
| `assert` | the comparison |
| lists of records | each label with the same name, and `}` |
| all | the comment at the end |

A blank line, another indent or a line of another kind ends a group. A line that needs more than 30 extra spaces starts a new group.

Before it writes, the tool checks that the new text has the same words on the same lines, and that a second run changes nothing. If a check fails, or the file has Windows line ends, it does not touch the file. A changed file gets the normal file permissions, and a link becomes a normal file.

## Sources of the rules

- Issue 1166: a check command, a stable result, no change of meaning.
- [scalafmt](https://scalameta.org/scalafmt/docs/configuration.html#alignpresetmost), preset `align.preset = most`: compare the lines part by part, from left to right.
- RuboCop: `Layout/ExtraSpacing` with `ForceEqualSignAlignment`, `Layout/HashAlignment` with `table`, and `RSpec/AlignLeftLetBrace` and `RSpec/AlignRightLetBrace`.
- rustfmt: four spaces and one blank line. gofmt: the line breaks of the author stay.

## Delete it when Blood has `blood fmt`

1. Delete `tools/format/`.
2. In the `Makefile`, delete the two `cd tools/format` lines, the `FORMAT` line with its comment, and the two `mkdir -p build` lines of `format` and `format-check`. Let `format` and `format-check` call `blood fmt` and `blood fmt --check`.
3. Delete the row about the formatter in `docs/decisions.md`.
4. Run `make format`. Blood's formatter can remove the columns.
