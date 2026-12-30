# PhotoCleaner — Swipe & Slim

> 100% offline native iOS photo organizer & storage slimmer: month-by-month swipe triage, 4K video & Live Photo compression, and on-device duplicate & blurry photo cleanup

- Language: en (Alternate: https://bitsbyteslab.com/apps/photocleaner.md)
- Canonical URL: https://bitsbyteslab.com/en/apps/photocleaner/
- App Store: https://apps.apple.com/us/app/photocleaner/id6849510458
- Platform: iOS | Version: v1.0 | Bundle ID: com.curry.tang.PhotoCleaner
- Core Stack: Swift 6 · SwiftUI · SwiftData (@ModelActor) · PhotoKit · Vision · AVFoundation

---

## Overview & Capabilities

PhotoCleaner helps you declutter thousands of photos and reclaim gigabytes of iPhone storage completely offline—with no account, no ads, and zero cloud uploads. Break down an overwhelming camera roll month by month, swipe left to trash or right to keep with one hand, and file photos into albums in a single tap. Shrink massive 4K videos in crisp HD while preserving original capture dates, convert Live Photos into lightweight stills, compare similar bursts side by side, and catch blurry shots and temporary receipts locally on-device. Every deletion goes through a Safe Trash staging queue with instant Undo, Favorites double-protection, and Apple Photos’ 30-day Recently Deleted safety net, plus optional EXIF/GPS metadata scrubbing when sharing. Localized in 12 languages; core monthly swipe cleanup, album filing, Safe Trash, and starter monthly slimming/scan quotas are free, while PhotoCleaner Pro via StoreKit 2 offers Yearly (3-day free trial), Monthly, and one-time Lifetime unlocks.

- Bite-sized monthly progress & fluid swipe workspace: track unorganized photos by month, swipe left/right with one hand, file straight into albums, undo instantly, and resume right where you left off
- Reclaim gigabytes without deleting memories: rank heaviest 4K videos and screen recordings by size, compress in HD via AVFoundation with original dates intact, and slim Live Photos to crisp stills
- 100% on-device Vision detection: group similar shots for side-by-side comparison and spot blurry photos, receipts, and temporary screenshots locally with zero cloud transmission
- Triple safety net & privacy first: stage deletions in Safe Trash, protect Favorites with extra confirmation, rely on Apple Photos’ 30-day Recently Deleted window, and strip GPS/EXIF on share

## Architecture Spec · Technical Profile

- **On-Device Cleanup & Slimming**: Vision FeaturePrint Similarity & Blur/Utility Scoring · AVFoundation 4K HEVC/H.264 Compression · Live Photo to Still
- **Concurrency & Persistence**: Swift 6 Approachable Concurrency · @ModelActor SwiftData Store · PHCachingImageManager Preheating
- **Privacy & Monetization**: 100% Offline · Zero Cloud · Safe Trash Staging (30-Day Recovery) · EXIF/GPS Share Scrub · StoreKit 2

## Public Architecture Essays

- [iOS 18 Vision Aesthetics Scoring in Practice: Why You Cannot Trust isUtility Alone and How to Build a Two-Stage On-Device Classifier](https://bitsbyteslab.com/en/blog/vision-image-aesthetics-two-stage-classification.md): An engineering guide grounded in PhotoCleaner's 100% offline photo inspection pipeline: dissecting CalculateImageAestheticsScoresRequest and isUtility false positives, building a two-stage three-signal verifier, fusing multi-request portrait scoring, and adding Swift 6 thermal concurrency guardrails.

## Frequently Asked Questions

### Does PhotoCleaner require an account or upload my photos to the cloud?

No. PhotoCleaner requires no sign-up and never uploads your photos or videos anywhere. Every thumbnail, similarity scan, blurry/receipt filter, 4K video compression, Live Photo conversion, and progress record runs 100% offline on your iPhone with zero third-party ad or analytics SDKs.

### Will swiping left permanently delete my photos right away?

Never. PhotoCleaner uses a triple safety net: tap Undo immediately if you swipe by mistake; all marked items wait in the Safe Trash queue so you can review them by size or type; and even after you confirm cleanup, Apple Photos moves items to Recently Deleted for 30 days, while Favorites receive extra confirmation protection.

### Do compressed videos and slimmed Live Photos keep their original capture dates?

Yes. When PhotoCleaner compresses heavy videos or converts Live Photos into crisp stills, original capture dates and essential metadata are preserved so your Apple Photos timeline stays completely intact while freeing gigabytes of storage.

### What is included for free vs. PhotoCleaner Pro?

Monthly swipe triage, one-tap album filing, Safe Trash review, Favorites protection, share metadata scrubbing, and starter monthly slimming/scan quotas are free. PhotoCleaner Pro via native StoreKit 2 is available as a Yearly Subscription (with a 3-day free trial for eligible new subscribers), a Monthly Subscription, or a one-time Lifetime purchase—unlocking unlimited video/Live Photo slimming and full-library scans. Manage or cancel subscriptions anytime in Settings > Apple Account > Subscriptions.

## Privacy Policy

- Effective Date: 2026-12-20
- Standalone URL: https://bitsbyteslab.com/en/apps/photocleaner/privacy/

PhotoCleaner is built on a strict 100% On-Device Offline Processing, No Account, Zero Data Collection, Zero Cloud Upload, and Zero Third-Party Tracking architecture. Your photos, videos, and organization state never leave your iPhone.

### 1. 100% Offline On-Device Processing & Zero Data Collection

PhotoCleaner requires no account, contains zero third-party advertising, analytics, crash-reporting, or behavioral tracking SDKs, and does not collect, store, transmit, sell, or share any personal information, media files, usage telemetry, or device identifiers. All photo scanning, similarity grouping, blur and receipt detection, video compression, and Live Photo slimming run entirely offline on your device.

### 2. Minimal On-Demand Photo Library Permission

PhotoCleaner requests Photo Library read/write access (NSPhotoLibraryUsageDescription) solely to display your photos and videos locally, file items into albums, save compressed media, and move confirmed items to Apple Photos’ Recently Deleted folder. Limited Photo Library access is fully supported, and you may adjust or revoke access anytime in iOS Settings.

### 3. Local Sandbox Storage & Share Metadata Scrubbing

Your review progress, recent albums, Safe Trash queue index, cleanup statistics, and preferences are stored strictly inside your local iOS app sandbox (SwiftData and UserDefaults) and are removed when you uninstall the app. PhotoCleaner also offers automatic GPS and EXIF metadata stripping when sharing photos.

### 4. Safe Staging & System Recently Deleted

PhotoCleaner never modifies or removes items from Apple Photos without your explicit confirmation and the native iOS system permission dialog. Confirmed deletions are moved to Apple Photos’ Recently Deleted album for 30 days.

### 5. In-App Purchases & Apple Billing

When you subscribe to, trial, purchase, or restore PhotoCleaner Pro (Yearly, Monthly, or Lifetime) via native StoreKit 2, payment processing and entitlement verification are handled exclusively by the Apple App Store. The developer never receives your Apple Account credentials, payment method, or billing address.

### 6. Policy Updates & Contact

Any future updates to this Privacy Policy will be published on this page and inside the app’s offline Settings → Privacy Policy view with an updated effective date. For privacy questions, contact twn39@163.com.

## Terms of Use

- Effective Date: 2026-12-20
- Standalone URL: https://bitsbyteslab.com/en/apps/photocleaner/terms/

By downloading, installing, or using PhotoCleaner, you agree to these Terms of Use together with the Apple Standard Licensed Application End User License Agreement (Standard EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/).

### 1. License & Permitted Use

PhotoCleaner is licensed, not sold, to you for lawful personal photo and video organization on supported iOS devices under the Apple Standard Licensed Application End User License Agreement (Standard EULA, https://www.apple.com/legal/internet-services/itunes/dev/stdeula/). You may not reverse-engineer, redistribute, or misrepresent the application or its brand assets without prior written consent.

### 2. Free Tier, Auto-Renewing Subscriptions & Lifetime Purchase

Core monthly swipe cleanup, album filing, Safe Trash staging, Favorites protection, and monthly starter slimming/scan quotas are available for free. PhotoCleaner Pro offers three StoreKit 2 options: (a) Yearly Pro Auto-Renewing Subscription (with a 3-day free trial for eligible new subscribers); (b) Monthly Pro Auto-Renewing Subscription; and (c) Lifetime Pro (a one-time non-consumable purchase with permanent access and no auto-renewal). Payment is charged to your Apple ID at confirmation of purchase or at the end of the free trial, and any unused portion of a free trial is forfeited upon purchasing a subscription. Subscriptions automatically renew within 24 hours prior to the end of the current period unless canceled at least 24 hours before renewal in iOS Settings > Apple Account > Subscriptions. All billing, renewals, and refunds are handled exclusively by the Apple App Store.

### 3. Media Deletion, Compression & User Review Responsibility

Please review queued items and compressed output carefully before confirming permanent cleanup. Confirmed deletions move to Apple Photos’ Recently Deleted folder for 30 days before permanent removal by iOS. You are encouraged to maintain backups of irreplaceable memories via iCloud or external storage.

### 4. On-Device Detection Suggestions

Similarity grouping, blur scoring, and receipt/screenshot filtering are computed locally via Apple’s Vision framework as organizational suggestions only; final keep or delete decisions always remain under your control.

### 5. Disclaimer of Warranties & Limitation of Liability

PhotoCleaner is provided "as is" without warranties of any kind and intentionally omits cloud storage to protect privacy. To the maximum extent permitted by applicable law, the developer shall not be liable for data loss after emptying iOS Recently Deleted, device failure, or app deletion, nor for any indirect, incidental, or consequential damages.

### 6. Intellectual Property & Support

All PhotoCleaner code, interface design, icons, and documentation are Copyright © 2026 Weinan Tang (bitsbyteslab). All rights reserved. Apple, iPhone, iOS, PhotoKit, Vision, and App Store are trademarks of Apple Inc. For support or legal inquiries, contact twn39@163.com.

## Support & Privacy · App Store Compliance

For troubleshooting, feature requests, or privacy inquiries, please reach out via the developer GitHub profile or consult the official App Privacy label on the Apple App Store product page.
- Support Email: twn39@163.com
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/us/app/photocleaner/id6849510458
