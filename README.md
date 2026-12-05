# WERO SIGN

WERO SIGN is being rebuilt as an iOS IPA signing app with an original SwiftUI interface. The previous Luau editor interface is being replaced on this branch only; `main` remains untouched.

## Current branch status

- Original WERO SIGN navigation and visual identity.
- Import and private local staging for one IPA, one P12 certificate and one provisioning profile.
- Imported-file list and local cleanup.
- No certificate password is requested or stored by this UI foundation.
- **Signing is not enabled yet.** The native zsign/OpenSSL engine has not been ported into this repository, so this build must not be described as a working signer.

## Engine integration

The intended signing core is the independently licensed zsign C++ engine, with OpenSSL built for iOS and a narrow Objective-C++ bridge. The ForgeSign app UI and workflow are not copied. Before vendoring the engine, preserve zsign's MIT notice and OpenSSL's Apache-2.0 notices, pin upstream revisions and checksums, and run the upstream native fixture tests plus WERO-specific tests.

## Build

Open `WEROExec.xcodeproj` in Xcode and build the `WEROExec` scheme for an iOS device. The current GitHub workflow creates an unsigned IPA; it does not sign it.
