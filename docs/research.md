# How BetterDisplay works: research for a free clone

Date: 2026-12-26. BetterDisplay 5.4.2, macOS 27.2.1, Apple silicon, LG ULTRAWIDE through an `AG9421` converter.

**Method.** Official guide and CLI help, the system functions the app imports, tests on this Mac, and the source of open source tools. No code was decompiled or copied. The license check was not examined.

**Confidence labels**
- **Measured**: seen on this Mac.
- **Documented**: stated in the official guide or in open source code that was read.
- **Inferred**: the app imports this function, and the function fits the feature. The exact use is not proven.

## 1. Features and how each one works

| Feature | Mechanism | Confidence | In BetterDisplay | Difficulty |
|---|---|---|---|---|
| Monitor (DDC) brightness, contrast, volume, input, power | VCP codes over I2C: `IOAVServiceWriteI2C` / `ReadI2C`, chip `0x37`, data address `0x51`. Codes: `10` brightness, `12` contrast, `62` volume, `8D` mute, `60` input, `D6` power | Documented | Free | Medium |
| DDC on a built-in HDMI port with an MCDP29xx chip | The same, but at chip `0xB7`, only when the parent's `EPICProviderClass` is `AppleDCPMCDP29XX` | Documented (m1ddc) | Free | Small |
| Apple display brightness | `DisplayServicesGet/SetBrightness` | Inferred | Free | Small |
| Software dimming | Scales the color table: `CGSetDisplayTransferByTable`. 30% gave a table top of 0.6; 10% gave 0.2 | Measured | Free | Small |
| Combined brightness | One slider: hardware first, then software below a switching point. 60% = hardware 0.2 and software 1.0; 30% = hardware 0 and software 0.6. So the switching point is 50% here | Measured | Free | Small |
| Overlay dimming | A dark window above everything, for displays without a color table | Documented | Free | Small |
| Software volume, mute, EQ | Core Audio process tap plus aggregate device: `AudioHardwareCreateProcessTap`. macOS 14.2+, needs the System Audio Recording permission | Documented | Volume free, EQ Pro | Large |
| Brightness and volume keys | `CGEventTapCreate`; needs a privacy permission | Inferred | Free | Medium |
| On-screen display | System `OSDManager`, or a custom window | Inferred | Free | Small |
| Resolution and refresh rate | `CGSGetNumberOfDisplayModes`, `CGSConfigureDisplayMode`; public `CGConfigureDisplayWithDisplayMode` works only for the modes that it lists, and it hides most HiDPI modes | Inferred / Measured | Free | Small |
| Custom monitor data (EDID) | `IOAVServiceSetVirtualEDIDMode(service, 2, data)`; mode 0 undoes it. Restored 2560 x 1080 @ 100 Hz here | Measured | Pro | Small |
| Write EDID into the monitor | Permanent write to the monitor's memory. It can destroy the monitor | Documented | Pro | **Do not build** |
| Flexible HiDPI, way 1 | Changes the system configuration for a display model, with administrator approval. A privileged helper is in the app bundle | Documented; helper's role inferred | Pro | Large |
| HiDPI, way 2 | A `CGVirtualDisplay` at 2x, then the real display mirrors it | Documented (hidpi-mirror, MIT) | - | Medium |
| Virtual screens | `CGVirtualDisplay`, `...Descriptor`, `...Settings`, `...Mode` | Documented | Presets free, custom Pro | Medium |
| Connect and disconnect | `CGSConfigureDisplayEnabled` | Inferred (displayplacer uses it for this) | Pro | Medium, risky |
| Mirror, main display, arrangement | `CGConfigureDisplayMirrorOfDisplay`, `CGConfigureDisplayOrigin` | Inferred | Partly Pro | Small |
| Rotation | `SLSSetDisplayRotation` | Inferred | Free | Small |
| HDR switch | `SLSDisplaySetHDRModeEnabled` | Inferred | Forced HDR Pro | Small |
| XDR presets | `SLSDisplaySetActivePresetIndex` | Inferred | Free | Small |
| Extra XDR brightness, color table way | Color table values above 1.0 while HDR is active. Apple silicon | Documented; the detail is inferred | Pro | Medium |
| Extra XDR brightness, Metal way | A click-through window with an HDR Metal layer, `multiply` filter, and a value above 1.0 | Documented (XDRBoost, MIT) | Pro | Medium |
| Color modes (RGB, YCbCr, range, depth) | Connection modes. The set function was not identified | Unknown | Free | Large |
| Color profiles | `ColorSyncDeviceSetCustomProfiles` | Inferred | Free | Small |
| Night Shift, True Tone | `CBBlueLightClient`, `CBTrueToneClient` | Inferred | Free | Small |
| Image filters, LUTs | Compositor filters. The exact function was not identified | Unknown | Pro | Large |
| Inverted and gray screen | `IOMobileFramebufferSetColorRemapMode` | Inferred | Free | Small |
| Picture in picture, streaming | ScreenCaptureKit `SCStream`, drawn with Metal; needs Screen Recording | Inferred | Pro | Large |
| TV control over HDMI (CEC) | CEC tunnel through DPCD: `IODPDeviceRead/WriteDPCD` | Documented | Free | Large |
| Network TVs and receivers | LG webOS, Samsung Tizen, Philips, Yamaha network protocols | Documented | Free | Large |
| Configuration protection | Saves values, listens for display changes, sets them again, and pauses if another app fights it | Documented | Pro | Medium |
| Groups and sync | Copies one display's values to others, optionally in nits | Documented | Partly Pro | Medium |
| Ambient light automation | Light sensor through `IOHIDEventSystemClient` | Inferred | Free | Medium |
| Sidecar | `SidecarDisplayManager` | Inferred | Partly Pro | Medium |
| CLI, HTTP, URL, Shortcuts, widgets, MCP | One command layer with several front ends | Documented | Free | Medium |

