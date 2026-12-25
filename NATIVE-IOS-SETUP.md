# FZ NFC Studio — Native iOS

This repository contains the original web preview and a separate native SwiftUI iOS app.

## Open the native app

1. On a Mac with Xcode 15 or later, open `FZNFCStudio.xcodeproj`.
2. Select the `FZNFCStudio` target and set your Apple Developer Team under **Signing & Capabilities**.
3. Enable **Near Field Communication Tag Reading** for the App ID in the Apple Developer account, and use a provisioning profile that includes the NFC Tag Reading entitlement.
4. Connect a supported physical iPhone (the iOS Simulator cannot scan physical NFC tags), select it as the run destination, then Build and Run.
5. Accept the NFC permission prompt and tap **Scan NFC Tag**.

## Current implementation

- Uses Apple's Core NFC `NFCTagReaderSession` to detect ISO 14443/MIFARE, ISO 15693 and FeliCa tags where supported by the device and iOS.
- Shows the tag technology and identifier only when the tag exposes one.
- Checks NDEF support, read-only/read-write status and capacity, and reports whether NDEF messages are present.
- Uses a dark SwiftUI interface and in-memory scan history.

## Important limitations

- GitHub Pages hosts the web preview only. It cannot run Core NFC or install an iOS app.
- This source code is not an App Store/TestFlight build. It must be signed and built with Xcode on macOS before it can be installed on an iPhone.
- Core NFC does not support every RFID/NFC technology. In particular, 125 kHz proximity cards are not NFC and cannot be read by the iPhone.
- Secure office, hotel and door credentials may use cryptographic authentication or proprietary protocols. This app is an authorized tag inspector; it does not extract keys, clone credentials, emulate access cards, or bypass access controls.
- UID availability and NDEF support depend on the card technology and its configuration. A detected card may expose little or no readable data.

## Project layout

- `FZNFCStudio.xcodeproj` — Xcode project
- `FZNFCStudio/` — SwiftUI app, Core NFC manager, Info.plist and NFC entitlement
- `index.html` — existing GitHub Pages web preview
