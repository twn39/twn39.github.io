---
title: "iOS 18 Vision 美学评分实战：为什么不能直接信任 isUtility，以及两阶段端侧分类架构"
description: "结合 PhotoCleaner 离线相册质检的真实工程实现，解析 Apple Vision 的 CalculateImageAestheticsScoresRequest 评分语义与 isUtility 误报根因，给出两阶段三信号复检、人像场景多请求融合打分以及 Swift 6 端侧推理热控并发防线的完整落地代码。"
lang: "zh"
translationSlug: "vision-image-aesthetics-two-stage-classification"
pubDate: 2026-12-29
project: "photocleaner"
tags: ["Vision", "iOS", "Swift 6", "On-Device ML", "PhotoKit"]
readingTime: 9
featured: true
faqs:
  - q: "为什么不能把 CalculateImageAestheticsScoresRequest 的 isUtility 直接映射成「票据或截图」？"
    a: "Apple 对 isUtility 的定义是「技术画质过关，但缺乏分享或纪念价值的工具性照片」。除了发票、合同和截图，模型还会把停车位编号、水电表、白板随拍、快递单乃至桌面备忘照统一判为 true。直接展示为「信息图」会让用户觉得大量生活记录照被误标，必须在 isUtility == true 后做二次内容验证，将其拆分为「票据信息图」与「随手记录」。"
  - q: "为什么采用 360×360 初筛 + 640×640 复检的两阶段分辨率，而不是全库直接跑 640×640？"
    a: "美学评分模型关注构图、曝光与全局模糊度，在 360×360 缩略图上就能稳定产出 overallScore 与 isUtility，解码内存与 ANE 吞吐开销远低于高分辨率原图。但文档边界分割与小字号 OCR 对清晰度敏感，360×360 下票据文字容易丢行。把 640×640 解码与三模型复检严格收敛到 isUtility == true 的子集，可以兼顾全库扫描速度与文档分类准确率。"
  - q: "为什么 CalculateImageAestheticsScoresRequest 和 ClassifyImageRequest 在 iOS 模拟器上会失败？"
    a: "CalculateImageAestheticsScoresRequest 依赖真机 Neural Engine 上的端侧模型权重，iOS 模拟器直接抛出异常；ClassifyImageRequest 在部分模拟器运行时环境中也会因缺少 Espresso 上下文而失败。工程上既要在单测里将纯规则判定（classifyUtilitySubtype）与 Vision 推理完全解耦，又要在组合调用 handler.perform(...) 失败时退化为逐请求尝试，防止单个请求异常拖垮整张图的 OCR 和文档检测。"
  - q: "在连拍和相似照片选优中，为什么不能只按 overallScore 排序？"
    a: "CalculateImageAestheticsScoresRequest 评估的是整幅画面的构图、曝光与清晰度，在人物合影里，背景构图工整但主角闭眼或侧脸的照片仍可能拿到较高的 overallScore。在相似分组内融合 DetectFaceCaptureQualityRequest，按人脸包围盒面积加权汇总清晰与睁眼质量（忽略面积占比小于 0.005 的远处路人），再叠加上收藏与连拍精选等用户意图信号，选出的保留原图更符合直觉。"
---

> **适用前提**：iOS 18.2+、Swift 6.0 严格并发模式（`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`、`SWIFT_APPROACHABLE_CONCURRENCY = YES`）、100% 离线端侧执行  
> **参考工程**：`PhotoCleaner`（轻拾）的本地相册质检与相似选优管线（`LowQualityPhotoScanner.swift`、`SimilarPhotoScanner.swift`、`SimilarPhotoClustering.swift`）  
> **不覆盖范围**：本文不讨论云端 VLM 多模态打分，也不涉及自训练 Core ML 美学回归模型。

## 核心结论（TL;DR）

在 iOS 18 离线相册质检中，直接使用 Vision 的 `CalculateImageAestheticsScoresRequest` 会踩到一个典型的语义坑：`isUtility == true` 覆盖的是「画质尚可但缺乏纪念价值的工具照」，而不是狭义的「票据/截图」，直接展示给用户会把大量车位、仪表等备忘照误标成信息图。在 `PhotoCleaner` 中，我们采用**两阶段非对称分类架构**：全量图片先在 `360×360` 下完成美学初筛（`overallScore < -0.25` 归入模糊低质），仅对 `isUtility == true` 的子集升采样至 `640×640`，用单次 `ImageRequestHandler` 融合文档分割、OCR 与场景分类，通过 `UtilityContentSignals` 确定性拆分为「票据信息图」与「随手记录」。在连拍与相似选优中，同一套美学评分进一步与 `GenerateImageFeaturePrintRequest`、`DetectFaceCaptureQualityRequest` 在单次解码缓冲上融合，再配合基于 `ProcessInfo.ThermalState` 与内存警告的并发限流，在零云端传输与零额外模型体积下稳定支撑数万张本地照片的离线评估。

