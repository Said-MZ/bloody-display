# Decisions

The owner decided: the name, GPL-3.0, Apple silicon only, the Blood language, and the feature order.

The implementer decided the rest. The least certain is first.

| Decision | Reason | Change it when |
|---|---|---|
| Brightness is a list of levels, not a slider | Our event loop stops while a menu is open | The app gets its own window |
| An override of the screen data stays when the app quits, and after **Forget** | A sudden change can break the picture | Users expect a full undo |
| The minimum brightness is 2 of 16 steps | A black screen hides the menu | Users want full black, with a safe way back |
| Restoring the color tables affects all displays | Apple has no function for one display | Another color app conflicts |
| Two equal monitors that report no serial number share their settings | There is no better stable identity yet | Somebody has this setup |
| Refresh rates are whole numbers | The mode data has whole numbers only, so 59.94 and 60 look equal | A user needs 59.94 Hz |
| The app does not control built-in brightness | macOS already does it | Sync between displays arrives |
| No on-screen bar for the keys | The picture itself shows the change | Volume arrives |
| Questions use `CFUserNotificationDisplayAlert` | It has a time limit, and macOS draws it | We need a countdown |
| Private functions link at build time | It is the way that Blood declares native functions. The app does not start if macOS removes one | macOS removes one |
