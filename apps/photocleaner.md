# 轻拾 — 相册整理与瘦身

> 100% 纯离线原生 iOS 相册整理与瘦身工具：按月轻划清理、4K 视频与实况照片瘦身、本机相似与模糊废片筛查，无账号零上传

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/photocleaner.md)
- Canonical URL: https://bitsbyteslab.com/apps/photocleaner/
- App Store: https://apps.apple.com/cn/app/photocleaner/id6849510458
- Platform: iOS | Version: v1.0 | Bundle ID: com.curry.tang.PhotoCleaner
- Core Stack: Swift 6 · SwiftUI · SwiftData (@ModelActor) · PhotoKit · Vision · AVFoundation

---

## 产品概览与核心特性

「轻拾（PhotoCleaner）」是一款专为 iPhone 打造的 100% 纯离线相册整理与空间瘦身工具。无需注册账号、无广告、绝不上传任何照片——通过按月进度视图拆解上万张存量照片，在轻划工作台中单手左划待删、右划保留并一键归入相册；内置大文件空间瘦身（按体积揪出超大视频并支持 4K/1080p 高清压缩保留原拍摄日期，支持实况照片批量转静态）、本机相似与连拍照片精选对比、以及失焦糊片与票据截图快速筛查。所有删除操作均先进入安全待删除回收站，支持随时撤销、收藏照片二次保护与系统「最近删除」30 天找回机制，并支持分享照片时自动抹除 GPS/EXIF 敏感元数据。支持 12 种语言本地化；核心按月轻划整理、相册归类、安全回收站及每月免费瘦身/筛查额度免费使用，PhotoCleaner Pro 通过 StoreKit 2 提供年度订阅（享 3 天免费试用）、月度订阅与一次性终身买断。

- 按月拆解 + 单手轻划工作台：按年月追踪整理进度，左右轻划即时保留或待删，底部相册栏一键归档，支持断点续整、随时撤销与随机/那年今日回顾
- 不删回忆也能腾出数 GB 空间：按文件体积排序超大视频与录屏，使用 AVFoundation 进行高清压缩并保留原始拍摄日期与元数据，支持实况照片批量转为清晰静态照
- 100% 本机端侧识别引擎：基于 Apple Vision 框架在设备本地完成相似连拍分组对比、模糊失焦废片评分与票据/临时截图筛选，全程零云端传输
- 三重防误删与隐私保护：所有清理先入待删除回收站统一复核、收藏照片删除前二次确认、最终交由 iOS 系统「最近删除」保留 30 天，支持分享去 GPS/EXIF 隐私信息

## 工程架构规格 · Technical Spec

- **端侧清理与瘦身引擎**: Vision FeaturePrint Similarity & Blur/Utility Scoring · AVFoundation 4K HEVC/H.264 Compression · Live Photo to Still
- **并发与持久化架构**: Swift 6 Approachable Concurrency · @ModelActor SwiftData Store · PHCachingImageManager Preheating
- **隐私安全与内购体系**: 100% Offline · Zero Cloud · Safe Trash Staging (30-Day Recovery) · EXIF/GPS Share Scrub · StoreKit 2

## 对应技术拆解博客