---

## 1. 端侧相册质检的真实约束与 `isUtility` 语义偏差

iOS 18（WWDC24）重写了 Vision 的 Swift 原生接口：去掉 `VN` 前缀、全面转向 `async/await` 与 `Sendable` 值类型，并新增了 `CalculateImageAestheticsScoresRequest`。最简调用只有两行代码：

```swift
let handler = ImageRequestHandler(cgImage, orientation: orientation)
let aesthetics = try await handler.perform(CalculateImageAestheticsScoresRequest())
// aesthetics.overallScore: Float (-1.0 ... 1.0)
// aesthetics.isUtility: Bool
```

模型在 Apple Neural Engine 上本地评估模糊度、曝光、构图、色彩与主体吸引力，输出两个字段：

- `overallScore`：区间 `[-1.0, 1.0]`，数值越低代表失焦、运动模糊或严重欠曝/过曝；经验上 `< -0.5` 为明显废片，`-0.5 ... -0.25` 为偏弱画面，`> 0.5` 为具备高观赏度的纪念照。
- `isUtility`：布尔值，表示该图是否属于「工具性图像（Utility Image）」。

问题恰恰出在第二个字段。不少开发者看到文档示例写着「receipts, screenshots, documents」，就直接把 `isUtility == true` 映射到 UI 上的「票据 / 信息图」分类。我们在真机相册实测后发现，模型对 `isUtility` 的真实边界宽得多：**只要画面本身清晰，但模型判断它不适合分享或放进回忆精选，就会把 `isUtility` 标为 `true`**。

实际落入该桶的照片混杂着两类截然不同的资产：

1. **强清理意图的票据与文档**：小票、电子发票、合同翻拍、PPT 拍屏、二维码海报、快递面单。
2. **弱清理意图的日常随手记录**：停车场车位柱、水电燃气表读数、路由器背面密码、商品货架比价、维修前的设备接线照。

把这两类照片统称为「票据信息图」，用户点开列表看到满屏车位和接线照，很快就会对整个扫描结果失去信任。

---

## 2. 整体方案：两阶段非对称分级流水线

治理误报有两种极端做法：全库每张图都跑文档分割 + OCR + 场景分类（吞吐太慢、发热明显），或者继续单靠 `isUtility` 一刀切（误报率不可接受）。工程上可以把 `CalculateImageAestheticsScoresRequest` 当作 Stage 1 高召回漏斗，只对命中的少量 `isUtility == true` 图片触发高分辨率 Stage 2 复检。

```text
PHAsset 批次（60 张 / 批，PHCachingImageManager 预热 360×360）
  │
  ▼
[Stage 1 · 360×360 缩略图]
  └─ CalculateImageAestheticsScoresRequest
       ├─ isUtility == false && overallScore < -0.25  ──▶ 模糊低质 (.lowQuality)
       ├─ isUtility == false && overallScore >= -0.25 ──▶ 正常照片（跳过）
       └─ isUtility == true
            │
            ▼
       [Stage 2 · 640×640 清晰本地图]
         └─ 单次 ImageRequestHandler 融合三信号：
              1. DetectDocumentSegmentationRequest（文档矩形置信度 & 面积占比）
              2. RecognizeTextRequest (.accurate，有效行数 & 非空白字符数)
              3. ClassifyImageRequest（20 类文档/图表场景最高置信度）
                   │
                   ▼
            UtilityContentSignals 纯函数规则判定
              ├─ .documentOrChart ──▶ 票据信息图 (.utility)
              └─ .recordPhoto     ──▶ 随手记录   (.recordPhoto)
```

下表对比了流水线中四类 Vision 请求的职责边界与运行前提：

| Vision 请求 | 负责信号 | 输入尺寸 | 所属阶段 | 模拟器支持 |
| :--- | :--- | :--- | :--- | :--- |
| `CalculateImageAestheticsScoresRequest` | 全局美学分 `overallScore` 与工具图标记 `isUtility` | `360×360` | Stage 1（全量） | 不支持（需真机） |
| `DetectDocumentSegmentationRequest` | 矩形文档主体置信度与面积占比 | `640×640` | Stage 2（按需） | 支持 |
| `RecognizeTextRequest` | 有效文字行数与非空白字符总数（自动语种） | `640×640` | Stage 2（按需） | 支持 |
| `ClassifyImageRequest` | 20 类文档/票据场景标签最高置信度 | `640×640` | Stage 2（按需） | 部分环境缺 Espresso 易报错 |

