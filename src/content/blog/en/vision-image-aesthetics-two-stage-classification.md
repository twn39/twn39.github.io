---
title: "iOS 18 Vision Aesthetics Scoring in Practice: Why You Cannot Trust isUtility Alone and How to Build a Two-Stage On-Device Classifier"
description: "An engineering guide grounded in PhotoCleaner's 100% offline photo inspection pipeline: dissecting CalculateImageAestheticsScoresRequest and isUtility false positives, building a two-stage three-signal verifier, fusing multi-request portrait scoring, and adding Swift 6 thermal concurrency guardrails."
lang: "en"
translationSlug: "vision-image-aesthetics-two-stage-classification"
pubDate: 2026-12-29
project: "photocleaner"
tags: ["Vision", "iOS", "Swift 6", "On-Device ML", "PhotoKit"]
readingTime: 9
featured: true
faqs:
  - q: "Why can't CalculateImageAestheticsScoresRequest.isUtility be mapped directly to Receipts & Screenshots?"
    a: "Apple defines isUtility as photos that are technically well-captured yet lack memorable or shareable appeal. Beyond receipts, contracts, and screenshots, the model flags parking spot signs, utility meters, whiteboard snapshots, shipping labels, and everyday reference shots as true. Surfacing all of them as 'Receipts & Docs' looks like high false positives to users; a second-stage content check is needed to split them into 'Receipts & Docs' vs. 'Memo Shots'."
  - q: "Why run Stage 1 at 360×360 and Stage 2 at 640×640 instead of decoding the entire library at 640×640?"
    a: "Aesthetics scoring evaluates global composition, exposure, and blur reliably on 360×360 thumbnails with minimal decode memory and ANE overhead. Document segmentation and small-font OCR, however, lose text lines at 360×360. Restricting 640×640 decodes and three-model verification strictly to the isUtility == true subset preserves whole-library throughput while keeping document classification accurate."
  - q: "Why do CalculateImageAestheticsScoresRequest and ClassifyImageRequest fail on the iOS Simulator?"
    a: "CalculateImageAestheticsScoresRequest requires on-device Neural Engine weights unavailable on the iOS Simulator and throws unconditionally there. ClassifyImageRequest can also fail on some Simulator runtimes due to missing Espresso execution context. Decouple pure threshold logic (classifyUtilitySubtype) for deterministic unit tests and fall back to per-request handler.perform(...) calls so one failing request never drops valid OCR or document segmentation results."
  - q: "Why isn't overallScore alone enough to pick the best shot in a burst or similar-photo group?"
    a: "CalculateImageAestheticsScoresRequest scores whole-frame framing, exposure, and sharpness. In group portraits, a well-framed photo where the subject blinked or turned away can still outscore sharper expressions. Fusing DetectFaceCaptureQualityRequest—weighted by face bounding-box area while ignoring background faces below 0.005—alongside user favorites and burst-pick metadata yields far more intuitive best-shot selection."
---

> **Prerequisites**: iOS 18.2+, Swift 6.0 strict concurrency (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, `SWIFT_APPROACHABLE_CONCURRENCY = YES`), 100% offline on-device execution  
> **Reference Codebase**: `PhotoCleaner`'s local quality inspection and similar-photo ranking pipeline (`LowQualityPhotoScanner.swift`, `SimilarPhotoScanner.swift`, `SimilarPhotoClustering.swift`)  
> **Out of Scope**: Cloud VLM scoring and custom-trained Core ML aesthetic regression weights.

## TL;DR: Key Takeaways

Integrating Apple Vision's `CalculateImageAestheticsScoresRequest` into an offline photo cleaner exposes a predictable product trap: `isUtility == true` identifies technically sharp but non-memorable shots rather than strictly receipts or screenshots, causing everyday memo photos to flood a document cleanup tab. In `PhotoCleaner`, we use a **two-stage asymmetric pipeline**: every photo first runs aesthetics scoring at `360×360` (`overallScore < -0.25` routes to Blurry / Low Quality), while only the `isUtility == true` subset upgrades to `640×640` for a single fused `ImageRequestHandler` pass combining document segmentation, OCR, and scene classification into deterministic `UtilityContentSignals` rules (`Receipts & Docs` vs. `Memo Shots`). For burst and similar-photo ranking, the same aesthetics score fuses with `GenerateImageFeaturePrintRequest` and `DetectFaceCaptureQualityRequest` over one decoded pixel buffer, guarded by `ProcessInfo.ThermalState` throttling and memory-warning tripwires to scale cleanly across tens of thousands of local photos with zero cloud egress and zero bundled ML weights.

