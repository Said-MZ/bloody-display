![Bloody Display](docs/images/banner.jpg)

# Bloody Display

A free and open source display manager for Apple silicon Macs. It lives in the menu bar, and it is written in [Blood](https://blood-lang.org).

**Version 0.1 does this:**

- Changes the resolution, HiDPI mode and refresh rate. A change goes back after 15 seconds unless you keep it.
- Keeps the shape of a monitor that sometimes reports the wrong one.
- Dims external displays through the picture. The backlight does not change.
- Uses the brightness keys for the external display under the pointer.
- Changes the volume of the monitor itself, from the menu and with the volume keys.

Volume through hubs, more monitor commands (DDC), virtual screens and more are in the [roadmap](docs/roadmap.md).

## Install

You need an Apple silicon Mac with macOS 15 or later, and [Homebrew](https://brew.sh).

```sh
brew install --cask said-mz/tap/bloody-display
```

Then open **Bloody Display** from Applications. It has no Dock icon, only an icon in the menu bar.

The app is not notarized by Apple. The Homebrew recipe removes the quarantine mark, so macOS opens the app without its usual check. If you do not want that, build the app from the source.

## Build

You need an Apple silicon Mac, macOS 15 or later, the Xcode command line tools, and [Blood](https://github.com/anomalyco/blood#readme).

```sh
make run    # build the app and open it
make test   # run the tests
```

Move `build/Bloody Display.app` to `/Applications` before you use **Open at login**.

For the brightness and volume keys, select **Allow the brightness and volume keys…** and allow the app in Accessibility. Each new version has a new signature, so macOS can ask again. Quit BetterDisplay first, because it can take the keys.

If the menu says **the monitor does not answer**, the hub or adapter probably blocks the commands (DDC/CI), or they are off in the menu of the monitor. Connect the monitor directly to the Mac.

## Keep the shape of a screen

When the picture is correct, select **Screen shape > Always keep the current shape**. The app applies this shape again each time the monitor reports something else. It never writes to the monitor.

**If the screen stays black,** wait 15 seconds. If it is still black, quit the app, then disconnect the video cable and connect it again. This last step is not tested.

## Contribute

Read [AGENTS.md](AGENTS.md) first. It applies to people and to coding agents.

## License

[GPL-3.0](LICENSE)