---

## 3. 核心实施一：三信号融合与确定性规则拆分

### 3.1 为什么单个信号都不可靠

设计 Stage 2 时，我们逐一验证过单一信号的失效模式：

- **只靠文档分割**：把电视屏幕、挂画、窗户甚至车位地面方框识别为高置信度矩形文档，单信号很容易误杀普通室内照。
- **只靠 OCR 文字量**：街景招牌、店铺菜单、T 恤印花或路牌经常扫出 1～2 行零散文字，不能据此把外景随手拍判成票据。
- **只靠场景分类**：部分白底纯文字长图或局部裁切的表格，`ClassifyImageRequest` 给出的 `document` / `receipt` 置信度偏低，容易漏检。

因此我们把三个请求的输出收敛为一个纯值类型 `UtilityContentSignals`，再用明确的交叉门限做确定性判定。纯函数不依赖任何 Vision 对象，可以直接在普通单元测试里遍历全部边界组合。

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
        // 规则 1：场景分类直接高置信度命中文档/票据/图表类标签
        if signals.documentSceneConfidence >= 0.30 {
            return .documentOrChart
        }
        // 规则 2：检测到占画面 >=38% 的高置信度文档矩形，且辅以弱场景信号或至少 16 个字符
        if signals.documentConfidence >= 0.72,
           signals.documentAreaRatio >= 0.38,
           signals.documentSceneConfidence >= 0.12 || signals.recognizedCharCount >= 16 {
            return .documentOrChart
        }
        // 规则 3：多行密集文本（>=3 行且 >=24 字配弱场景，或 >=6 行且 >=60 字纯文本强判定）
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
            case .documentOrChart: return .utility      // 票据信息图
            case .recordPhoto: return .recordPhoto      // 随手记录
            }
        }
        if overallScore < blurThreshold {
            return .lowQuality                          // 模糊低质
        }
        return nil
    }
}
```

这套规则有两个工程细节需要留心：

1. **OCR 字符计数过滤**：逐条遍历 `RecognizedTextObservation` 时，只统计 `top.confidence >= 0.35` 的候选并剔除所有空白标量（`!$0.properties.isWhitespace`），避免噪点背景里的低置信乱码把空白画面误判成文字页。
2. **明确优先级顺序**：`isUtility` 先于 `blurThreshold`（`-0.25`）判定。原因是拍歪的发票或光线偏暗的文档有时 `overallScore` 也会跌破 `-0.25`，先走工具图分支可以确保它们留在「票据信息图」里，不与普通失焦糊片混在一起。

### 3.2 单 `ImageRequestHandler` 融合与模拟器 Espresso 降级

Vision 的 `ImageRequestHandler.perform(...)` 支持在同一次图像解码和像素缓冲上并行调度多个请求，相比创建三个独立 handler 可以省去重复的色彩空间转换与内存拷贝。但我们在跑 CI 模拟器测试时踩到一个隐蔽问题：**当 `ClassifyImageRequest` 在模拟器因缺少 Espresso 上下文抛出异常时，整个多请求 tuple `perform(...)` 会整组失败，连带丢掉本可正常产出的文档分割与 OCR 结果。**

解决办法是在 `catch` 分支内按单请求粒度逐个兜底；只有三者全部无有效结果时，才记录日志并保守归入 `.recordPhoto`（宁可放进温和的「随手记录」，也不误标成强清理态的票据）：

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
        // 模拟器缺少 ClassifyImageRequest 的 Espresso 上下文时，降级为逐请求执行
        docObservation = try? await handler.perform(DetectDocumentSegmentationRequest())
        textObservations = (try? await handler.perform(ocrRequest)) ?? []
        sceneObservations = (try? await handler.perform(ClassifyImageRequest())) ?? []
        if textObservations.isEmpty && docObservation == nil && sceneObservations.isEmpty {
            return .recordPhoto
        }
    }

    // 汇总文档面积、有效文本行列数与文档场景最高置信度，交由 classifyUtilitySubtype 判定
    // ...
}
```

下表对比了直接映射 `isUtility` 与两阶段三信号复检在工程落地中的差异：