- [iOS 18 Vision 美学评分实战：为什么不能直接信任 isUtility，以及两阶段端侧分类架构](https://bitsbyteslab.com/blog/vision-image-aesthetics-two-stage-classification.md): 结合 PhotoCleaner 离线相册质检的真实工程实现，解析 Apple Vision 的 CalculateImageAestheticsScoresRequest 评分语义与 isUtility 误报根因，给出两阶段三信号复检、人像场景多请求融合打分以及 Swift 6 端侧推理热控并发防线的完整落地代码。

## 常见问题 · FAQ

### 轻拾需要联网或登录账号吗？我的照片和视频会上传到服务器吗？

完全不需要登录账号，也绝不上传任何照片或视频。轻拾采用 100% 本机离线架构，所有图片加载、相似分组、模糊与票据筛查、4K 视频压缩、实况照片瘦身以及整理记录均在你的 iPhone 本地运行与存储，零第三方广告或统计追踪 SDK。

### 左划删除会直接永久清空照片吗？如果不小心划错怎么办？

不会直接永久删除。轻拾采用三重防误删保护：轻划时支持一键「撤销」立即恢复；所有待删照片会先暂存在「待删除回收站」中供你按体积/类型集中复核；即使最终确认清理，也是交由 iOS 系统相册移入「最近删除」相簿保留 30 天，且默认对已收藏（红心）照片提供二次确认保护。

### 压缩 4K 视频或将实况照片转为静态照后，拍摄时间和地点会丢失吗？

不会。轻拾在压缩大视频或将实况照片转为静态照时，会保留原始的拍摄日期、地理位置与基础元数据，并在完成保存后由你确认处理原文件，既能显著释放数 GB 存储空间，又不打乱系统相册的时间轴顺序。

### 免费版包含哪些功能？PhotoCleaner Pro 的订阅与终身买断如何计费？

核心按月轻划整理、相册快速归类、待删除回收站、收藏保护、分享抹除敏感元数据以及每月基础瘦身与筛查体验均可免费使用。PhotoCleaner Pro 通过 Apple 原生 StoreKit 2 提供年度订阅（符合条件的新用户享 3 天免费试用）、月度订阅与一次性终身买断，解锁无限制视频与实况瘦身及全库扫描，订阅可随时在系统设置 → Apple 账户 → 订阅中取消。

## 隐私政策 · Privacy Policy

- 生效日期: 2026-12-20
- Standalone URL: https://bitsbyteslab.com/apps/photocleaner/privacy/

轻拾（PhotoCleaner）坚持“100% 本机离线处理、零账号注册、零数据收集、零云端上传、零第三方追踪”的隐私设计原则。你的所有照片、视频与整理记录始终留在你的 iPhone 本地。

### 1. 100% 本机离线处理与零数据收集

轻拾无需注册账号，不集成任何第三方广告、统计分析、崩溃追踪或用户画像 SDK，不收集、不存储、不传输、不出售也不向任何第三方共享任何个人身份信息、照片/视频内容、使用遥测或设备标识符。所有相册扫描、相似照片分组、模糊与票据识别、视频压缩及实况照片瘦身均 100% 在你的 iPhone 本地离线完成，绝不上传至任何远端服务器。

### 2. 相册权限按需最小化使用

本应用仅请求照片图库读写权限（NSPhotoLibraryUsageDescription），用于在本地展示你的照片与视频、将照片归类到指定相册、保存压缩/瘦身后的媒体文件以及在你明确确认后将选定项目移入系统「最近删除」。本应用完全兼容 iOS「部分照片访问（Limited Library）」模式，你可随时在系统设置中调整或撤销相册权限。

### 3. 本地沙盒数据存储与元数据保护

你的整理状态、最近使用的相册、待删除队列索引、清理统计数据与偏好设置仅存储在本地应用沙盒的 SwiftData 数据库与 UserDefaults 中，卸载应用即全部清除。本应用亦提供「分享时自动抹除 GPS 与 EXIF 敏感元数据」选项，帮助你保护拍摄地点与设备隐私。

### 4. 安全删除与系统回收站机制

轻拾不会在未经你明确确认的情况下修改或删除系统相册中的任何照片。所有批量清理操作均须经由你复核并点击系统授权弹窗，被清理项目由 iOS 系统照片移入「最近删除」并保留 30 天。

### 5. App 内购买与 Apple 账单处理

当你通过 Apple 原生 StoreKit 2 购买、试用或恢复 PhotoCleaner Pro（年度订阅、月度订阅或终身买断）时，支付结算、订阅状态验证与收据校验完全由 Apple App Store 处理。开发者无法获取你的 Apple 账户凭据、支付卡号或账单地址。

### 6. 政策更新与联系方式

若因功能更新或合规要求修订本隐私政策，最新版本将同步更新于本页面及应用内离线「设置 → 隐私政策」中并注明生效日期。如有任何隐私相关问题，请发邮件至 twn39@163.com 联系开发者。

## 使用条款 · Terms of Use

- 生效日期: 2026-12-20
- Standalone URL: https://bitsbyteslab.com/apps/photocleaner/terms/

下载、安装或使用轻拾（PhotoCleaner）即表示你同意遵守以下使用条款以及 Apple 官方标准许可应用程序最终用户许可协议（Standard EULA：https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）。

### 1. 软件许可与使用范围

轻拾（PhotoCleaner）依据 Apple 标准许可应用程序最终用户许可协议（Standard EULA，https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）以许可而非出售的方式向你提供，仅限你在受支持的 iOS 设备上用于合法的个人照片与视频整理及空间优化。未经开发者书面授权，不得对应用进行反向工程、再分发或冒用品牌标识。

### 2. 免费功能、Pro 自动续费订阅与终身买断条款

轻拾免费提供核心按月轻划整理、相册归类、安全待删除回收站、收藏保护及每月基础瘦身/筛查额度。PhotoCleaner Pro 通过 StoreKit 2 提供三种方案：（a）年度 Pro 自动续费订阅（符合条件的新用户享 3 天免费试用）；（b）月度 Pro 自动续费订阅；（c）终身 Pro 买断（非消耗型一次性付费，永久有效且无自动续费）。自动续费订阅费用将在确认购买或免费试用期结束时从你的 Apple ID 账户扣取，若在试用期结束前购买订阅，未使用的试用部分将自动失效；除非在当前周期结束前至少 24 小时取消，订阅将在周期结束前 24 小时内自动续费，你可随时在 iOS「系统设置 → Apple 账户 → 订阅」中管理或取消。所有付款、续费与退款均由 Apple App Store 统一处理。

### 3. 媒体删除、压缩与用户核对责任

在使用批量删除、视频压缩或实况照片转静态功能前，请你仔细核对待处理项目及导出效果。确认删除后，项目将移入 iOS 系统相册「最近删除」保留 30 天，逾期将由 iOS 系统永久清除；对特别珍贵的照片与视频，建议提前通过 iCloud 或其他方式做好备份。

### 4. 端侧识别结果说明

相似照片分组、模糊失焦评分与票据/信息截图分类均由本机 Vision 框架自动计算生成，仅作为辅助整理建议，不保证 100% 符合个人主观审美或分类预期，最终保留或删除决定始终由你本人做出。

### 5. 免责声明与责任限制

本应用按“现状（AS IS）”提供，且出于隐私保护不提供云端备份服务。在适用法律允许的最大范围内，开发者不对因用户误删并清空系统「最近删除」、设备故障或卸载应用造成的数据损失，或因使用本应用产生的任何间接、附带或衍生损失承担责任。

### 6. 知识产权与技术支持

轻拾（PhotoCleaner）应用代码、界面设计、品牌图标与文档版权归 Weinan Tang（bitsbyteslab）所有，Copyright © 2026 Weinan Tang，保留所有权利。Apple、iPhone、iOS、PhotoKit、Vision 与 App Store 为 Apple Inc. 的注册商标。如需技术支持或条款咨询，请联系 twn39@163.com。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- 联系支持邮箱: twn39@163.com
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/photocleaner/id6849510458
