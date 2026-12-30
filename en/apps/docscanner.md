# DocScanner — Offline PDF Scan

> 100% offline on-device AI document scanner uniting 10 local CoreML models for page flattening, shadow & handwriting removal, 50-language OCR, and DOCX/XLSX/LaTeX export

- Language: en (Alternate: https://bitsbyteslab.com/apps/docscanner.md)
- Canonical URL: https://bitsbyteslab.com/en/apps/docscanner/
- App Store: https://apps.apple.com/us/app/docscanner/id6846714280
- Platform: iOS | Version: v1.0 | Bundle ID: com.curry.tang.DocScanner
- Core Stack: Swift 6 · 10 CoreML ANE/GPU Models · Metal · GRDB WAL · CJK FTS5

---

## Overview & Capabilities

DocScanner turns your iPhone into a fast, crisp, 100% offline document scanner and document intelligence studio. No account, no internet required, and zero cloud uploads—real-time border detection, perspective straightening, curved book flattening, deep shadow removal, exam handwriting erasure, screen moire removal, 2x print super-resolution, 50-language offline OCR, layout analysis, tables to Excel (.xlsx), math equations to LaTeX, and layout-preserving Word (.docx) export all run locally on-device. Pixel-true redaction is free forever—permanently baking pixels, stripping EXIF/GPS metadata, and scrubbing covered OCR text—paired with an all-in-one PDF toolbox (watermark-free searchable PDFs, merge/split, compression, password encryption, anti-theft watermarks, handwritten e-signatures, and long image stitching). Core scanning, filters, single-page OCR, redaction, 1:1 A4 ID layouts, and watermark-free PDFs are free forever with 10 complimentary Pro uses included; DocScanner Pro offers an Annual Subscription (with a 7-day free trial) or a one-time Lifetime purchase, both supporting Apple Family Sharing.

- Centralized MLResourceCoordinator (2-slot LRU cap + memory-pressure eviction) orchestrates 10 on-device CoreML models across Apple Neural Engine and Metal GPU
- Full-stack paper restoration: ArbDR curved page unwarping, DocShadow/GCDRNet shadow removal, DocUnfold handwriting erasure, Freqformer demoire, LaMa smart erase & PiperSR 2x print upscaling
- Structured offline document understanding: 50-language PP-OCRv6, 25-class PP-DocLayoutV4 reading-order analysis, and PP-FormulaNet LaTeX recognition exporting real .docx & .xlsx files
- Pixel-true redaction & local-first privacy: GRDB SQLite WAL + embedded cjkfts5 search, Keychain privacy lock, and destructive redaction that strips EXIF/GPS and scrubs hidden OCR text

## Architecture Spec · Technical Profile

- **On-Device CoreML Fleet**: 10 Local Models (ArbDR · DocShadow · DocUnfold · Freqformer · PP-OCRv6 · LaMa · PiperSR · PP-DocLayoutV4 · PP-FormulaNet)
- **Storage & Search**: GRDB SQLite WAL + Embedded cjkfts5 Tokenizer + Disk-Streaming Asset Store
- **Privacy & Export**: Pixel-Baked Redaction (EXIF/OCR Scrub) · Searchable PDF · DOCX · XLSX · LaTeX · StoreKit 2

## Frequently Asked Questions

### Does DocScanner require an account or upload my scanned documents to the cloud?

No. DocScanner requires no sign-up and never uploads your scans or documents to any server. All 10 CoreML models, Metal shaders, 50-language OCR, layout/formula recognition, and PDF/Word/Excel exports execute 100% offline on your iPhone, with all files stored strictly inside your local app sandbox.

### What is free forever vs. DocScanner Pro? How do the subscription and Lifetime unlock work?

Core scanning, filters, single-page offline OCR, pixel-true redaction, 1:1 A4 ID layouts, watermark-free searchable PDF export, and lossless PDF merge/extract are free forever, plus every free user receives 10 complimentary Pro uses. DocScanner Pro via StoreKit 2 is available as an Annual Subscription (with a 7-day free trial for eligible new subscribers) or a one-time Lifetime purchase—both support Apple Family Sharing, and subscriptions can be canceled anytime in Settings > Apple Account > Subscriptions.

### What makes DocScanner’s redaction and Smart Erase "pixel-true"?

Many PDF tools merely place a removable black overlay on top of underlying pixels and text. When you save a redaction or LaMa Smart Erase in DocScanner, pixels are destructively rebaked, EXIF and GPS metadata are stripped, and any covered OCR lines and barcodes are permanently scrubbed so hidden text never leaks into searchable PDF layers or local full-text search.

### How does DocScanner run 10 CoreML models smoothly without exhausting iPhone memory?

All 10 CoreML engines are governed by MLResourceCoordinator, enforcing a strict 2-slot LRU residency cap, available-memory thresholds, system memory-pressure eviction, and background trimming. Multi-page batch OCR, filtering, PDF export, and long-image stitching stream pages directly from disk inside per-page autoreleasepools.

## Privacy Policy

- Effective Date: 2026-12-14
- Standalone URL: https://bitsbyteslab.com/en/apps/docscanner/privacy/

DocScanner is engineered on a strict 100% On-Device Offline Processing, Zero Data Collection, Zero Cloud Upload, and Zero Third-Party Tracking architecture. All scanned documents, OCR indices, and handwritten signatures remain strictly in your iPhone’s local app sandbox.

### 1. 100% Offline On-Device Processing & Zero Data Collection

DocScanner requires no account, contains zero third-party advertising, analytics, crash-reporting, or behavioral tracking SDKs, and does not collect, store, transmit, sell, or share any personal information, scanned documents, usage telemetry, or device identifiers. Every scan enhancement, curved unwarp, shadow/handwriting/moire removal, smart erase, OCR/layout/formula recognition, barcode scan, and PDF/Word/Excel export executes entirely offline on your device.

### 2. On-Demand Camera, Photos & Contacts Permissions

System permissions are requested only when you actively invoke a feature: Camera (NSCameraUsageDescription) for live document edge detection and capture; Photo Library read/write (NSPhotoLibraryUsageDescription / NSPhotoLibraryAddUsageDescription) for importing existing photos or saving scans to Photos; and Contacts (NSContactsUsageDescription) solely when you choose to save a scanned business card to Contacts. You may revoke any permission at any time in iOS Settings.

### 3. Local Sandbox Storage & Keychain Privacy Lock

Original and enhanced page images, handwritten signatures, the SQLite database, and the cjkfts5 full-text search index are stored exclusively inside your local iOS app sandbox protected by Complete Until First User Authentication file protection. If you enable the unified Privacy Lock, your passcode is stored encrypted/hashed solely in the iOS Keychain. Because DocScanner offers no cloud sync, uninstalling the app permanently removes all local app data.

### 4. Pixel-True Redaction & Metadata / OCR Scrubbing

When you apply Redaction (solid black, solid white, or mosaic) or Smart Erase and save a page, DocScanner destructively rebakes pixels, strips EXIF and GPS location metadata, and permanently scrubs overlapping OCR text lines and barcode records so covered information never leaks into exported searchable PDFs or local search results.

### 5. In-App Purchases & Apple Billing

When you subscribe to, trial, purchase, or restore DocScanner Pro (Annual Subscription or Lifetime) via native StoreKit 2, payment processing, entitlement verification, and Apple Family Sharing are handled exclusively by the Apple App Store. The developer never receives your Apple Account credentials, payment method, or billing address.

### 6. Policy Updates & Contact

If this Privacy Policy is updated in the future, the revised version and effective date will be published on this page and inside the app under Settings → Privacy Policy. For any privacy inquiries, contact twn39@163.com or GitHub (@twn39).

## Terms of Use

- Effective Date: 2026-12-14
- Standalone URL: https://bitsbyteslab.com/en/apps/docscanner/terms/

By downloading, installing, or using DocScanner, you agree to these Terms of Use together with the Apple Standard Licensed Application End User License Agreement (Standard EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/).

### 1. License & Permitted Use

DocScanner is licensed, not sold, to you for lawful personal, academic, or business document scanning and editing on supported iOS devices under the Apple Standard Licensed Application End User License Agreement (Standard EULA, https://www.apple.com/legal/internet-services/itunes/dev/stdeula/). You may not reverse-engineer, redistribute, or misrepresent the application, its bundled models, or its trademarks without prior written permission.

### 2. Free Tier, Auto-Renewing Annual Pro Subscription & Lifetime Purchase

Core scanning, filters, single-page offline OCR, pixel-true redaction, 1:1 A4 ID layouts, watermark-free searchable PDF export, and lossless PDF merge/extract are free forever, and free users receive 10 complimentary Pro uses. DocScanner Pro offers two StoreKit 2 purchase options: (a) Annual Pro Auto-Renewing Subscription (with a 7-day free trial for eligible new subscribers): payment is charged to your Apple ID at confirmation of purchase or at the end of the free trial, and any unused portion of a free trial is forfeited when you purchase a subscription; the subscription automatically renews at the applicable price within 24 hours prior to the end of the current period unless canceled at least 24 hours before renewal in iOS Settings > Apple Account > Subscriptions; (b) Lifetime Pro: a one-time non-consumable purchase with permanent access and no auto-renewal. Both options support purchase restoration and Apple Family Sharing. All payments, renewals, and refunds are managed exclusively by the Apple App Store.

### 3. User Content & Legal Responsibility

You bear sole responsibility for all documents scanned, edited, redacted, signed, exported, or shared with DocScanner. You agree to comply with all applicable copyright, confidentiality, personal data protection, and identification-document laws in your jurisdiction and not to use the app for forgery or unlawful purposes.

### 4. Verification of On-Device AI Recognition Results

Text recognition (OCR), layout reconstruction, table-to-Excel conversion, math-to-LaTeX recognition, barcode decoding, business card parsing, and receipt extraction are performed automatically by on-device models and may be affected by lighting, paper folds, blur, or complex layouts. Always verify recognized output manually before relying on it for legal, financial, contractual, or official use.

### 5. Local Data Backup, No Warranty & Limitation of Liability

DocScanner is provided "as is" without warranties of any kind and intentionally omits cloud synchronization to preserve privacy. You are responsible for regularly exporting and backing up important documents. To the maximum extent permitted by applicable law, the developer shall not be liable for unrecoverable local data due to device loss, damage, system cleanup, app deletion, or a forgotten privacy passcode, nor for any indirect, incidental, or consequential damages.

### 6. Open-Source Attributions, Intellectual Property & Contact

DocScanner incorporates on-device open-source models and libraries, including ModelPiper PiperSR licensed under CC BY 4.0; all third-party rights remain with their respective authors. All DocScanner application code, visual assets, icons, and documentation are Copyright © 2026 Weinan Tang (bitsbyteslab). All rights reserved. Apple, iPhone, iOS, Core ML, Metal, and App Store are trademarks of Apple Inc. For support or legal inquiries, contact twn39@163.com.

## Support & Privacy · App Store Compliance

For troubleshooting, feature requests, or privacy inquiries, please reach out via the developer GitHub profile or consult the official App Privacy label on the Apple App Store product page.
- Support Email: twn39@163.com
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/us/app/docscanner/id6846714280