| 对比维度 | 单阶段 `isUtility` 直出 | 两阶段三信号复检（当前方案） |
| :--- | :--- | :--- |
| **全库计算开销** | 全量 `360×360` 单次美学推理 | 非工具图零额外开销；仅 `isUtility == true` 子集补跑 `640×640` 三信号 |
| **生活备忘照误标** | 车位、仪表、桌面记录全部混入信息图 | 自动分离至「随手记录」，不再污染票据/文档清理列表 |
| **阈值可解释与可测性** | 黑盒布尔值，无法按产品反馈微调 | 5 个结构化信号 + 纯函数规则，可在模拟器零依赖跑全边界单测 |
| **单请求容错能力** | 单点失败即无结果 | 组合请求抛错时自动退化为逐请求兜底，保留有效 OCR 与文档边界信号 |

---

## 4. 核心实施二：连拍与相似选优中的多请求融合打分

美学评分的价值不止于「找废片」。在相册清理工具里，另一个高频场景是**连拍与相似照片组的最佳原图自动挑选**。如果只把 `CalculateImageAestheticsScoresRequest` 当成黑盒排序依据，在人物连拍里经常会选错；而把特征提取、美学评分与人脸质量拆成三次独立解码，又会成倍放大端侧解码和推理开销。

### 4.1 单 `ImageRequestHandler` 按需融合三类请求

对相似组里的每一张候选图（解码尺寸 `512×512`，`.aspectFit`），我们用三个布尔位 `(needsFeaturePrint, needsQualityScore, needsFaceQuality)` 描述当前缺失的信号，在同一个 `ImageRequestHandler` 上精确组合需要执行的请求，共享同一份已解码像素缓冲，同时避免重复推理已经算过的分数：

```swift
// PhotoCleaner/Services/SimilarPhotoScanner.swift
let handler = ImageRequestHandler(analysisImage.cgImage, orientation: analysisImage.orientation)
var featureRequest = GenerateImageFeaturePrintRequest()
if work.isScreenshot {
    // 截图长宽比差异大，避免默认居中裁切丢掉顶部状态栏与底部差异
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
    // ... 其余 6 种缺失组合按相同方式只执行未命中请求
}
```

### 4.2 美学分、人脸捕获质量与用户意图的综合排序

单纯按 `overallScore` 选连拍最佳图有一个常见缺陷：人物合影里，背景构图工整但主角闭眼的照片，`overallScore` 仍可能略高。因此我们引入 `DetectFaceCaptureQualityRequest`，过滤掉面积占比 `< 0.005` 的远处路人小脸，按人脸包围盒面积加权汇总整张图的人脸捕获质量：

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

在基础综合分计算中，先将美学分与用户意图信号线性叠加（收藏 `+1.0`、系统连拍精选 `+0.35`、分辨率奖励最高 `+0.15`、工具图惩罚 `-0.5`）：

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

进入组内排序时，如果当前分组包含人像（`groupHasFaces == true`），检出有效人脸的张次追加 `base + 0.65 * faceQuality`，而同一组里人物侧脸或丢脸的张次则施加 `base - 0.25` 惩罚，把闭眼、转身与背景虚焦的连拍废片直接压到后面。

---

## 5. 核心实施三：Swift 6 并发隔离与端侧推理保护

在启用 `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` 与 `SWIFT_APPROACHABLE_CONCURRENCY = YES`（`NonisolatedNonsendingByDefault`）的 Swift 6 工程里，单纯把方法写成 `nonisolated async` 仍会留在调用方（`@MainActor`）执行。所有 Vision 推理与批量扫描入口必须显式叠加 `nonisolated` 与 `@concurrent`，确保解码和 Neural Engine 调用真正卸载到协作线程池。

连续扫描数千张照片时，机身过热降频和解码内存峰值往往比单张推理延迟更容易引发线上问题。主循环围绕并发、内存与图片预热做了三项约束：

1. **受控并发 + 动态热控策略（`ScanThermalPolicy`）**：不把 60 张图一股脑塞进 `TaskGroup`，而是按批次启动时的热状态确定初始并发上限，并在每张完成后实时重读 `ProcessInfo.processInfo.thermalState` 与低电量模式动态插入节流间隔：
   - `.nominal`（常规）：启动并发 `2`，无项间间隔；
   - `.nominal` + 低电量模式，或 `.fair`：启动并发降为 `1`，项间休眠 `40ms`；
   - `.serious`：启动并发 `1`，项间休眠 `250ms`，并向 UI 发送 `.thermalThrottled(true)` 提示；
   - `.critical`：立即 `group.cancelAll()` 暂停扫描并发送 `.pausedForSystemPressure(reason: .thermalCritical)`。
