# Cappuccino — Smart Screen & AI

> Menu-bar macOS capture, scroll-stitching, OCR & AI suite built in pure programmatic AppKit

- Language: en (Alternate: https://bitsbyteslab.com/apps/cappuccino.md)
- Canonical URL: https://bitsbyteslab.com/en/apps/cappuccino/
- App Store: https://apps.apple.com/us/app/cappuccino-smart-screen-ai/id6792465311?mt=12
- Platform: macOS | Version: v1.3.0 | Bundle ID: com.curry.tang.Cappuccino
- Core Stack: AppKit · ScreenCaptureKit · Vision OCR & AI
- Homebrew Cask: `brew install --cask twn39/apps/cappuccino`

---

## Overview & Capabilities

Engineered from scratch in 100% programmatic AppKit (zero Storyboards/XIBs) under complete Swift 6 strict concurrency checking—unifying Retina capture, scrolling screenshot merge, vector markup, Vision OCR, and AI translation.

- Complete actor-isolated pipeline with deterministic autoreleasepool scoping for minimal menu-bar RSS
- High-DPI ScreenCaptureKit window/region capture paired with seamless scrolling image stitching
- On-device Apple Vision OCR, AI visual translation, floating pin windows & universal macOS binary

## Architecture Spec · Technical Profile

- **Desktop Architecture**: Pure Programmatic AppKit (Zero Storyboard/XIB)
- **Concurrency Model**: SWIFT_STRICT_CONCURRENCY = complete (Actor-Isolated)
- **Capture & Vision**: ScreenCaptureKit + Scroll Merge + Vision OCR / AI

## Public Architecture Essays

- [Migrating PP-OCRv6 from ONNX Runtime to Apple Core ML: Graph Rewrites, Parity Audit, and Counterintuitive Tuning](https://bitsbyteslab.com/en/blog/ppocrv6-coreml-migration.md): Engineering postmortem on migrating Cappuccino's local PP-OCRv6 OCR pipeline from ONNX Runtime to native Core ML on macOS: fixing SAME_UPPER padding overflow and frozen SVTR widths, halving footprint to 14.8 MB with FP16, and benchmarking RangeDim + .cpuAndGPU against EnumeratedShapes + .all.

## Frequently Asked Questions

### What macOS versions and install methods does Cappuccino support?

Cappuccino targets macOS 15+ as a universal binary via the Mac App Store or Homebrew Cask (brew install --cask twn39/apps/cappuccino).

### How are capture, scroll-stitching, and OCR implemented?

Built in 100% programmatic AppKit under complete Swift 6 strict concurrency checking, combining ScreenCaptureKit capture, adaptive scrolling stitch, and on-device Apple Vision OCR.

## Support & Privacy · App Store Compliance

For troubleshooting, feature requests, or privacy inquiries, please reach out via the developer GitHub profile or consult the official App Privacy label on the Apple App Store product page.
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/us/app/cappuccino-smart-screen-ai/id6792465311?mt=12