---

## 1. On-Device Constraints and the `isUtility` Semantics Gap

In iOS 18 (WWDC24), Apple redesigned Vision's Swift API: dropping the `VN` prefix, adopting native `async/await` and `Sendable` value types, and introducing `CalculateImageAestheticsScoresRequest`. Basic invocation takes two lines:

```swift
let handler = ImageRequestHandler(cgImage, orientation: orientation)
let aesthetics = try await handler.perform(CalculateImageAestheticsScoresRequest())
// aesthetics.overallScore: Float (-1.0 ... 1.0)
// aesthetics.isUtility: Bool
```

Running locally on the Apple Neural Engine, the model evaluates blur, exposure, framing, color balance, and subject appeal, returning two properties:

- `overallScore`: A `Float` in `[-1.0, 1.0]` where lower scores indicate defocus, motion blur, or severe exposure failure (`< -0.5` is heavily degraded, `-0.5 ... -0.25` is weak, and `> 0.5` represents visually strong shots).
- `isUtility`: A `Bool` flagging whether the image is a utility shot.

The second property is where production integrations go wrong. Because examples mention receipts, screenshots, and documents, many apps map `isUtility == true` straight to a "Receipts & Docs" UI bucket. Testing on real user photo libraries shows a much wider decision boundary: **any sharp photo that the model considers unmemorable or unshareable flips `isUtility` to `true`**.

In practice, that single boolean mixes two very different user intents:

1. **High-cleanup-intent documents and captures**: Paper receipts, invoices, photographed contracts, slide photos, QR posters, and shipping labels.
2. **Low-cleanup-intent everyday reference shots**: Parking garage pillar numbers, water/electric meters, router password stickers, grocery shelf comparisons, and pre-repair wiring snapshots.

Labeling both groups "Receipts & Docs" erodes user trust the moment a parking spot or home-repair photo appears in a delete-ready document grid.

---

## 2. Architecture Overview: Two-Stage Asymmetric Inspection

Two naive options sit at opposite extremes: running document segmentation, OCR, and scene classification on the entire library (slow and thermally expensive), or exposing raw `isUtility` directly (unacceptable false positives). A better split treats `CalculateImageAestheticsScoresRequest` as a fast Stage 1 recall filter and reserves high-resolution multi-signal verification strictly for `isUtility == true` hits.

```text
PHAsset Batch (60 items / batch, PHCachingImageManager preheating at 360×360)
  │
  ▼
[Stage 1 · 360×360 Thumbnail]
  └─ CalculateImageAestheticsScoresRequest
       ├─ isUtility == false && overallScore < -0.25  ──▶ Blurry / Low Quality (.lowQuality)
       ├─ isUtility == false && overallScore >= -0.25 ──▶ Normal photo (skip)
       └─ isUtility == true
            │
            ▼
       [Stage 2 · 640×640 Crisp Local Image]
         └─ Single ImageRequestHandler fusing three signals:
              1. DetectDocumentSegmentationRequest (document confidence & area ratio)
              2. RecognizeTextRequest (.accurate, valid lines & non-whitespace chars)
              3. ClassifyImageRequest (peak confidence across 20 document/chart labels)
                   │
                   ▼
            UtilityContentSignals pure-function rules
              ├─ .documentOrChart ──▶ Receipts & Docs (.utility)
              └─ .recordPhoto     ──▶ Memo Shots      (.recordPhoto)
```

Each Vision request occupies a distinct role and runtime constraint:

| Vision Request | Signal Produced | Target Size | Stage | Simulator Support |
| :--- | :--- | :--- | :--- | :--- |
| `CalculateImageAestheticsScoresRequest` | `overallScore` and `isUtility` | `360×360` | Stage 1 (all assets) | Unsupported (device only) |
| `DetectDocumentSegmentationRequest` | Rectangular document confidence and area ratio | `640×640` | Stage 2 (utility hits) | Supported |
| `RecognizeTextRequest` | Valid text lines and non-whitespace character count | `640×640` | Stage 2 (utility hits) | Supported |
| `ClassifyImageRequest` | Peak confidence across 20 document/chart scene labels | `640×640` | Stage 2 (utility hits) | Fails on runtimes lacking Espresso |

---

## 3. Implementation Step 1: Three-Signal Verification and Deterministic Rules