Run `betterdisplaycli help` for the full parameter list.

## 2. Findings about this monitor

- The monitor sends different EDID data at different times. The serial number is the same. One version is 2560 x 1080, the other is 2560 x 1440. **Measured.** The trigger is not known.
- DDC does not work through the USB-C hub, and works on the built-in HDMI port. Through the hub, the Mac reports success for writes, but the user saw no change. Reads return no valid reply. **Measured.** Therefore "success" from the Mac proves nothing.
- The connection's `EPICProviderClass` is `DCPDP13Service`, not MCDP29xx, so address `0xB7` does not apply.
- Reports about similar USB-C to HDMI hubs show the same failure. The same monitor answers without the hub, so the monitor setting is not the cause.
- The app must therefore let the user confirm that DDC works, and use software control if not.

## 3. Design rules for the clone

1. Each control has several backends: Apple, DDC, software. The user or a test selects one per display.
2. Never trust a DDC write result. Read the value back, or ask the user.
3. Identify a display by vendor, model and serial number. `displayID` changes.
4. Apply saved state again after wake, reconnect and restart.
5. Each risky display change has a timer that undoes it, unless the user confirms.
6. Reset color tables on exit. Never disconnect the last display.
7. Private functions can change in any macOS release. Keep them in one module and check that each exists before use.
8. Private functions make the Mac App Store unlikely. Plan for direct download and Homebrew.

## 4. Suggested order

1. **v0.1**: display list, custom EDID with automatic apply, resolution and refresh rate, combined brightness, keys.
2. **v0.2**: software volume, DDC with a guided test, configuration protection.
3. **v0.3**: HiDPI through virtual screens, virtual screens, connect and disconnect.
4. **v0.4**: XDR brightness, color profiles, HDR, CLI.
5. **Later**: picture in picture, filters, CEC, network TVs, sync.

## 5. Code that can help

| Project | License | Use |
|---|---|---|
| waydabber/m1ddc | MIT | DDC on Apple silicon |
| MonitorControl/MonitorControl | MIT | DDC, keys, dimming |
| KhaosT/CGVirtualDisplay | Apache-2.0 | Virtual screens |
| pasky/hidpi-mirror, lrylnx/HiDPI-Switch | MIT | HiDPI |
| arronLu-nio/XDRBoost, sandydoo/xdr-boost | MIT | XDR brightness |
| jakehilborn/displayplacer | MIT | Modes, rotation, connect |

## 6. Decisions

1. Name: **Bloody Display** (decided).
2. License: **GPL-3.0** (decided).
3. Language: **Blood** (decided). Its toolchain needs macOS 15, so that is the oldest version.
4. **Apple silicon only** (decided).
5. Repository: private for now. Monitor data files contain serial numbers, so never commit one.

## 7. Not known yet

- The functions for color modes and image filters.
- The exact flexible scaling steps on Apple silicon.
- If the EDID fix survives a restart or a reconnect.
- What changes the monitor's EDID data.

## Sources

- https://betterdisplay.pro/guide/ (free and Pro list, scaling, EDID, system configuration, connections, DDC, software audio, CEC, XDR, sliders, color mode, virtual screens, protection)
- https://github.com/waydabber/BetterDisplay (README)
- https://github.com/eliorpom-cmd/lumac/issues/1 and https://github.com/aurora-silicon/linux/issues/7908 (hub DDC failures)
- The projects in section 5
