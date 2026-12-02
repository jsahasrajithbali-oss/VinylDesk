# VinylDesk

<img width="3420" height="2214" alt="Pasted 2026-12-02 at 2 41 43 PM" src="https://github.com/user-attachments/assets/c0a25805-e85a-4a32-bae8-017a811803f6" />




<p align="center">
  <strong>Your music. Your desktop. Your artwork.</strong>
</p>

VinylDesk is a customizable macOS desktop music widget that displays the album artwork and track information for your currently playing music AND IT IS NOT A DYNAMIC ISLAND.

## Features

- **Live album artwork** from Apple Music.
- **Custom desktop widget** with a draggable position.
- **Independent width and height controls** for precise widget sizing.
- Preset Small, Medium and Large sizes as quick starting points.
- Adjustable opacity, corner radius and shadow.
- Show or hide track title, artist, album, source label and playback indicator.
- Artwork Fill and Fit modes.
- Adjustable text alignment and gradient strength.
- Dynamic menu bar and Dock artwork.
- Saved widget position and settings.
- Native macOS settings interface.

## Download

Download the latest release from [GitHub Releases](https://github.com/jsahasrajithbali-oss/VinylDesk/releases/latest).

## Installation

1. Download `VinylDesk.dmg` from the latest release.
2. Open the DMG.
3. Drag `VinylDesk.app` into Applications.
4. Open VinylDesk from Applications.

The app may display a macOS security warning because the current release is not Developer ID signed or Apple-notarized. Only install builds obtained from the official repository.

## Requirements

- A compatible macOS version (the current release build targets macOS 27.2 or later).
- Apple Silicon Mac for the current ARM64 release.
- Apple Music for playback information and album artwork.

## Permissions

VinylDesk uses Apple Events to read currently playing information from Apple Music. If macOS asks for permission, allow VinylDesk to control Music in:

**System Settings → Privacy & Security → Automation**

## Resize the Widget

Open **Settings → Appearance**.

- Choose Small, Medium or Large to apply a preset.
- Adjust **Width** and **Height** separately to create a custom size.
- Changes are applied to the desktop widget immediately and saved automatically.

## Build From Source

```bash
git clone https://github.com/jsahasrajithbali-oss/VinylDesk.git
cd VinylDesk
open Vinyalpod.xcodeproj
```

In Xcode, select the `Vinyalpod` scheme, then use **Command + B** to build or **Command + R** to run.

## Project Structure

```text
Vinyalpod/
├── Vinyalpod.xcodeproj/
├── Vinyalpod/
│   ├── Assets.xcassets/
│   ├── DesktopWidgetView.swift
│   ├── NowPlayingController.swift
│   ├── SettingsStore.swift
│   ├── SettingsView.swift
│   └── VinylDeskApp.swift
├── README.md
├── CONTRIBUTING.md
├── CHANGELOG.md
├── SUPPORT.md
└── LICENSE
```

## Support

- [Report a bug](https://github.com/jsahasrajithbali-oss/VinylDesk/issues)
- [Request a feature](https://github.com/jsahasrajithbali-oss/VinylDesk/issues)
- See [SUPPORT.md](SUPPORT.md) for details.

## License

VinylDesk is released under the MIT License. See [LICENSE](LICENSE).

## Disclaimer

VinylDesk is an independent project and is not affiliated with, endorsed by, or sponsored by Apple or Apple Music. Apple and Apple Music are trademarks of Apple Inc.
