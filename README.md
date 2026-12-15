# IPA Finder (iPhone)
   
Private test build from the MIT-licensed [ipatool-rs v0.4.0](https://github.com/Kosthi/ipatool-rs/tree/v0.4.0). The patch is applied to source pinned by SHA-256. No Apple account or signing secret is required for the build.
   
- Sign-in and 2FA take place on the device; no external app server is added.
- The Apple password and 2FA code are not written to persistent storage. The Apple session is stored in the device Keychain if available, otherwise kept in memory. HTTP cookies are not saved to file on iOS. Sign in again as needed.
- Search accepts app name, bundle ID or numeric App Store ID. Designed to export the account-authorized download to Files; it does not remove FairPlay DRM and does not install a certificate or start an OTA server through the UI.
- Ad-hoc-signed IPA requires a compatible sideloader or LiveContainer. Real sign-in and installation must be checked on the actual iPhone, not with a CI account.
   
The GitHub workflow builds a private downloadable artifact, not a public release.
