# IPA Finder (iPhone): local HTTPS prototype

Test build from the MIT-licensed [ipatool-rs v0.4.0](https://github.com/Kosthi/ipatool-rs/tree/v0.4.0). The patch is applied to source pinned by SHA-256. No Apple account or signing secret is required for the build.

- Sign-in and 2FA take place on the device; no external app server is added.
- The Apple password and session are only saved in the device Keychain if available, otherwise kept in memory. The one-time 2FA code is never saved. HTTP cookies are not saved to file on iOS. Sign in again as needed.
- Search accepts app name, bundle ID or numeric App Store ID. Add free games or apps to the signed-in account; paid titles open the official App Store for personal confirmation. Designed to export the account-authorized download to Files; it does not remove FairPlay DRM and does not install a certificate or start an OTA server through the UI.
- Ad-hoc-signed IPA requires a compatible sideloader or LiveContainer. Real sign-in and installation must be checked on the actual iPhone, not with a CI account.

The GitHub Actions workflow publishes a downloadable build artifact for this public source repository; it does not create a release.

## IPA Finder update

- Search accepts a numeric App Store ID, id-prefixed value, or official Apple link. On iPhone and iPad, if the public listing and purchase history do not resolve it, Finder checks the exact ID directly with Apple using the signed-in account’s redownload access, without buying or downloading an IPA during search. A purchase-history entry does not guarantee Apple still offers the file. The ordinary Apple download and authorization checks still apply; account history is not exported or saved to disk.
- **Downloads → My IPA** selects a local IPA for the iOS share sheet. It does not sign it or install it system-wide. A suitably signed build for your registered device can be installed from a Mac using [Apple Device Hub or Apple Configurator](https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices). LiveContainer can import compatible packages separately.
- **Account → Apple Signing Components** checks the local cache without a network request and can manually fetch or restore the pinned set from Apple’s HTTPS servers. The proprietary components are not distributed with the IPA or repository. A newer pinned set requires a new IPA Finder build.

This app is not affiliated with Apple. [Upstream ipatool-rs license and source](https://github.com/Kosthi/ipatool-rs/tree/v0.4.0) · [Unicorn corresponding source](https://github.com/unicorn-engine/unicorn/tree/2.1.4).

**OTA for already signed IPAs:** in **Downloads → My IPA → OTA**, paste your trusted HTTPS installation manifest or an `itms-services` link, check the manifest, then choose **Install via iOS** or **Share install link**. Our check previews the manifest only, not the signature. iOS checks the IPA's original signature and device provisioning during installation. The IPA and manifest need to be on a trusted HTTPS host; the Finder does not upload, sign, repackage, or publish them. Only share installation URLs with intended recipients.

### Experimental one-tap loopback OTA
In Downloads, the Local HTTPS setup accepts the dedicated hostname, PEM leaf chain and leaf private key from Files. This feature is disabled until configuration succeeds. Use a dedicated domain name you control, with only IPv4 127.0.0.1 on the iPhone, and a public TLS leaf for that hostname only. Do not share the private key, upload someone’s IPA or install a new root CA. The certificate's hostname, expiry, chain and key must pass validation, and iOS must trust the connection too.

After setup, **Install Locally** next to a downloaded IPA starts a short-lived HTTPS listener bound only to 127.0.0.1, offers the original bytes to the native iOS installer, and requires iOS confirmation. Sending the file is not proof of an installation; iOS still checks licensing, signing and provisioning. No package is uploaded, no DRM removed and no profiles installed. Real iPhone installation in LiveContainer or iOS 27 has not been verified. The stable main branch is unchanged.
