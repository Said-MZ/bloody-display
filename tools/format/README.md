# Formatter

Blood has no formatter yet ([issue 1166](https://github.com/anomalyco/blood/issues/1166)), so this folder has a small one. It is its own package, and the app does not use it.

```sh
make format         # changes the files
make format-check   # changes nothing, and fails when a file is not formatted
```

## Rules

- It changes only spaces and line breaks. It never joins two lines, and never changes a string or a comment.
- At most 100 characters in a line. A longer line breaks at the first of these places that it has:
  1. The attribute of a function, its body, `needs` and `fails`, then its parameters.
  2. The blocks of `if`, `else`, `for`, `match` and `try`.
  3. The commas outside all brackets. Arms get one line each, and other values fill the lines.
  4. Each `&&` and `||`. The `{` of a condition then gets its own line.
  5. The last pair of brackets. Fields, arguments and arms get one line each. Short values fill the lines.
- Two fields never share a line inside a record with more than one line. The comma between them goes away.
- A long string stays, and so does a line with a comment at its end. Only a person can cut these well. `requires` and `ensures` get no line of their own, because this repo does not use them.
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

A blank line, another indent or a line of another kind ends a group. A line that needs more than 30 extra spaces, or that the spaces make too long, starts a new group.

Before it writes, the tool checks that the new text has the same words in the same order with all old line breaks, and that a second run changes nothing. If a check fails, or the file has Windows line ends, it does not touch the file. A changed file gets the normal file permissions, and `make format` skips links.

## Sources of the rules

- Issue 1166: a check command, a stable result, no change of meaning.
- [scalafmt](https://scalameta.org/scalafmt/docs/configuration.html#alignpresetmost), preset `align.preset = most`: compare the lines part by part, from left to right.
- RuboCop: `Layout/ExtraSpacing` with `ForceEqualSignAlignment`, `Layout/HashAlignment` with `table`, and `RSpec/AlignLeftLetBrace` and `RSpec/AlignRightLetBrace`.
- rustfmt: four spaces, one blank line, 100 characters, and the places where a long line breaks. gofmt: the line breaks of the author stay.

## Delete it when Blood has `blood fmt`

1. Move `src/scan.blood` and its tests to `tools/style/`, because the style check uses them. Remove `format` from the `deps` there, and from `tools/workspace.blood`.
2. Delete `tools/format/`.
3. In the `Makefile`, delete the `FORMAT` line with its comment, and let `format` and `format-check` call `blood fmt` and `blood fmt --check`. Delete the row about the formatter in `docs/decisions.md`.
4. Run `make format`. Blood's formatter can remove the columns.
