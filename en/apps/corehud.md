# CoreHUD — Mac System Monitor

> Ultra-lightweight macOS floating desktop & menu bar hardware monitor powered by Swift 6 and a zero-allocation Rust telemetry core

- Language: en (Alternate: https://bitsbyteslab.com/apps/corehud.md)
- Canonical URL: https://bitsbyteslab.com/en/apps/corehud/
- App Store: https://apps.apple.com/us/app/corehud/id6842302319?mt=12
- Platform: macOS | Version: v1.0 | Bundle ID: com.curry.tang.CoreHUD
- Core Stack: Swift 6 · Rust C FFI · AppKit NSPanel · Metal 3 · StoreKit 2

---

## Overview & Capabilities

A native real-time hardware monitor built for macOS 15+ and Apple Silicon. CoreHUD pairs a zero-allocation Rust telemetry engine bridged over C FFI (sampling public sysctl, Mach, IOKit, and Metal 3 APIs) with non-intrusive floating AppKit NSPanel cards and a live menu bar HUD—tracking per-core P-Core/E-Core CPU load, Metal 3 GPU utilization with Renderer/Tiler stages and unified VRAM, memory pressure and swap, live network throughput, and APFS multi-volume disk I/O. Strictly Mac App Store sandboxed with zero helper daemons, zero network entitlements, and zero process scanning. The Overview HUD, live menu bar monitor, Bright Sky & Deep Slate themes, and custom refresh rates are free forever; CoreHUD Pro is a one-time Lifetime unlock via StoreKit 2 (Family Sharing supported, no subscriptions) that adds 5 dedicated hardware detail panels, Mini HUD compact mode, and magnetic panel snapping.

- Zero-allocation Rust telemetry engine (crates/corehud_core) bridged to Swift 6 via C FFI with in-place diff updates
- Native Metal 3 GPU telemetry & single-pass Metal Canvas charts for per-core P-Core/E-Core CPU, Renderer/Tiler, and unified VRAM
- Modular floating AppKit NSPanel architecture: 5 detachable hardware cards, edge-dockable Mini HUD, and magnetic snapping
- 100% Mac App Store Sandbox compliant: fully offline, zero third-party SDKs, zero process scanning, 8 languages & dual themes

## Architecture Spec · Technical Profile

- **Telemetry Core**: Zero-Allocation Rust Static Library via C FFI (sysctl · Mach · IOKit)
- **GPU & Rendering**: Metal 3 GPU + Renderer/Tiler + Unified VRAM · Single-Pass Metal Canvas
- **UI & Distribution**: Swift 6 · AppKit NSPanel + SwiftUI · Mac App Store Sandbox · StoreKit 2

## Frequently Asked Questions

### Which macOS versions and Macs does CoreHUD support? Does it require a background daemon?

CoreHUD natively targets macOS 15+, optimized for Apple Silicon and compatible with Intel Macs. It runs 100% inside the Mac App Store Sandbox using only public sysctl, Mach, IOKit, and Metal APIs—no external helper daemon, root privileges, or kernel extensions required.

### What is included for free vs. CoreHUD Pro? Is there a subscription?

There is no subscription. The Overview desktop HUD, live menu bar monitor, Bright Sky (light) and Deep Slate (dark) themes, custom refresh intervals (0.5s / 1s / 2s / 5s), and all 8 languages are free forever. CoreHUD Pro is a one-time Lifetime purchase via StoreKit 2 (with Family Sharing) that unlocks the 5 dedicated detail panels (CPU, GPU, Memory, Network, Disk), Mini HUD compact mode, and magnetic panel snapping.

### Why combine Rust and Swift 6, and how lightweight is the runtime footprint?

High-frequency hardware polling runs inside a zero-allocation Rust static library over C FFI, paired with in-place snapshot diffing in Swift 6 and single-pass Metal Canvas rendering to avoid per-tick heap allocations and redundant SwiftUI redraws—keeping CPU and energy impact minimal while docked on your desktop or menu bar.

### Does CoreHUD collect personal data or inspect other running applications?

No. CoreHUD has no network entitlements, includes zero third-party analytics or crash-reporting SDKs, and never scans or inspects other applications’ PIDs, memory, or user activity. Every metric is sampled in local memory and never leaves your Mac.

## Privacy Policy

- Effective Date: 2026-12-03
- Standalone URL: https://bitsbyteslab.com/en/apps/corehud/privacy/

CoreHUD is built on a strict Zero Data Collection, 100% local offline telemetry, and zero process-scanning architecture. The app runs entirely within the macOS App Sandbox without network permissions and never collects, stores, transmits, or shares personal data.

### 1. Zero Data Collection

CoreHUD does not collect, store, transmit, sell, or share any personal information, usage analytics, telemetry reports, crash logs, IP addresses, or device identifiers with the developer or any third party.

### 2. 100% Local & Offline Hardware Telemetry

All CPU, Metal 3 GPU, unified VRAM, memory pressure and swap, thermal state, disk I/O, and network throughput metrics are sampled strictly in memory on your Mac using public macOS APIs (sysctl, Mach, IOKit, and Metal) and never leave your device.

### 3. App Store Sandbox & Zero Process Scanning

CoreHUD operates strictly inside the macOS App Sandbox with no network client/server entitlements, no third-party analytics or advertising SDKs, and zero process-level scanning of other applications, windows, or user activity.

### 4. Local Preferences Only

Only your local display and layout preferences (appearance theme, interface language, refresh interval, panel visibility toggles, and window coordinates) are stored locally in macOS UserDefaults on your device. Removing the app or clearing its preferences deletes these settings.

### 5. In-App Purchases & Apple Billing

When you purchase or restore CoreHUD Pro (Lifetime) via native StoreKit 2, payment processing, receipt verification, and Family Sharing entitlements are handled exclusively by Apple App Store. The developer never receives your Apple Account details, payment credentials, or billing address.

### 6. Policy Updates & Contact

If this Privacy Policy is updated in the future, the revised version and effective date will be published on this page and inside the app under About → Privacy Policy. For privacy questions, contact twn39@163.com or GitHub (@twn39).

## Terms of Use

- Effective Date: 2026-12-03
- Standalone URL: https://bitsbyteslab.com/en/apps/corehud/terms/

By downloading, installing, or using CoreHUD, you agree to these Terms of Use together with the Apple Standard Licensed Application End User License Agreement (Standard EULA).

### 1. License & Permitted Use

CoreHUD is licensed, not sold, to you for lawful use on supported macOS devices under the Apple Standard Licensed Application End User License Agreement (Standard EULA). You may not reverse-engineer, redistribute, or misrepresent the application or its trademarks without prior written permission.

### 2. Free Tier & CoreHUD Pro Lifetime Unlock

CoreHUD provides the Overview HUD, live menu bar monitor, dual themes, refresh controls, and localization free of charge. CoreHUD Pro is an optional non-consumable one-time Lifetime in-app purchase (no recurring subscription) supporting purchase restoration across your Macs and Apple Family Sharing. All payments, refunds, and billing inquiries are governed by Apple App Store terms.

### 3. Hardware Telemetry Informational Disclaimer

CoreHUD displays real-time, system-wide hardware telemetry sampled via public macOS APIs (sysctl, Mach, IOKit, and Metal). Readings are provided for informational and diagnostic reference only and may vary across hardware architectures, macOS versions, and sandbox telemetry boundaries.

### 4. No Warranty & Limitation of Liability

CoreHUD is provided "as is" without warranties of any kind, express or implied, including merchantability, fitness for a particular purpose, or non-infringement. To the maximum extent permitted by applicable law, the developer shall not be liable for any direct, indirect, incidental, or consequential damages arising from your use of or inability to use the application.

### 5. Intellectual Property & Contact

All CoreHUD software code, visual assets, icons, and documentation are Copyright © 2026 Weinan Tang (bitsbyteslab). All rights reserved. Apple, macOS, Apple Silicon, Metal, and App Store are trademarks of Apple Inc. For support or legal inquiries, contact twn39@163.com.

## Support & Privacy · App Store Compliance

For troubleshooting, feature requests, or privacy inquiries, please reach out via the developer GitHub profile or consult the official App Privacy label on the Apple App Store product page.
- Support Email: twn39@163.com
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/us/app/corehud/id6842302319?mt=12
