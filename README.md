# WERO EXEC

WERO EXEC is an iOS Luau editor and standalone learning workspace.

## Features in the starter build

- SwiftUI dark interface branded as WERO EXEC
- Home dashboard, editor, script library, console and settings
- Local script editing and favorites
- iOS 17+ target
- GitHub Actions workflow to build an unsigned IPA for signing with KSign

## Build an IPA

1. Open the **Actions** tab in this repository.
2. Select **Build WERO EXEC IPA**.
3. Press **Run workflow** and confirm.
4. When the run finishes, open it and download the `WERO-EXEC-unsigned-ipa` artifact.
5. Extract the IPA artifact and sign the IPA using your own certificate in KSign.

The workflow does not need certificate passwords, private keys, provisioning profiles or Team IDs.

## Scope and safety

This is a standalone editor and Luau learning workspace. It does not inject code into Roblox, alter the Roblox app, bypass anti-cheat or provide anti-ban protection. Use Roblox Studio and supported APIs to develop and test Roblox experiences.

## Project

- Xcode project: `WEROExec.xcodeproj`
- App sources: `WEROExecApp/`
