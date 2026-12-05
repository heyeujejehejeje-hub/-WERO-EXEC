# WERO SIGN native signing engine

WERO pins the ForgeSign native signing implementation as a Git submodule:

- Upstream: https://github.com/Mesutcydev/ForgeSign-iOS
- Pinned revision: a2d3913d4a22e85051956dbbe1904436a42d3478
- Native bridge: Engine/ForgeSign/Bridge/ForgeSignBridge.h
- zsign implementation: Engine/ForgeSign/Bridge/zsign_wrapper.cpp and Engine/ForgeSign/vendor/zsign
- Dependency preparation: Engine/ForgeSign/scripts/prepare_dependencies.py

The upstream bridge exposes IPA signing, P12 inspection, profile validation, IPA inspection and post-sign verification APIs. Its build requires the pinned OpenSSL/AltSign dependency preparation and XcodeGen project generation.

IMPORTANT: pinning the source is not the same as linking the engine into WEROExec. WERO's hand-authored Xcode project must add the C++ sources, bridging header, generated OpenSSL/AltSign frameworks and linker settings before the in-app Firmar action can be enabled. The UI remains honest and disabled until that integration is compiled and tested. Never commit a P12, provisioning profile, certificate password, or signing identity.
