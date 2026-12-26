# Architecture

```
app/   menu and event loop  --->  core/  all rules, and the services that they need
  |                                 ^
  +------------------------------>  mac/   layers that implement the services
```

| Folder | Namespace | Job |
|---|---|---|
| `core/` | `bloody.core` | Values, rules and `Controller`. No native calls |
| `mac/` | `bloody.mac` | One layer for each macOS mechanism. `native.blood` declares every native function |
| `app/` | `bloody.app` | The menu as data, its drawing, and the event loop |

`core/ports.blood` has the services. Blood checks the `needs` of each function, so a rule cannot reach macOS in a hidden way.

## State

`Controller` holds the state of the displays, and `Volume` holds the state of the sound. `run` in `app/main.blood` owns the only one of each. There are no global variables.

macOS callbacks cannot reach that state. A callback in `mac/inbox.blood` only writes to the `Inbox`, then wakes the event loop. The loop reads the inbox and calls the controller. Everything runs on the main thread. Two kinds of callbacks are different. The slider callbacks in `mac/slider.blood` change the picture or the sound themselves, because the loop stops while a menu is open. The loop reads the sliders when the menu closes. Also, macOS calls `on_output` in `mac/speaker.blood` on another thread, so it only sends a message to the main thread.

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

1. Add the rule to `core/`, with a service in `ports.blood` if it needs macOS.
2. Test the rule with the fake `Mac` layer in `controller_tests.blood`.
3. Implement the service in `mac/`, and add a hardware test. Add its name to `HARDWARE_TESTS` in the `Makefile`.
4. Add a `Command` and a `Line` in `app/menu.blood`, and handle the command in `perform`.
