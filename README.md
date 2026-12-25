# FZ NFC Studio

Mobile-first dashboard for planning compatible NFC tag workflows.

## Current status
- Phase 1: static web dashboard preview.
- Reader, analyzer, NDEF writer and authorized-capabilities panels are interface previews only.
- This website does not access iPhone NFC hardware and does not scan or write physical tags.

## Planned native iOS implementation
A native Swift app using Apple's Core NFC framework is required for real NFC operations:
- Read compatible NDEF tags.
- Display supported tag information exposed by iOS.
- Write NDEF records to compatible writable tags and verify writes.
- Keep scan history locally on device.

## Platform limits
A normal iOS app cannot clone arbitrary access cards, extract protected credentials, copy arbitrary UIDs, or emulate every NFC card. Only eligible Apple-supported and authorized workflows can be implemented.

## Deploy dashboard with GitHub Pages
1. Open repository **Settings → Pages**.
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Select branch **main** and folder **/(root)**, then Save.
4. Wait for GitHub Pages to publish the site. The URL appears in Settings → Pages.

## Development note
The native iOS app must be built and signed with Xcode on a Mac or a suitable cloud Mac build environment. GitHub Codespaces on iPad can edit source but cannot directly build an iOS app with Xcode.
