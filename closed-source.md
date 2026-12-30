# 闭源应用矩阵 · App Store — bitsbyteslab

> 独立设计与研发的 iOS / macOS 原生应用，均已上架 Apple App Store。源码虽闭源，核心图形学、并发模型与底层算法细节均在技术博客中公开复盘。

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/closed-source.md)
- Canonical URL: https://bitsbyteslab.com/closed-source/

---

## 轻拾 — 相册整理与瘦身 (v1.0 · iOS)

- Product Page: https://bitsbyteslab.com/apps/photocleaner/ (Markdown: https://bitsbyteslab.com/apps/photocleaner.md)
- App Store: https://apps.apple.com/cn/app/photocleaner/id6849510458
- Bundle ID: com.curry.tang.PhotoCleaner
- Core Stack: Swift 6 · SwiftUI · SwiftData (@ModelActor) · PhotoKit · Vision · AVFoundation
- Summary: 100% 纯离线原生 iOS 相册整理与瘦身工具：按月轻划清理、4K 视频与实况照片瘦身、本机相似与模糊废片筛查，无账号零上传 — 「轻拾（PhotoCleaner）」是一款专为 iPhone 打造的 100% 纯离线相册整理与空间瘦身工具。无需注册账号、无广告、绝不上传任何照片——通过按月进度视图拆解上万张存量照片，在轻划工作台中单手左划待删、右划保留并一键归入相册；内置大文件空间瘦身（按体积揪出超大视频并支持 4K/1080p 高清压缩保留原拍摄日期，支持实况照片批量转静态）、本机相似与连拍照片精选对比、以及失焦糊片与票据截图快速筛查。所有删除操作均先进入安全待删除回收站，支持随时撤销、收藏照片二次保护与系统「最近删除」30 天找回机制，并支持分享照片时自动抹除 GPS/EXIF 敏感元数据。支持 12 种语言本地化；核心按月轻划整理、相册归类、安全回收站及每月免费瘦身/筛查额度免费使用，PhotoCleaner Pro 通过 StoreKit 2 提供年度订阅（享 3 天免费试用）、月度订阅与一次性终身买断。
- Highlights:
  * 按月拆解 + 单手轻划工作台：按年月追踪整理进度，左右轻划即时保留或待删，底部相册栏一键归档，支持断点续整、随时撤销与随机/那年今日回顾
  * 不删回忆也能腾出数 GB 空间：按文件体积排序超大视频与录屏，使用 AVFoundation 进行高清压缩并保留原始拍摄日期与元数据，支持实况照片批量转为清晰静态照
  * 100% 本机端侧识别引擎：基于 Apple Vision 框架在设备本地完成相似连拍分组对比、模糊失焦废片评分与票据/临时截图筛选，全程零云端传输
  * 三重防误删与隐私保护：所有清理先入待删除回收站统一复核、收藏照片删除前二次确认、最终交由 iOS 系统「最近删除」保留 30 天，支持分享去 GPS/EXIF 隐私信息
