# Decisions

The owner decided: the name, GPL-3.0, Apple silicon only, the Blood language, and the feature order.

The implementer decided the rest. The least certain is first.

| Decision | Reason | Change it when |
|---|---|---|
| The callback of a slider changes the monitor itself, and the app saves the value when the menu closes | The event loop stops while a menu is open | The app gets its own window |
| The brightness slider has 15 positions | It uses the same steps as the keys and the saved settings | Users want finer steps |
| An override of the screen data stays when the app quits, and after **Forget** | A sudden change can break the picture | Users expect a full undo |
| The app finds the monitor that plays the sound by its name. Two monitors with one name get no volume control | macOS gives the output the name of the monitor, and a wrong match changes the wrong monitor | We find a documented link between an output and a display |
| Mute is volume zero, and quitting while mute leaves the monitor silent | Not all monitors have a mute command | Users expect the mute sign of the monitor |
| The app saves no volume | The monitor keeps it, and its own buttons can change it | A monitor forgets its volume |
| A power loss can undo the newest change of the settings, but never damages the file | A full flush of the drive is slower, and each key press saves | The app saves something that the user cannot set again |
| The minimum brightness is 2 of 16 steps | A black screen hides the menu | Users want full black, with a safe way back |
| Restoring the color tables affects all displays | Apple has no function for one display | Another color app conflicts |
| Two equal monitors that report no serial number share their settings | There is no better stable identity yet | Somebody has this setup |
| Refresh rates are whole numbers | The mode data has whole numbers only, so 59.94 and 60 look equal | A user needs 59.94 Hz |
| The app does not control built-in brightness | macOS already does it | Sync between displays arrives |
| No on-screen bar for the keys | The picture, the sound and most monitors show the change | A monitor shows nothing |
| Questions use `CFUserNotificationDisplayAlert` | It has a time limit, and macOS draws it | We need a countdown |
| Our own `Owned` type marks objects to release, not `Retained` from Blood's `objc` package | Its owner works only with its own object types, so each native function would change | The package accepts other handle types |
| Private functions link at build time | It is the way that Blood declares native functions. The app does not start if macOS removes one | macOS removes one |
| Our own formatter in `tools/format/`, with aligned columns | Blood has none yet, and the owner wants columns | `blood fmt` arrives. `tools/format/README.md` tells how to delete ours |
| Our own style check in `tools/style/`, with limits of 50 lines and 3 blocks | `blood lint` has no such rules. The limits come from ESLint, SwiftLint and RuboCop | `blood lint` gets these rules |
