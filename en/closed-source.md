# Closed-Source Apps · App Store — bitsbyteslab

> Native iOS and macOS applications shipped on the Apple App Store. While source code is proprietary, their GPU pipelines, C++ interop, and local-first architectures are documented openly in our essays.

- Language: en (Alternate: https://bitsbyteslab.com/closed-source.md)
- Canonical URL: https://bitsbyteslab.com/en/closed-source/

---

## PhotoCleaner — Swipe & Slim (v1.0 · iOS)

- Product Page: https://bitsbyteslab.com/en/apps/photocleaner/ (Markdown: https://bitsbyteslab.com/en/apps/photocleaner.md)
- App Store: https://apps.apple.com/us/app/photocleaner/id6849510458
- Bundle ID: com.curry.tang.PhotoCleaner
- Core Stack: Swift 6 · SwiftUI · SwiftData (@ModelActor) · PhotoKit · Vision · AVFoundation
- Summary: 100% offline native iOS photo organizer & storage slimmer: month-by-month swipe triage, 4K video & Live Photo compression, and on-device duplicate & blurry photo cleanup — PhotoCleaner helps you declutter thousands of photos and reclaim gigabytes of iPhone storage completely offline—with no account, no ads, and zero cloud uploads. Break down an overwhelming camera roll month by month, swipe left to trash or right to keep with one hand, and file photos into albums in a single tap. Shrink massive 4K videos in crisp HD while preserving original capture dates, convert Live Photos into lightweight stills, compare similar bursts side by side, and catch blurry shots and temporary receipts locally on-device. Every deletion goes through a Safe Trash staging queue with instant Undo, Favorites double-protection, and Apple Photos’ 30-day Recently Deleted safety net, plus optional EXIF/GPS metadata scrubbing when sharing. Localized in 12 languages; core monthly swipe cleanup, album filing, Safe Trash, and starter monthly slimming/scan quotas are free, while PhotoCleaner Pro via StoreKit 2 offers Yearly (3-day free trial), Monthly, and one-time Lifetime unlocks.
- Highlights:
  * Bite-sized monthly progress & fluid swipe workspace: track unorganized photos by month, swipe left/right with one hand, file straight into albums, undo instantly, and resume right where you left off
  * Reclaim gigabytes without deleting memories: rank heaviest 4K videos and screen recordings by size, compress in HD via AVFoundation with original dates intact, and slim Live Photos to crisp stills
  * 100% on-device Vision detection: group similar shots for side-by-side comparison and spot blurry photos, receipts, and temporary screenshots locally with zero cloud transmission
  * Triple safety net & privacy first: stage deletions in Safe Trash, protect Favorites with extra confirmation, rely on Apple Photos’ 30-day Recently Deleted window, and strip GPS/EXIF on share
- Public Architecture Essays (.md): [iOS 18 Vision Aesthetics Scoring in Practice: Why You Cannot Trust isUtility Alone and How to Build a Two-Stage On-Device Classifier](https://bitsbyteslab.com/en/blog/vision-image-aesthetics-two-stage-classification.md)

## DocScanner — Offline PDF Scan (v1.0 · iOS)

- Product Page: https://bitsbyteslab.com/en/apps/docscanner/ (Markdown: https://bitsbyteslab.com/en/apps/docscanner.md)
- App Store: https://apps.apple.com/us/app/docscanner/id6846714280
- Bundle ID: com.curry.tang.DocScanner
- Core Stack: Swift 6 · 10 CoreML ANE/GPU Models · Metal · GRDB WAL · CJK FTS5
- Summary: 100% offline on-device AI document scanner uniting 10 local CoreML models for page flattening, shadow & handwriting removal, 50-language OCR, and DOCX/XLSX/LaTeX export — DocScanner turns your iPhone into a fast, crisp, 100% offline document scanner and document intelligence studio. No account, no internet required, and zero cloud uploads—real-time border detection, perspective straightening, curved book flattening, deep shadow removal, exam handwriting erasure, screen moire removal, 2x print super-resolution, 50-language offline OCR, layout analysis, tables to Excel (.xlsx), math equations to LaTeX, and layout-preserving Word (.docx) export all run locally on-device. Pixel-true redaction is free forever—permanently baking pixels, stripping EXIF/GPS metadata, and scrubbing covered OCR text—paired with an all-in-one PDF toolbox (watermark-free searchable PDFs, merge/split, compression, password encryption, anti-theft watermarks, handwritten e-signatures, and long image stitching). Core scanning, filters, single-page OCR, redaction, 1:1 A4 ID layouts, and watermark-free PDFs are free forever with 10 complimentary Pro uses included; DocScanner Pro offers an Annual Subscription (with a 7-day free trial) or a one-time Lifetime purchase, both supporting Apple Family Sharing.
- Highlights:
  * Centralized MLResourceCoordinator (2-slot LRU cap + memory-pressure eviction) orchestrates 10 on-device CoreML models across Apple Neural Engine and Metal GPU
  * Full-stack paper restoration: ArbDR curved page unwarping, DocShadow/GCDRNet shadow removal, DocUnfold handwriting erasure, Freqformer demoire, LaMa smart erase & PiperSR 2x print upscaling
  * Structured offline document understanding: 50-language PP-OCRv6, 25-class PP-DocLayoutV4 reading-order analysis, and PP-FormulaNet LaTeX recognition exporting real .docx & .xlsx files
  * Pixel-true redaction & local-first privacy: GRDB SQLite WAL + embedded cjkfts5 search, Keychain privacy lock, and destructive redaction that strips EXIF/GPS and scrubs hidden OCR text

## CoreHUD — Mac System Monitor (v1.0 · macOS)

- Product Page: https://bitsbyteslab.com/en/apps/corehud/ (Markdown: https://bitsbyteslab.com/en/apps/corehud.md)
- App Store: https://apps.apple.com/us/app/corehud/id6842302319?mt=12
- Bundle ID: com.curry.tang.CoreHUD
- Core Stack: Swift 6 · Rust C FFI · AppKit NSPanel · Metal 3 · StoreKit 2
- Summary: Ultra-lightweight macOS floating desktop & menu bar hardware monitor powered by Swift 6 and a zero-allocation Rust telemetry core — A native real-time hardware monitor built for macOS 15+ and Apple Silicon. CoreHUD pairs a zero-allocation Rust telemetry engine bridged over C FFI (sampling public sysctl, Mach, IOKit, and Metal 3 APIs) with non-intrusive floating AppKit NSPanel cards and a live menu bar HUD—tracking per-core P-Core/E-Core CPU load, Metal 3 GPU utilization with Renderer/Tiler stages and unified VRAM, memory pressure and swap, live network throughput, and APFS multi-volume disk I/O. Strictly Mac App Store sandboxed with zero helper daemons, zero network entitlements, and zero process scanning. The Overview HUD, live menu bar monitor, Bright Sky & Deep Slate themes, and custom refresh rates are free forever; CoreHUD Pro is a one-time Lifetime unlock via StoreKit 2 (Family Sharing supported, no subscriptions) that adds 5 dedicated hardware detail panels, Mini HUD compact mode, and magnetic panel snapping.
- Highlights:
  * Zero-allocation Rust telemetry engine (crates/corehud_core) bridged to Swift 6 via C FFI with in-place diff updates
  * Native Metal 3 GPU telemetry & single-pass Metal Canvas charts for per-core P-Core/E-Core CPU, Renderer/Tiler, and unified VRAM
  * Modular floating AppKit NSPanel architecture: 5 detachable hardware cards, edge-dockable Mini HUD, and magnetic snapping
  * 100% Mac App Store Sandbox compliant: fully offline, zero third-party SDKs, zero process scanning, 8 languages & dual themes

## Espresso — True Color Film Cam (v1.7.18 · iOS)

- Product Page: https://bitsbyteslab.com/en/apps/espresso/ (Markdown: https://bitsbyteslab.com/en/apps/espresso.md)
- App Store: https://apps.apple.com/us/app/espresso-true-color-film-cam/id6802915035
- Bundle ID: com.curry.tang.espresso
- Core Stack: Swift 6 · Metal 3D LUT · Bayer RAW · CoreML ANE
- Summary: Real-time Metal 3D LUT film-simulation camera with scene-referred Bayer RAW development — Brings color-accurate film science (Bradford/CAT16 chromatic adaptation, halation, bloom, organic grain, and spline tone curves) to both a 60fps Metal live viewfinder and full-resolution Metal compute photo processing.
- Highlights:
  * Dual GPU architecture: MTKView live render pass + actor-isolated Metal compute darkroom pipeline
  * Headless EspressoCore color-science engine with scene-referred Bayer CFA & Apple ProRAW strategies
  * CoreML ANE PiperSR-2x neural super-resolution, iOS Camera Control widget & EXIF border typography
- Public Architecture Essays (.md): [Cross-Camera Metamerism: Quantitative Colorimetric & Visual Analysis](https://bitsbyteslab.com/en/blog/cross-camera-metamerism-analysis.md), [Film Bloom Optical Diffusion Architecture: Mie Scattering, Metal Pyramids & Pre-LUT EDR Pipelines](https://bitsbyteslab.com/en/blog/film-bloom-optical-diffusion-architecture.md), [Calibrating Apple ProRAW for Film Simulation: Breaking Smart HDR Double Compression & EV100 Three-Tier Scheduling](https://bitsbyteslab.com/en/blog/proraw-film-tone-calibration.md)

## Fangcun — Stamp Camera (v1.1.0 · iOS)

- Product Page: https://bitsbyteslab.com/en/apps/fangcun/ (Markdown: https://bitsbyteslab.com/en/apps/fangcun.md)
- App Store: https://apps.apple.com/us/app/fangcun-stamp-camera/id6795181081
- Bundle ID: com.curry.tang.fangcun
- Core Stack: Swift 6 · GRDB WAL · CJK FTS5 · CKSyncEngine
- Summary: Vintage stamp camera combining procedural perforation geometry, CJK FTS5 & CloudKit sync — Turns everyday captures into collectible postage stamps using non-destructive normalized crop coordinates, procedural UIBezierPath perforations, viewport-clustered GPS maps, and tactile stamp albums.
- Highlights:
  * Three-phase Saga capture pipeline over GRDB 7 SQLite WAL guarantees crash-safe photo persistence
  * Embedded custom cjkfts5 SQLite tokenizer + keyset pagination for instant CJK full-text search
  * CloudKit CKSyncEngine tombstone LWW multi-device sync paired with lock-free App Group WidgetKit snapshots

## Cappuccino — Smart Screen & AI (v1.3.0 · macOS)

- Product Page: https://bitsbyteslab.com/en/apps/cappuccino/ (Markdown: https://bitsbyteslab.com/en/apps/cappuccino.md)
- App Store: https://apps.apple.com/us/app/cappuccino-smart-screen-ai/id6792465311?mt=12
- Bundle ID: com.curry.tang.Cappuccino
- Core Stack: AppKit · ScreenCaptureKit · Vision OCR & AI
- Summary: Menu-bar macOS capture, scroll-stitching, OCR & AI suite built in pure programmatic AppKit — Engineered from scratch in 100% programmatic AppKit (zero Storyboards/XIBs) under complete Swift 6 strict concurrency checking—unifying Retina capture, scrolling screenshot merge, vector markup, Vision OCR, and AI translation.
- Highlights:
  * Complete actor-isolated pipeline with deterministic autoreleasepool scoping for minimal menu-bar RSS
  * High-DPI ScreenCaptureKit window/region capture paired with seamless scrolling image stitching
  * On-device Apple Vision OCR, AI visual translation, floating pin windows & universal macOS binary
- Public Architecture Essays (.md): [Migrating PP-OCRv6 from ONNX Runtime to Apple Core ML: Graph Rewrites, Parity Audit, and Counterintuitive Tuning](https://bitsbyteslab.com/en/blog/ppocrv6-coreml-migration.md)

## SymMath — Symbolic Calculator (v1.2.3 · iOS & macOS)

- Product Page: https://bitsbyteslab.com/en/apps/symmath/ (Markdown: https://bitsbyteslab.com/en/apps/symmath.md)
- App Store: https://apps.apple.com/us/app/symmath-symbolic-calculator/id6765642699
- Bundle ID: com.curry.tang.SymMath
- Core Stack: Swift/C++ Interop · SymEngine · SwiftTexMath
- Summary: Native Apple Computer Algebra System powered by Swift-C++ interop, SymEngine & LaTeX typesetting — Brings exact symbolic computation to iOS and macOS via SymEngineKit—solving exact polynomial roots, partial derivatives (∂/∂x), algebraic expansions, and interactive function plots rendered in true Latin Modern LaTeX.
- Highlights:
  * Uses native Swift C++ interoperability (.interoperabilityMode(.Cxx)) over the C++ symengine CAS core
  * Publication-grade live LaTeX rendering via SwiftTexMath paired with a custom mathematical ribbon keyboard
  * Interactive auto-scaling function curve plotter powered by Swift Charts plus snapshot-tested UI stability
