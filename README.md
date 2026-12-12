# Noxis

SwiftUI iOS app starter, intended for building through GitHub Actions.

## Included
- Four tabs: Cards, Wallpapers, Passcode, System.
- Import and app-local storage for `.passthm`, `.tendies`, `.zip`, plist and image files.
- Basic plist reader for standalone plist files.
- App-local log file `hotdog_wallet.log`.
- Theme and accent selection.
- About section: `Noxis by kyuuriq197`, Telegram `@kyuuriq`.
- GitHub Actions can build an unsigned IPA or a signed, installable IPA.

## Build
1. Create a GitHub repository.
2. Upload the contents of this folder to the repository root (not the enclosing folder).
3. Open **Actions** and run **Build Noxis IPA**.
4. Choose `unsigned`, `apple_free`, or `china_paid`.
5. Download the IPA artifact and install it with AltStore/Sideloadly, Xcode Devices, or a trusted enterprise installer.

Pushing to `main` builds the unsigned IPA.

## Signing secrets

Add these secrets in **Settings -> Secrets and variables -> Actions**.

### Free Apple Developer certificate

- `FREE_APPLE_P12_BASE64` - exported `.p12` certificate, base64 encoded.
- `FREE_APPLE_P12_PASSWORD` - password of the `.p12`.
- `FREE_APPLE_PROFILE_BASE64` - development provisioning profile, base64 encoded.

Choose `apple_free` for the workflow run. The profile must include
`dev.kyuuriq.noxis` and the UDIDs of the devices that will install the IPA.

### Paid Chinese enterprise or distribution certificate

- `PAID_CHINA_P12_BASE64` - exported `.p12` certificate, base64 encoded.
- `PAID_CHINA_P12_PASSWORD` - password of the `.p12`.
- `PAID_CHINA_PROFILE_BASE64` - matching mobileprovision profile, base64 encoded.

Choose `china_paid` for the workflow run. The profile must use bundle ID
`dev.kyuuriq.noxis` and should be an enterprise profile for enterprise installation.

`BUILD_KEYCHAIN_PASSWORD` is optional. If omitted, the workflow uses a temporary
keychain password automatically.

## Limitations
This is a safe starter app, not a reconstruction of the compiled VoidWallet binary.
It does not implement sandbox escapes, private XPC calls, access to other apps' containers,
or writes to protected iOS system directories. Wallpaper selection is preview/export only;
iOS does not provide third-party apps a public API for silently setting system wallpaper.
Unsigned IPAs cannot be installed directly. Installation requires a matching Apple
signature and provisioning profile.

## Requirements
- Xcode 16 or newer (GitHub runner uses `macos-latest`)
- iOS deployment target: 17.0
