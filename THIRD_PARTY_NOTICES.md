# Third-party notices

WERO SIGN uses an original SwiftUI interface and is intended to integrate the signing engine as a separate native component.

## zsign

- Project: https://github.com/zhlynn/zsign
- License: MIT
- Upstream revision selected for evaluation: 9299685bab7ef99827e06e5dfda93af747386590
- Copyright: zhlynn, 2026

The MIT license permits use, modification and redistribution provided the copyright and permission notice are included with copies or substantial portions. The upstream license text is available at https://github.com/zhlynn/zsign/blob/9299685bab7ef99827e06e5dfda93af747386590/LICENSE.

## OpenSSL

The planned iOS crypto dependency is OpenSSL 3.5.9, distributed under the Apache License 2.0. The pinned source archive and SHA-256 are documented in the upstream ForgeSign dependency lock used for technical reference:
https://github.com/Mesutcydev/ForgeSign-iOS/blob/main/scripts/dependencies/lock.json

OpenSSL's license text: https://www.openssl.org/source/license.html

## Important scope note

This notice records the intended engine dependencies; it does not claim that either dependency has already been vendored or linked into the WERO SIGN app. The native engine integration and its device-side signing tests remain outstanding. No ForgeSign SwiftUI screens or app workflow are included as WERO SIGN source.
