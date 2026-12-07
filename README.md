# plain. — Just text. Nothing else.
macOS 14+, Apple Silicon. Run `./build.sh` to build and install. Save open documents before installing.
Native document windows, system autosave, native tab merging (Editor menu), native find/replace, optional line numbers in Settings, font size shortcuts, UTF-8 plain text. Use Finder Get Info > Open with > plain > Change All to choose the default app. Drop TXT files onto the app icon to open via macOS document handling. Geist Mono is used if installed; otherwise system monospace. No Finder extension.
Validation: Swift syntax parsed on Linux; macOS SDK compilation and runtime behavior require testing on a Mac.

## Distribution
Run `./package.sh` on macOS to build the Apple Silicon DMG in `dist/`. The build uses ad-hoc signing and is not notarized. The icon is bundled as AppIcon.icns.
