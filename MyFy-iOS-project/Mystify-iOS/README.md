# Mystify iOS

A native, local-first iPhone music player inspired by the public feature set and visual direction of the Mystify desktop project. This is a new SwiftUI/AVFoundation implementation for iOS; it is not a binary conversion of the Windows/Rust application and does not include Spotify playback.

## Included in this version

- Import audio from the iOS Files picker; imported tracks are copied into the app's `Documents/MystifyMusic` folder.
- Local library with embedded title, artist, album and artwork metadata where available.
- Playback through `AVAudioEngine` and `AVAudioPlayerNode`.
- Background audio session and Lock Screen / Control Center transport controls.
- Play/pause, next/previous, seek, shuffle, repeat and an editable playback queue.
- Favorites, recently added tracks, search and locally stored listening counts.
- Eight-band parametric EQ.
- Synced LRC lyrics from a matching sidecar `.lrc` file; when none is present, the app can query LRCLIB over the internet.
- Dark Liquid Glass-inspired SwiftUI interface.
- GitHub Actions workflow that builds an unsigned `.ipa` on a macOS runner.

Audio format support is determined by the decoders available on the target iOS version. MP3, AAC/M4A, WAV, AIFF and Apple Lossless are typical supported formats; confirm unusual or high-resolution formats on-device.

## Build the IPA with GitHub Actions

1. Create a new GitHub repository and upload/push the contents of this folder to its root. Keep `.github/workflows/build-ipa.yml` in place.
2. Open the repository's **Actions** tab.
3. Run **Build Mystify iOS IPA** with **Run workflow**, or push a commit to `main` / `master`.
4. Open the completed workflow run and download the `Mystify-iOS-unsigned-IPA` artifact.
5. Extract the artifact. It contains `Mystify-iOS-unsigned.ipa` and its SHA-256 checksum.

The workflow produces an **unsigned** IPA intentionally. GitHub-hosted CI cannot sign an app using your personal Apple account automatically. Signing is done on your own computer in Sideloadly.

## Install with Sideloadly

1. Install the current Sideloadly version on your Mac or Windows PC and connect the iPhone by USB (or use supported Wi-Fi sideloading after initial pairing).
2. Drag `Mystify-iOS-unsigned.ipa` into Sideloadly.
3. Enter the Apple ID used for signing, then start the sideload.
4. On the iPhone, trust the developer profile under **Settings → General → VPN & Device Management** when iOS asks for it.
5. Launch Mystify and import music from **Files**.

A free Apple ID normally requires re-signing/reinstalling when the 7-day provisioning period expires. A paid Apple Developer account has a longer provisioning period. These limits are imposed by Apple's signing rules, not by Mystify.

## Build locally in Xcode

- Open `Mystify.xcodeproj` on a Mac with Xcode.
- Select the `Mystify` scheme and an iPhone destination.
- Configure a unique Bundle Identifier and your signing Team in the target's **Signing & Capabilities** settings if installing directly from Xcode.
- Build or Archive.

Minimum deployment target: iOS 16.0.

## Adding local LRC lyrics

The app enables Files access to its Documents folder. Audio imports preserve their filenames where possible and are stored under `On My iPhone → Mystify → MystifyMusic`. Place an `.lrc` file next to the corresponding audio file with the same base filename. Example: `Night Drive.mp3` and `Night Drive.lrc`.

## Project layout

- `Mystify/Models` — track model
- `Mystify/Services` — local library, audio engine and lyrics lookup
- `Mystify/ViewModels` — playback/library state
- `Mystify/Views` — SwiftUI screens
- `.github/workflows` — unsigned IPA build workflow

## Notes

- No Spotify credentials, private APIs, DRM bypasses or Spotify stream extraction are used.
- LRCLIB lookup requires an internet connection; local audio playback does not.
- The first build is a native iOS adaptation of local playback features, not a feature-complete port of desktop Spotify integrations, Friend Activity, Connect, casting, extension runtime or Windows-only themes.
- This project is independent and is not affiliated with Spotify or the upstream Mystify authors. Do not copy upstream assets without checking their individual terms.

You can also build from a Mac terminal with `./scripts/build-ipa.sh` after installing Xcode command-line tools. The script creates `Mystify-iOS-unsigned.ipa` in the project root.