2. **内存警告熔断**：`ScanMemoryPressureMonitor` 通过 `OSAllocatedUnfairLock` 观察 `UIApplication.didReceiveMemoryWarningNotification`，一旦触发立即取消剩余任务并通知 UI 暂停，避免后台解码峰值引发 Jetsam 强杀。
3. **`PHCachingImageManager` 预热与及时回收**：批次开始前一次性按 `360×360` 预热整批 `PHAsset`，`defer` 中立即调用 `stopAnalysisCaching` 释放缓存页。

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

## 6. 测试分工与架构取舍

### 真机与模拟器的双层验证策略

由于 `CalculateImageAestheticsScoresRequest` 在模拟器不可用，测试必须拆成两层：

- **模拟器快速单测（CI 每次必跑）**：
  1. 针对 `classifyUtilitySubtype`、`classifyLowQuality` 与 `computeCompositeScore` 构造纯结构化输入矩阵，锁定招牌街景、高占比无字相框、纯文本长截图、标准发票以及人像连拍排序的边界判定结果；
  2. 通过 CoreGraphics 离线绘制合成的文档小票图与纯渐变风景图，直接验证 `evaluateUtilitySubtype(on:)` 的真实 OCR + 文档分割链路及 Espresso 降级逻辑。
- **真机实测（版本发布前验证）**：在物理 iPhone 上跑 `make test-device` 验证完整 Neural Engine 美学评分、多请求融合与热控扫描。

### 适用边界与 Trade-offs

这套「Vision 美学初筛 + 三信号规则复检」方案的核心取舍，是**用少数极端无文字图形场景的召回上限，换取零额外模型体积与完全可解释的规则体系**：不需要在 App 包内塞入几十 MB 的自训练分类权重，阈值可根据真实用户反馈直接微调并通过单测回归锁死。已知盲区在于无文字的纯图形信息图（例如纯图标流程海报、无文字二维码局部图）和极度模糊导致 OCR 字符数跌破门限的票据。如果你的产品要求识别十余种细粒度单据（火车票、登机牌、医疗发票）并抽取结构化字段，应在 Stage 1 之后挂接专用文档模型；对于面向普通用户的全离线相册整理工具，这套纯原生 Vision 方案在包体积、隐私和电量上已经够用，没有必要为最后几个百分点引入数十 MB 的自定义权重。

---

## FAQ

### 为什么不能把 `CalculateImageAestheticsScoresRequest` 的 `isUtility` 直接映射成「票据或截图」？

Apple 对 `isUtility` 的定义是「技术画质过关，但缺乏分享或纪念价值的工具性照片」。除了发票、合同和截图，模型还会把停车位编号、水电表、白板随拍、快递单乃至桌面备忘照统一判为 `true`。直接展示为「信息图」会让用户觉得大量生活记录照被误标，必须在 `isUtility == true` 后做二次内容验证，将其拆分为「票据信息图」与「随手记录」。

### 为什么采用 `360×360` 初筛 + `640×640` 复检的两阶段分辨率，而不是全库直接跑 `640×640`？

美学评分模型关注构图、曝光与全局模糊度，在 `360×360` 缩略图上就能稳定产出 `overallScore` 与 `isUtility`，解码内存与 ANE 吞吐开销远低于高分辨率原图。但文档边界分割与小字号 OCR 对清晰度敏感，`360×360` 下票据文字容易丢行。把 `640×640` 解码与三模型复检严格收敛到 `isUtility == true` 的子集，可以兼顾全库扫描速度与文档分类准确率。

### 为什么 `CalculateImageAestheticsScoresRequest` 和 `ClassifyImageRequest` 在 iOS 模拟器上会失败？

`CalculateImageAestheticsScoresRequest` 依赖真机 Neural Engine 上的端侧模型权重，iOS 模拟器直接抛出异常；`ClassifyImageRequest` 在部分模拟器运行时环境中也会因缺少 Espresso 上下文而失败。工程上既要在单测里将纯规则判定（`classifyUtilitySubtype`）与 Vision 推理完全解耦，又要在组合调用 `handler.perform(...)` 失败时退化为逐请求尝试，防止单个请求异常拖垮整张图的 OCR 和文档检测。

### 在连拍和相似照片选优中，为什么不能只按 `overallScore` 排序？

`CalculateImageAestheticsScoresRequest` 评估的是整幅画面的构图、曝光与清晰度，在人物合影里，背景构图工整但主角闭眼或侧脸的照片仍可能拿到较高的 `overallScore`。在相似分组内融合 `DetectFaceCaptureQualityRequest`，按人脸包围盒面积加权汇总清晰与睁眼质量（忽略面积占比小于 `0.005` 的远处路人），再叠加上收藏与连拍精选等用户意图信号，选出的保留原图更符合直觉。
