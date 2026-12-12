# Noxis

SwiftUI iOS app starter, intended for building through GitHub Actions.

## Included
- Four tabs: Cards, Wallpapers, Passcode, System.
- Import and app-local storage for `.passthm`, `.tendies`, `.zip`, plist and image files.
- Basic plist reader for standalone plist files.
- App-local log file `hotdog_wallet.log`.
- Theme and accent selection.
- About section: `Noxis by kyuuriq197`, Telegram `@kyuuriq`.
- GitHub Actions workflow builds an **unsigned** IPA artifact.
- The workflow uses an Intel macOS runner and rejects IPA files larger than 400 KiB.

## Build
1. Create a GitHub repository.
2. Upload the contents of this folder to the repository root (not the enclosing folder).
3. Open **Actions** and run **Build Noxis IPA**, or push to `main`.
4. Download the `Noxis-unsigned-IPA` artifact from the workflow run.

## Limitations
This is a safe starter app, not a reconstruction of the compiled VoidWallet binary.
It does not implement sandbox escapes, private XPC calls, access to other apps' containers,
or writes to protected iOS system directories. Wallpaper selection is preview/export only;
iOS does not provide third-party apps a public API for silently setting system wallpaper.
An unsigned IPA is not directly installable without an appropriate signing workflow.

## Requirements
- Xcode 16 or newer (GitHub runner uses Intel `macos-15-intel`; app target is arm64)
- iOS deployment target: 17.0