- Public Architecture Essays (.md): [iOS 18 Vision 美学评分实战：为什么不能直接信任 isUtility，以及两阶段端侧分类架构](https://bitsbyteslab.com/blog/vision-image-aesthetics-two-stage-classification.md)

## 清笺 — 离线 PDF 文档扫描仪 (v1.0 · iOS)

- Product Page: https://bitsbyteslab.com/apps/docscanner/ (Markdown: https://bitsbyteslab.com/apps/docscanner.md)
- App Store: https://apps.apple.com/cn/app/docscanner/id6846714280
- Bundle ID: com.curry.tang.DocScanner
- Core Stack: Swift 6 · 10 CoreML ANE/GPU Models · Metal · GRDB WAL · CJK FTS5
- Summary: 100% 纯离线端侧 AI 文档扫描仪：集成 10 款本地 CoreML 模型，集曲面展平、去影去手写、50 语种 OCR 与多格式导出于一体 — 「清笺」是一款专为追求效率与隐私的用户打造的纯离线原生 iOS 文档扫描仪。无需注册账号、不依赖网络、绝不上传云端——从相机实时边缘检测、透视矫正、曲面书页展平、深度去阴影、试卷去手写与屏幕去摩尔纹，到 50 种语言离线 OCR、版面结构解析、表格转 Excel (.xlsx)、公式转 LaTeX 与版面还原转 Word (.docx)，全部在你的 iPhone 本地高速完成。内置像素级真涂抹脱敏（永久免费，自动剥离 EXIF/GPS 并清除被遮盖区域的隐藏 OCR 文本）以及一站式 PDF 工具箱（无水印可搜索 PDF、合并拆页、压缩加密、防盗水印、手写电子签名与高清长图拼接）。基础扫描、滤镜、单页 OCR、涂抹脱敏、1:1 A4 证件拼版及无水印 PDF 导出永久免费；免费用户默认获赠 10 次 Pro 高级功能完整体验，清笺 Pro 提供年度订阅（新用户享 7 天免费试用）与一次性终身买断，均支持 Apple 家人共享。
- Highlights:
  * 统一内存治理架构（MLResourceCoordinator + 2-slot LRU 驱逐）调度 10 款端侧 CoreML 模型，充分发挥 Apple Neural Engine 与 Metal GPU 算力
  * 全链路纸面修复引擎：支持 ArbDR 曲面书页展平、DocShadow/GCDRNet 深度去阴影、DocUnfold 试卷去手写、Freqformer 去摩尔纹、LaMa 智能消除与 PiperSR 2x 高清打印超分
  * 端侧结构化文档理解：集成 PP-OCRv6 50 语种识别、PP-DocLayoutV4 25 类版面与阅读顺序解析、PP-FormulaNet 公式转 LaTeX，离线直出可编辑 Word (.docx) 与 Excel (.xlsx)
  * 像素级真脱敏与本地优先隐私：GRDB SQLite WAL + 自研 cjkfts5 全文检索、钥匙串隐私锁，脱敏与智能消除同步清除 EXIF/GPS 与被遮盖 OCR 文本，杜绝信息泄露

## CoreHUD — Mac 系统性能悬浮监控 (v1.0 · macOS)

- Product Page: https://bitsbyteslab.com/apps/corehud/ (Markdown: https://bitsbyteslab.com/apps/corehud.md)
- App Store: https://apps.apple.com/cn/app/corehud/id6842302319?mt=12
- Bundle ID: com.curry.tang.CoreHUD
- Core Stack: Swift 6 · Rust C FFI · AppKit NSPanel · Metal 3 · StoreKit 2
- Summary: 基于 Swift 6 与零分配 Rust 遥测内核打造的轻量级 macOS 桌面悬浮与菜单栏硬件监控工具 — 专为 macOS 15+ 与 Apple Silicon 打造的原生实时硬件监控 HUD。底层通过零堆分配 Rust 静态库经由 C FFI 采集 sysctl、Mach、IOKit 与 Metal 3 公开系统指标，上层以 AppKit 非抢占式浮动 NSPanel 与 SwiftUI 呈现桌面悬浮卡片及菜单栏实时状态，覆盖 CPU P-Core/E-Core 核心矩阵、Metal 3 GPU 与 Renderer/Tiler 管线、统一显存（VRAM）、内存压力与 Swap、网络实时吞吐及 APFS 多卷磁盘 I/O。严格运行于 Mac App Store 沙盒内，零后台提权守护进程、零联网权限、绝不扫描其他应用进程。基础概览卡片、菜单栏实时监控、明暗双主题与自定义刷新率永久免费；CoreHUD Pro 提供一次性买断永久解锁（支持家人共享、零订阅），开启 5 个独立硬件详情面板、Mini HUD 迷你模式与磁吸边缘对齐。
- Highlights:
  * 零堆分配 Rust 遥测引擎（crates/corehud_core）通过 C FFI 对接 Swift 6，就地差量更新避免高频轮询开销
  * 原生 Metal 3 GPU 监控与单遍 Metal Canvas 绘图，实时呈现 P-Core/E-Core 逐核负载、Renderer/Tiler 与统一 VRAM
  * 模块化浮动 NSPanel 架构：支持独立拆分的 CPU/GPU/内存/网络/磁盘面板、Mini HUD 迷你模式与窗口磁吸对齐
  * 100% 符合 Mac App Store 沙盒与隐私规范：纯离线运行、零第三方 SDK、零进程扫描，内置 8 国语言与明暗双主题

## Espresso — 真实色彩胶片相机 (v1.7.18 · iOS)

- Product Page: https://bitsbyteslab.com/apps/espresso/ (Markdown: https://bitsbyteslab.com/apps/espresso.md)
- App Store: https://apps.apple.com/cn/app/espresso-%E7%9C%9F%E5%AE%9E%E8%89%B2%E5%BD%A9%E8%83%B6%E7%89%87%E7%9B%B8%E6%9C%BA/id6802915035
- Bundle ID: com.curry.tang.espresso
- Core Stack: Swift 6 · Metal 3D LUT · Bayer RAW · CoreML ANE
- Summary: 基于 Metal 3D LUT 实时渲染与场景线性 Bayer RAW 显影的专业胶片模拟相机 — 将严谨色彩科学（Bradford / CAT16 色适应、OETF 曲线、卤化高光溢出 Halation 与物理颗粒模型）注入 iOS 实时取景器与 Metal 计算着色器成片管线，还原富士、柯达、徕卡与理光经典胶片质感。
- Highlights:
  * 实时 MTKView Metal 渲染管线与后台 Actor 隔离的 Metal Compute 全分辨率暗房成片引擎
  * 自研无 UI 依赖色彩数学核心包 EspressoCore（支持单帧 Bayer RAW 与 Apple ProRAW 线性解码）
  * 集成 CoreML ANE 2x 神经超分（PiperSR-2x）、相机控制扩展（Camera Control）与暗房画框排印引擎
- Public Architecture Essays (.md): [跨相机同色异谱（Cross-Camera Metamerism）科学量化与可视化分析](https://bitsbyteslab.com/blog/cross-camera-metamerism-analysis.md), [胶片光学泛光（Bloom）架构解析：米氏散射建模、Metal 金字塔与 EDR 线性管线](https://bitsbyteslab.com/blog/film-bloom-optical-diffusion-architecture.md), [Apple ProRAW 胶片显影参数标定：破除 Smart HDR 双重压缩与 EV100 三级分级策略](https://bitsbyteslab.com/blog/proraw-film-tone-calibration.md)

## 方寸 — 邮票相机 (v1.1.0 · iOS)

- Product Page: https://bitsbyteslab.com/apps/fangcun/ (Markdown: https://bitsbyteslab.com/apps/fangcun.md)
- App Store: https://apps.apple.com/cn/app/%E6%96%B9%E5%AF%B8-%E9%82%AE%E7%A5%A8%E7%9B%B8%E6%9C%BA/id6795181081
- Bundle ID: com.curry.tang.fangcun
- Core Stack: Swift 6 · GRDB WAL · CJK FTS5 · CKSyncEngine
- Summary: 拍摄即创作：融合程序化齿孔几何、本地优先 GRDB 存储与 iCloud 同步的复古邮票相机 — 将日常瞬间定格为可收藏的专属邮票。采用原图与归一化裁切坐标分离的无损存档设计，支持任意分辨率完美重建三档邮票锯齿边缘，并内置地图足迹聚合、日历集邮册与桌面小组件。
- Highlights:
  * 三阶段 Saga 拍摄落盘流水线（Temp → Commit → GRDB WAL + 补偿回滚），确保极端断电零丢图
  * 内嵌自研 cjkfts5 中日韩分词器与 Keyset 游标分页，海量手账札记毫秒级全文检索
  * 基于 CloudKit CKSyncEngine 的软删除墓碑（Tombstone LWW）多端同步与 App Group 小组件快照

## Cappuccino — 截屏神器 & AI (v1.3.0 · macOS)

- Product Page: https://bitsbyteslab.com/apps/cappuccino/ (Markdown: https://bitsbyteslab.com/apps/cappuccino.md)
- App Store: https://apps.apple.com/cn/app/cappuccino-%E6%88%AA%E5%B1%8F%E7%A5%9E%E5%A5%87-ai/id6792465311?mt=12
- Bundle ID: com.curry.tang.Cappuccino
- Core Stack: AppKit · ScreenCaptureKit · Vision OCR & AI
- Summary: 基于纯代码 AppKit、ScreenCaptureKit 与端侧视觉 AI 构建的 macOS 菜单栏截屏利器 — 摒弃一切 Storyboard/XIB 历史包袱，以 100% 纯代码 AppKit 与 Swift 6 完整数据竞争检查（Strict Concurrency Complete）打造。集区域捕捉、滚动长截图拼接、贴图钉选、矢量标注、端侧 OCR 与多语种 AI 翻译于一体。
- Highlights:
  * 全链路 Actor 隔离与 autoreleasepool 精细内存池控制，常驻菜单栏极低内存占用
  * 基于 ScreenCaptureKit 的高帧率 Retina 窗口捕获与自适应特征点长截图无缝拼接（ImageMerge）
  * 集成 Apple Vision 离线文字识别、智能视觉问答/翻译以及原生矢量标注编辑器
- Public Architecture Essays (.md): [PP-OCRv6 迁移至 Apple Core ML 实战：图改写、数值审计与反直觉调优](https://bitsbyteslab.com/blog/ppocrv6-coreml-migration.md)

## SymMath — 代数科学计算器 (v1.2.3 · iOS & macOS)

- Product Page: https://bitsbyteslab.com/apps/symmath/ (Markdown: https://bitsbyteslab.com/apps/symmath.md)
- App Store: https://apps.apple.com/cn/app/symmath-%E4%BB%A3%E6%95%B0%E7%A7%91%E5%AD%A6%E8%AE%A1%E7%AE%97%E5%99%A8/id6765642699
- Bundle ID: com.curry.tang.SymMath
- Core Stack: Swift/C++ Interop · SymEngine · SwiftTexMath
- Summary: 通过 Swift 原生 C++ 互操作驱动 SymEngine 的 Apple 跨平台符号代数计算器与函数绘图仪 — 将高性能计算机代数系统（CAS）带入 iOS 与 macOS。支持精确根式与三角恒等化简（如 √8 = 2√2）、多元偏导微积分、多项式精确代数求根、矩阵运算，并以经典 Latin Modern 字体实时渲染原生 LaTeX 公式。
- Highlights:
  * 基于 Swift 5.9+ 原生 C++ 互操作封装 SymEngineKit，零胶水层安全暴露符号表达式与稠密矩阵
  * 通过 SwiftTexMath 实现出版级 LaTeX 数学公式实时排版，搭配专属三角/双曲/微积分快捷键盘
  * 内置基于 Swift Charts 的自适应缩放函数曲线绘制引擎与高容错语法安全求值器
