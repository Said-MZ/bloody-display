# Release

Users install the app with Homebrew, from the tap [Said-MZ/homebrew-tap](https://github.com/Said-MZ/homebrew-tap).

1. Change both versions in `support/Info.plist`, and merge that to `main`.
2. Make and push a signed tag with the same version: `git tag -s v0.1.0 -m v0.1.0 && git push origin v0.1.0`. CI tests, builds and publishes `BloodyDisplay.zip`.
3. In the tap, change `version` and `sha256` in `Casks/bloody-display.rb`. The log of the release job shows the checksum.
4. Install it: `brew update && brew upgrade --cask bloody-display`.

The app has only an ad-hoc signature, so macOS blocks a downloaded copy. The cask removes the quarantine mark after the install, as the cask of [AeroSpace](https://github.com/nikitabobko/homebrew-tap/blob/main/Casks/aerospace.rb) does. Delete that step when the project has an Apple developer account and notarizes the app.