### 3.1 Why Single Signals Fail

Evaluating each Stage 2 signal in isolation exposed predictable failure modes:

- **Document segmentation alone**: Flags framed artwork, TV screens, windows, and floor markings as high-confidence rectangles.
- **OCR text count alone**: Street signs, storefronts, product packaging, and apparel prints routinely yield 1–2 lines of text on outdoor snapshots.
- **Scene classification alone**: Cropped tables and plain-text captures often receive weak `document` or `receipt` confidence scores.

We collapse all three observations into a pure value struct (`UtilityContentSignals`) and evaluate cross-checked thresholds in a pure function that can be exhaustively unit-tested without Vision runtime dependencies:

```swift
// PhotoCleaner/Services/LowQualityPhotoScanner.swift
nonisolated struct UtilityContentSignals: Equatable, Sendable {
    let documentConfidence: Float
    let documentAreaRatio: Float
    let documentSceneConfidence: Float
    let recognizedLineCount: Int
    let recognizedCharCount: Int
}

nonisolated enum LowQualityPhotoScanner {
    private static let documentSceneIdentifiers: Set<String> = [
        "document", "printed_page", "receipt", "chart", "diagram",
        "flipchart", "screenshot", "ticket", "checkbook", "credit_card",
        "gift_card", "sticky_note", "newspaper", "map", "handwriting",
        "passport", "illustrations", "whiteboard", "chalkboard", "calendar"
    ]

    static func classifyUtilitySubtype(_ signals: UtilityContentSignals) -> UtilitySubtype {
        // Rule 1: Strong scene classification match for document/receipt/chart taxonomy
        if signals.documentSceneConfidence >= 0.30 {
            return .documentOrChart
        }
        // Rule 2: Prominent document rectangle (>=38% area) backed by weak scene or >=16 chars
        if signals.documentConfidence >= 0.72,
           signals.documentAreaRatio >= 0.38,
           signals.documentSceneConfidence >= 0.12 || signals.recognizedCharCount >= 16 {
            return .documentOrChart
        }
        // Rule 3: Multi-line dense text (>=3 lines & >=24 chars with scene support, or >=6 lines & >=60 chars)
        if signals.recognizedLineCount >= 3,
           signals.recognizedCharCount >= 24,
           signals.documentSceneConfidence >= 0.12
               || (signals.recognizedLineCount >= 6 && signals.recognizedCharCount >= 60) {
            return .documentOrChart
        }
        return .recordPhoto
    }

    static func classifyLowQuality(
        overallScore: Float,
        isUtility: Bool,
        utilitySubtype: UtilitySubtype? = nil,
        blurThreshold: Float = -0.25
    ) -> LowQualityCategory? {
        if isUtility {
            switch utilitySubtype ?? .documentOrChart {
            case .documentOrChart: return .utility      // Receipts & Docs
            case .recordPhoto: return .recordPhoto      // Memo Shots
            }
        }
        if overallScore < blurThreshold {
            return .lowQuality                          // Blurry / Low Quality
        }
        return nil
    }
}
```

Two details prevent noisy classifications:

1. **Confidence-gated character counting**: When summing `RecognizedTextObservation` outputs, discard candidates with `top.confidence < 0.35` and strip Unicode whitespace scalars (`!$0.properties.isWhitespace`) so texture noise cannot inflate character counts.
2. **Branch precedence**: `isUtility` is evaluated before `overallScore < -0.25`. Skewed receipts or dimly lit documents often score below `-0.25`; checking `isUtility` first keeps them grouped under Receipts & Docs rather than mixing them into blurry camera shots.

### 3.2 Fused `ImageRequestHandler` Execution and Simulator Espresso Fallback

Calling `handler.perform(requestA, requestB, requestC)` lets Vision share a single decoded pixel buffer across requests. On CI Simulators, however, **when `ClassifyImageRequest` fails due to a missing Espresso context, the entire tuple `perform(...)` throws and discards valid document segmentation and OCR outputs**.

Falling back to per-request execution inside `catch` isolates that failure cleanly. Only when all three requests produce no usable output do we conservatively return `.recordPhoto`:

```swift
// PhotoCleaner/Services/LowQualityPhotoScanner.swift
@concurrent
static func evaluateUtilitySubtype(
    on cgImage: CGImage,
    orientation: CGImagePropertyOrientation = .up
) async -> UtilitySubtype {
    let handler = ImageRequestHandler(cgImage, orientation: orientation)
    var ocrRequest = RecognizeTextRequest()
    ocrRequest.recognitionLevel = .accurate
    ocrRequest.automaticallyDetectsLanguage = true

    let docObservation: DetectedDocumentObservation?
    let textObservations: [RecognizedTextObservation]
    let sceneObservations: [ClassificationObservation]

    do {
        (docObservation, textObservations, sceneObservations) = try await handler.perform(
            DetectDocumentSegmentationRequest(),
            ocrRequest,
            ClassifyImageRequest()
        )
    } catch {
        // Fallback for Simulator runtimes lacking Espresso context for ClassifyImageRequest
        docObservation = try? await handler.perform(DetectDocumentSegmentationRequest())
        textObservations = (try? await handler.perform(ocrRequest)) ?? []
        sceneObservations = (try? await handler.perform(ClassifyImageRequest())) ?? []
        if textObservations.isEmpty && docObservation == nil && sceneObservations.isEmpty {
            return .recordPhoto
        }
    }

    // Aggregate document area, filtered OCR lines/chars, and max document scene confidence
    // ...
}
```

The table below compares exposing raw `isUtility` directly against the two-stage three-signal pipeline:

| Dimension | Raw `isUtility` Mapping | Two-Stage Three-Signal Pipeline |
| :--- | :--- | :--- |
| **Compute Cost** | Single `360×360` aesthetics pass across all photos | Zero extra cost on non-utility photos; `640×640` 3-signal pass only on `isUtility == true` |
| **Memo Photo False Positives** | Parking signs, meters, and desk notes mixed into receipts | Separated into Memo Shots without polluting document cleanup |
| **Tunability & Testability** | Opaque boolean, untestable on Simulator | Five explicit signals + pure rules fully unit-tested on Simulator |
| **Partial Failure Resilience** | Single failure yields no classification | Falls back to per-request execution, preserving valid OCR and document geometry |

---

## 4. Implementation Step 2: Multi-Request Fusion for Burst and Similar-Photo Ranking

Aesthetics scores serve a second core workflow: **picking the best original photo inside burst and similar-photo groups**. Relying on `overallScore` alone frequently misranks portrait bursts, while decoding the same image separately for feature prints, aesthetics, and face quality multiplies decode and inference overhead.

### 4.1 Demand-Driven Multi-Request Fusion

For each similar-cluster candidate (decoded at `512×512`, `.aspectFit`), a three-bit mask `(needsFeaturePrint, needsQualityScore, needsFaceQuality)` tracks which signals still need computation, letting one `ImageRequestHandler` execute only the missing Vision requests over a single decoded pixel buffer:

```swift
// PhotoCleaner/Services/SimilarPhotoScanner.swift
let handler = ImageRequestHandler(analysisImage.cgImage, orientation: analysisImage.orientation)
var featureRequest = GenerateImageFeaturePrintRequest()
if work.isScreenshot {
    // Preserve full aspect ratio for tall screenshots rather than center-cropping
    featureRequest.cropAndScaleAction = .scaleToFit
}

switch (work.needsFeaturePrint, work.needsQualityScore, work.needsFaceQuality) {
case (true, true, true):
    let (fp, aesthetics, faces) = try await handler.perform(
        featureRequest,
        CalculateImageAestheticsScoresRequest(),
        DetectFaceCaptureQualityRequest()
    )
    return ItemAnalysisOutput(
        itemID: work.item.id,
        featurePrint: fp,
        newlyComputedQuality: CachedQualityScore(
            overallScore: aesthetics.overallScore,
            isUtility: aesthetics.isUtility
        ),
        newlyComputedFace: summarizeFaceObservations(faces)
    )
case (true, true, false):
    let (fp, aesthetics) = try await handler.perform(
        featureRequest,
        CalculateImageAestheticsScoresRequest()
    )
    // ... remaining 6 combinations run only missing requests
}
```

### 4.2 Combining Aesthetics, Face Capture Quality, and User Intent

Ranking burst shots purely by `overallScore` can still prefer a well-framed portrait where the subject blinked. Adding `DetectFaceCaptureQualityRequest`—filtering out background passersby with bounding-box area `< 0.005` and weighting capture quality by face area—stabilizes portrait selection:

```swift
// PhotoCleaner/Services/SimilarPhotoScanner.swift
static func summarizeFaceObservations(_ observations: [FaceObservation]) -> CachedFaceQuality {
    var weightedSum = 0.0
    var areaSum = 0.0
    var validCount = 0

    for obs in observations {
        guard let quality = obs.captureQuality?.score else { continue }
        let area = Double(obs.boundingBox.width * obs.boundingBox.height)
        guard area >= 0.005 else { continue }
        weightedSum += Double(quality) * area
        areaSum += area
        validCount += 1
    }

    guard validCount > 0, areaSum > 0 else {
        return CachedFaceQuality(faceQuality: nil, faceCount: 0)
    }
    return CachedFaceQuality(faceQuality: Float(weightedSum / areaSum), faceCount: validCount)
}
```

The baseline composite score layers explicit user-intent signals over `overallScore` (`+1.0` for user favorites, `+0.35` for burst favorites, up to `+0.15` for resolution, and `-0.5` for utility images):

```swift
// PhotoCleaner/Services/SimilarPhotoClustering.swift
static func computeCompositeScore(
    for item: PhotoItem,
    overallScore: Float,
    isUtility: Bool
) -> Double {
    var score = Double(overallScore)
    if isUtility { score -= 0.5 }
    if item.isFavorite { score += 1.0 }
    if item.isBurstFavorite { score += 0.35 }
    let megapixels = Double(item.pixelWidth * item.pixelHeight) / 1_000_000.0
    score += min(0.15, max(0, megapixels * 0.005))
    return score
}
```

During intra-group ranking, whenever a cluster contains faces (`groupHasFaces == true`), shots with detected faces receive `base + 0.65 * faceQuality`, while shots in the same portrait group with `faceCount == 0` (subject turned away or occluded) take a `-0.25` penalty (`base - 0.25`), pushing eyes-closed and turned-head frames reliably to the bottom.

---

## 5. Implementation Step 3: Swift 6 Concurrency Offloading and Inference Guardrails

Under Swift 6's `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and `SWIFT_APPROACHABLE_CONCURRENCY = YES` (`NonisolatedNonsendingByDefault`), a plain `nonisolated async` method stays on the caller's executor (`@MainActor`). All Vision batch entrypoints must declare both `nonisolated` and `@concurrent` so image decoding and Neural Engine work stay off the main thread.

When scanning thousands of local photos back to back, sustained thermal throttling and decode memory spikes pose a bigger stability risk than single-image latency. The batch loop enforces three runtime guardrails:

1. **Bounded concurrency with live `ScanThermalPolicy` pacing**: Instead of spawning 60 unbounded child tasks, the batch sets its initial concurrency window from the starting thermal state and re-reads `ProcessInfo.processInfo.thermalState` plus Low Power Mode after each completed image to pace newly enqueued tasks:
   - `.nominal`: initial `maxConcurrency = 2`, `0ms` delay;
   - `.nominal` + Low Power Mode, or `.fair`: initial `maxConcurrency = 1`, `40ms` inter-item delay;
   - `.serious`: initial `maxConcurrency = 1`, `250ms` inter-item delay, emitting `.thermalThrottled(true)`;
   - `.critical`: calls `group.cancelAll()` immediately and emits `.pausedForSystemPressure(reason: .thermalCritical)`.
2. **Memory-warning tripwire**: `ScanMemoryPressureMonitor` observes `UIApplication.didReceiveMemoryWarningNotification` behind an `OSAllocatedUnfairLock`; when triggered mid-batch, remaining tasks cancel cleanly before peak decode allocations risk Jetsam termination.
3. **Scoped `PHCachingImageManager` preheating**: Preheats `360×360` targets per batch and pairs it with `defer { stopAnalysisCaching(...) }`.

```swift
// PhotoCleaner/Services/LowQualityPhotoScanner.swift
await withTaskGroup(of: LowQualityEvalResult.self) { group in
    var nextIndex = 0

    func enqueueNext(policy: ScanThermalPolicy) {
        guard nextIndex < uncachedBatch.count && !Task.isCancelled else { return }
        let entry = uncachedBatch[nextIndex]
        nextIndex += 1
        let assetBox = assetMap[entry.item.id]
        let delay = policy.interItemDelay
        group.addTask {
            if delay > .zero { try? await Task.sleep(for: delay) }
            return await evaluateQuality(
                entry.item,
                existingScore: entry.existingScore,
                assetBox: assetBox,
                imageLoader: imageLoader,
                targetSize: analysisSize,
                detailSize: detailSize
            )
        }
    }

    for _ in 0..<min(max(1, initialPolicy.maxConcurrency), uncachedBatch.count) {
        enqueueNext(policy: initialPolicy)
    }

    for await result in group {
        processed += 1
        if let candidate = result.candidate { continuation.yield(.candidate(candidate)) }
        continuation.yield(.progress(processed: processed, total: total))

        if memoryMonitor.isTriggered {
            pausedReason = .memoryPressure
            group.cancelAll()
            break
        }

        let livePolicy = ScanThermalPolicy.evaluate()
        if livePolicy.shouldPauseForHeat {
            pausedReason = .thermalCritical
            group.cancelAll()
            break
        }
        enqueueNext(policy: livePolicy)
    }
}
```

