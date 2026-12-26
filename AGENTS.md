# Guide for agents and contributors

Bloody Display is a macOS menu bar app. It is written in [Blood](https://blood-lang.org) only: no Swift, no Objective-C files, no dependencies. Read this file, then the document for your task.

| Document | Read it when |
|---|---|
| [docs/architecture.md](docs/architecture.md) | You change any code |
| [docs/private-api.md](docs/private-api.md) | You touch `src/mac/`, or need a new macOS function |
| [docs/decisions.md](docs/decisions.md) | You want to change how something works |
| [docs/roadmap.md](docs/roadmap.md) | You start a new feature |
| [docs/release.md](docs/release.md) | You publish a version |
| [docs/research.md](docs/research.md) | You need the mechanism behind a BetterDisplay feature |

## Commands

```sh
make check           # type check and lint
make test            # logic tests, no hardware
make format          # formats all Blood files
make format-check    # lists the files that are not formatted
make style           # lists short names, long functions and deep blocks
make test-hardware   # uses the real external screen: it gets darker and goes black for some seconds
make app             # builds build/Bloody Display.app
make package         # puts the app in build/BloodyDisplay.zip
make run             # builds and opens the app
```

## Learn Blood first

Blood is new, so your memory of it is probably wrong. Do not write it from memory.

- `blood guide language`, `blood guide ffi`, `blood guide effects` and `blood guide testing` explain the language.
- `blood show --docs std.sys.Fs` shows the documentation of one definition. `blood map --sig 'std.Vec.*'` lists signatures.
- `package.blood` pins the compiler version. Read `blood guide upgrading` before you change it.

## Rules

1. **Never guess.** Use Apple's headers, official documents, the source of an open tool, or a measurement. Write the source in `docs/private-api.md`, or next to the constant.
2. **Success codes prove nothing.** macOS returns success for commands that a monitor ignores. Read the state back, or ask the user.
3. **Fakes are not enough.** Run `make test-hardware` when you change `src/mac/`.
4. **Each risky screen change needs an automatic undo.** Use `Dialog.keep`.
5. **Native functions stay in `src/mac/native.blood`,** and `package.blood` must list each symbol.
6. **Never write to a monitor's EDID memory.** It can destroy the monitor.
7. **Do not decompile BetterDisplay,** and do not copy from it. Its documents and its visible behavior are fine.
8. **Never commit monitor data.** EDID data contains a serial number. The `local/` folder is ignored for this.
9. `src/core/` calls no native function.
10. Update the documents in the same change as the code.
11. Write tests in `tests/`, in the same folder and with the same name as the source file. Add `_tests` to the name.
12. Search Blood's library with `blood map --sig` before you write a helper. Mark each item `priv` when no other file needs it.
13. A native function that gives the app an object to release returns `Owned`. Write `defer x.release()` directly after it, or call `keep_until_exit` when macOS needs the object until the app ends. The compiler refuses a forgotten release. When C writes the object to a `mut` parameter, call `Owned.from_out` at once, because the compiler cannot check that step.
14. Run `make format` before each commit. CI refuses a file with another format. A line has at most 100 characters. Shorten a comment or a string yourself, because the formatter cannot.
15. Use full words for names: `controller`, not `c`. Known terms stay: `id`, `hz`, `x`, `y`, `min`, `max`. `make style` finds most short names.
16. Leave a loop or a function early, and do not nest. A function has at most 50 lines and 3 blocks in each other. `tools/style/README.md` has the rules.

## Work process

1. Make a branch from `main`. Sign each commit.
2. Add a test for each new rule in `src/core/`.
3. Open a PR with a **Tested** section that contains a real check, not only unit tests.
4. A reviewer with a fresh context reviews the diff before the owner does.
5. Read the comments of the review bots. They do not know Blood well, so check each claim before you change code. Fix it, or answer with the reason.

Both bots are free with limits, so use them with care:

- **CodeRabbit** reviews each PR once. Push all fixes together, then comment `@coderabbitai review` one time if the change is large. With fewer than 10 stars, the first review can also need this comment.
- **Sourcery** reads 10,000 changed lines each month, and 2,500 in one PR. It reviews only PRs with the label `second-review`. Use the label for risky changes, such as `src/mac/` and native functions.

## Traps

- A probe tool must not change the screen. One such tool cost an hour of false results.
- Blood runs tests at the same time and caches the results. Both are wrong for screen tests, so use `make test-hardware`.
- `CGDisplayCopyAllDisplayModes` hides most HiDPI modes, and cannot return to one.
- The display ID can change after a reconnect. Use `Monitor` for anything that you keep.
- Blood's `objc` package cannot make classes for other packages, because they may not use raw memory. `src/mac/input/inbox.blood` makes the one class that we need.
- An ad-hoc signature changes with each build, so macOS can forget the Accessibility permission. An app that you start from a terminal uses the permission of the terminal.
- BetterDisplay can run at the same time, change the same settings and take the brightness keys. Quit it before you judge a result.
