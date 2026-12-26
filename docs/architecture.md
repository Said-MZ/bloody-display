# Architecture

```
src/app/   menu and event loop  --->  src/core/  all rules, and the services that they need
  |                                      ^
  +----------------------------------->  src/mac/   layers that implement the services
```

| Folder | Namespace | Job |
|---|---|---|
| `src/core/` | `bloody.core` | Values and rules. No native calls |
| `src/core/display/` | | `Controller`, the modes, and the screen data |
| `src/core/sound/` | | `Volume` |
| `src/mac/` | `bloody.mac` | One layer for each macOS mechanism. `native.blood` declares every native function |
| `src/mac/display/` | | Displays and modes, the video connection, color tables |
| `src/mac/sound/` | | The audio output, and the DDC/CI commands |
| `src/mac/input/` | | The inbox of the callbacks, the keys, the sliders |
| `src/mac/system/` | | Dialogs, the settings file, the login item |
| `src/app/` | `bloody.app` | `main`, the event loop, and `menu/`: the menu as data, and its drawing |

`tests/` has the same folders. `src/a/b.blood` has its tests in `tests/a/b_tests.blood`. The name must end in `_tests.blood`, because Blood leaves such files out of the app. `tests/core/fake_mac_tests.blood` has the fake Mac that several tests use, and `tests/mac/external_display_tests.blood` finds the real monitor. Files that only call macOS, such as `dialogs.blood`, have no tests.

The patterns: `src/core/` has ports, and `src/mac/` has their adapters. A menu line holds a `Command` value, and the event loop runs it. A callback writes to the `Inbox`, and the event loop reads it.

`src/core/ports.blood` has the services. Blood checks the `needs` of each function, so a rule cannot reach macOS in a hidden way.

## State

`Controller` holds the state of the displays, and `Volume` holds the state of the sound. `EventLoop` in `src/app/event_loop.blood` owns the only one of each. The `Controller` owns the `Settings`, which hold what the app saved. There are no global variables.

macOS callbacks cannot reach that state. A callback in `src/mac/input/` only writes to the `Inbox`, then wakes the event loop. The loop reads the inbox and calls the controller. Everything runs on the main thread. Two kinds of callbacks are different. The slider callbacks in `src/mac/input/slider.blood` change the picture or the sound themselves, because the loop stops while a menu is open. The loop reads the sliders when the menu closes. Also, macOS calls `on_output` in `src/mac/sound/speaker.blood` on another thread, so it only sends a message to the main thread.

## The event loop

1. Refresh, if a screen change settled. A new audio output refreshes only the volume. Screen messages come in groups, so the loop waits 500 ms.
2. Run `Controller.tick`, and look for the Accessibility permission while it is missing.
3. Draw the menu again if something changed.
4. Wait for one event, or for the next planned work.
5. Read the inbox and act on it.

`Controller.refresh` runs at start, on wake and on each screen change. It must be safe to run many times.

macOS runs its own loop while a menu is open, so ours stops. So the callbacks of the sliders change the monitor themselves. `menuWillOpen:` reads the volume again before the user can move the slider. Volume keys still arrive while a menu is open, but at most two steps wait for the loop, because many steps would be one loud jump.

## Risky changes

The controller makes the change, then calls `Dialog.keep`. The answer is `false` after 15 seconds, and then the controller goes back. "Undo" is the default button, because the user can press Return on a screen that they cannot read.

If the undo fails, macOS restores all permanent modes. `Dialog.tell` does not wait, so only a question stops the event loop. The loop turns the keyboard tap off for that time, because a stopped tap delays every key.

A trial mode uses `kCGConfigureForAppOnly`, so macOS also undoes it if the app crashes. Screen data has no such protection.

## Automatic screen data

It runs only for data that the user saw and kept. Two limits protect the user:

- **Two attempts.** Each attempt causes a screen change, which causes a refresh. The limit stops a loop. A success or a wake resets the count.
- **Ten seconds.** If the display is not back by then, the app restores the factory data and turns the feature off. A wake starts this time again. The app cannot see the difference between a failure and a cable that you disconnect in these ten seconds.

## Settings

`~/Library/Application Support/Bloody Display/settings.json`. The app moves a damaged file to `settings.json.damaged`. If it cannot read or move a file, it does not save.

## Add a feature

1. Add the rule to `src/core/`, with a service in `ports.blood` if it needs macOS.
2. Test the rule with the fake `Mac` layer in `tests/core/fake_mac_tests.blood`.
3. Implement the service in `src/mac/`, and add a hardware test. Give the test the tag `hardware`, and add its name to `HARDWARE_TESTS` in the `Makefile`.
4. Add a `Command` and a `Line` in `src/app/menu/lines.blood`, and handle the command in `perform`.
