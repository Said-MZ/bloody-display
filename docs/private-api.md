# Private macOS functions

These functions have no Apple documentation, and a macOS release can change them. **Measured** means a test on macOS 27.2.1, Apple silicon.

| Function | Use | Evidence |
|---|---|---|
| `IOAVServiceCreateWithService` | Opens a video connection | Source of m1ddc and MonitorControl |
| `IOAVServiceCopyEDID` | Reads the screen data that macOS uses. It returns the override when one is active | Measured |
| `IOAVServiceSetVirtualEDIDMode` | Mode 2 with data sets an override. Mode 0 without data removes it | Mode 2 measured: it restored 2560 x 1080, and the hardware tests use it. Mode 0 returned success, but its effect was not checked on a screen |
| `CoreDisplay_DisplayCreateInfoDictionary` | `IODisplayLocation` gives the registry path of a display | Measured; MonitorControl uses it too |
| `CGSGetNumberOfDisplayModes`, `CGSGetDisplayModeDescriptionOfLength`, `CGSGetCurrentDisplayMode`, `CGSConfigureDisplayMode` | The full mode list, with HiDPI modes | Source of displayplacer; measured |

## Volume commands

`IOAVServiceWriteI2C` and `IOAVServiceReadI2C` send DDC/CI packets on the video connection. The chip `0x37`, the address `0x51`, the packets and the waits come from the source of m1ddc and MonitorControl. Code `0x62` is the volume.

- Built-in HDMI port of a MacBook Pro with M4: a write changed the value, and a read gave the new value. Measured.
- USB-C hub with an `AG9421` converter, same monitor: each write reported success, but nothing changed. Reads gave bytes without a valid checksum. BetterDisplay failed too. Measured.

- After a write, the monitor can give one to three empty answers. For about 7 seconds after a restart of the connection, it gave more, and one command was lost. Measured on the built-in HDMI port. A key press in that time can have no effect.

So a successful write proves nothing. The app controls the volume only after a valid answer.

## Match a display to its connection

Both registry paths contain the same `dispextN`. Example: `.../dispext0@84000000/...` for the display and `.../dispext0:dcpav` for the `DCPAVServiceProxy`. Measured with one external display only. **Not tested with two.**

## Mode description

The length is `0xD4`. displayplacer's `modes_D4` gives the first group. The second group was found by a comparison with Apple's public function.

| Offset | Type | Value | Source |
|---|---|---|---|
| `0x00` | UInt32 | Mode number | displayplacer |
| `0x08`, `0x0C` | UInt32 | Width and height in points | displayplacer |
| `0xBE` | UInt16 | Refresh rate, whole Hz | displayplacer |
| `0xC0` | UInt32 | The same flags as `CGDisplayMode.ioFlags`. Valid is 1 and safe is 2 in `IOGraphicsTypes.h` | Measured |
| `0xC8`, `0xCC` | UInt32 | Width and height in pixels | Measured |

`a trial mode takes effect and the old mode comes back` in `tests/mac/display/screens_tests.blood` depends on this layout. Run `make test-hardware` after each macOS update.

## Brightness and volume keys

The event tap is public. The bits inside a media key event are not documented. They come from the source of [MediaKeyTap](https://github.com/MonitorControl/MediaKeyTap), as do key codes 144 and 145.

## The app with BetterDisplay

Both apps use a session event tap for the brightness keys, and the first tap in the list gets the key. BetterDisplay can move its tap to the front again, for example after a mode change. Measured with `CGGetEventTapList`. Quit BetterDisplay before you test the keys.

## The run loop of the key tap

The tap source needs `kCFRunLoopDefaultMode` and `NSEventTrackingRunLoopMode`. Measured: with the text `kCFRunLoopCommonModes`, no key arrived. With the default mode only, macOS can stop the tap while a menu is open. Test both states after a change, because no automatic test covers this.