---

## 6. Verification Strategy and Trade-offs

### Splitting Simulator CI vs. Physical Device Tests

Because `CalculateImageAestheticsScoresRequest` cannot execute on the Simulator, verification splits cleanly into two layers:

- **Fast Simulator CI tests**:
  1. Exhaustive pure-function matrices over `classifyUtilitySubtype`, `classifyLowQuality`, and `computeCompositeScore` covering street signs, blank framed artwork, dense text screenshots, structured receipts, and portrait burst rankings.
  2. Programmatically drawn CoreGraphics test fixtures (a multi-line receipt image vs. a clean gradient scene) exercising `evaluateUtilitySubtype(on:)` end-to-end, including the Simulator Espresso fallback branch.
- **Physical device test runs**: Running `make test-device` on a connected iPhone validates live Neural Engine aesthetics inference, multi-request fusion, and thermal policy integration before release.

### Boundaries and Trade-offs

Pairing Vision aesthetics screening with three-signal heuristic verification trades a small ceiling on exotic edge cases for **zero bundled model size and full explainability**: thresholds can be tuned directly from user reports and locked down with unit tests without retraining or shipping tens of megabytes of Core ML weights. Its known blind spot is text-free graphic infographics (such as icon-only flow posters or cropped borderless QR codes) and heavily blurred receipts where OCR drops below the character threshold. If your product requires fine-grained document taxonomy (boarding passes, medical bills, tax forms) or structured field extraction, attach a dedicated document model downstream of Stage 1. For a consumer offline photo cleaner, staying purely on native Vision offers a practical balance of app size, battery life, and privacy without adding tens of megabytes of custom weights for the last few percentage points.

---

## FAQ

### Why can't `CalculateImageAestheticsScoresRequest.isUtility` be mapped directly to Receipts & Screenshots?

Apple defines `isUtility` as photos that are technically well-captured yet lack memorable or shareable appeal. Beyond receipts, contracts, and screenshots, the model flags parking spot signs, utility meters, whiteboard snapshots, shipping labels, and everyday reference shots as `true`. Surfacing all of them as "Receipts & Docs" looks like high false positives to users; a second-stage content check is needed to split them into "Receipts & Docs" vs. "Memo Shots".

### Why run Stage 1 at `360×360` and Stage 2 at `640×640` instead of decoding the entire library at `640×640`?

Aesthetics scoring evaluates global composition, exposure, and blur reliably on `360×360` thumbnails with minimal decode memory and ANE overhead. Document segmentation and small-font OCR, however, lose text lines at `360×360`. Restricting `640×640` decodes and three-model verification strictly to the `isUtility == true` subset preserves whole-library throughput while keeping document classification accurate.

### Why do `CalculateImageAestheticsScoresRequest` and `ClassifyImageRequest` fail on the iOS Simulator?

`CalculateImageAestheticsScoresRequest` requires on-device Neural Engine weights unavailable on the iOS Simulator and throws unconditionally there. `ClassifyImageRequest` can also fail on some Simulator runtimes due to missing Espresso execution context. Decouple pure threshold logic (`classifyUtilitySubtype`) for deterministic unit tests and fall back to per-request `handler.perform(...)` calls so one failing request never drops valid OCR or document segmentation results.

### Why isn't `overallScore` alone enough to pick the best shot in a burst or similar-photo group?

`CalculateImageAestheticsScoresRequest` scores whole-frame framing, exposure, and sharpness. In group portraits, a well-framed photo where the subject blinked or turned away can still outscore sharper expressions. Fusing `DetectFaceCaptureQualityRequest`—weighted by face bounding-box area while ignoring background faces below `0.005`—alongside user favorites and burst-pick metadata yields far more intuitive best-shot selection.
