# plain.

**Just text. Nothing else.**

A minimal, native text editor for macOS. Built with Swift, SwiftUI and AppKit, without third-party runtime dependencies.

[Download v1.0.0 for Apple Silicon](https://github.com/demissu/plain/releases/download/v1.0.0/plain-1.0-arm64.dmg) · [All releases](https://github.com/demissu/plain/releases)

## Screenshots

| Light | Dark |
|:--:|:--:|
| ![plain. in light mode](screenshots/light.webp) | ![plain. in dark mode](screenshots/dark.webp) |

## Features

- Native document windows and automatic saving
- Native window tabs (merge windows from the Editor menu)
- Light and dark appearance
- Find and replace
- Optional line numbers, line and character counts
- Adjustable font size and word wrapping
- UTF-8 plain text support
- Geist Mono when installed, otherwise system monospace

## Installation

Requires macOS 14 or later and Apple Silicon.

1. Download the DMG from Releases.
2. Open it and drag plain. into Applications.
3. Open plain.

The release is ad-hoc signed and not Apple-notarized. macOS may block opening it. If you trust the download, review the available approval option in System Settings → Privacy & Security.

To make plain. your default TXT editor, select a TXT file in Finder, choose Get Info → Open with → plain → Change All. You can also drop TXT files onto the application icon.

## Build from source

Requirements: macOS, Xcode and XcodeGen.

```sh
git clone https://github.com/demissu/plain.git
cd plain
chmod +x build.sh package.sh
./build.sh
```

Save open documents before building: the script installs the application in `~/Applications`.

To create the Apple Silicon DMG in `dist/`:

```sh
./package.sh
```

## Philosophy

Software doesn't always need to do more. Sometimes, less is enough.

## License

[MIT](LICENSE) © 2026 Furkan Eldem
