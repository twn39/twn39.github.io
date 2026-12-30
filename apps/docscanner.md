# 清笺 — 离线 PDF 文档扫描仪

> 100% 纯离线端侧 AI 文档扫描仪：集成 10 款本地 CoreML 模型，集曲面展平、去影去手写、50 语种 OCR 与多格式导出于一体

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/docscanner.md)
- Canonical URL: https://bitsbyteslab.com/apps/docscanner/
- App Store: https://apps.apple.com/cn/app/docscanner/id6846714280
- Platform: iOS | Version: v1.0 | Bundle ID: com.curry.tang.DocScanner
- Core Stack: Swift 6 · 10 CoreML ANE/GPU Models · Metal · GRDB WAL · CJK FTS5

---

## 产品概览与核心特性

「清笺」是一款专为追求效率与隐私的用户打造的纯离线原生 iOS 文档扫描仪。无需注册账号、不依赖网络、绝不上传云端——从相机实时边缘检测、透视矫正、曲面书页展平、深度去阴影、试卷去手写与屏幕去摩尔纹，到 50 种语言离线 OCR、版面结构解析、表格转 Excel (.xlsx)、公式转 LaTeX 与版面还原转 Word (.docx)，全部在你的 iPhone 本地高速完成。内置像素级真涂抹脱敏（永久免费，自动剥离 EXIF/GPS 并清除被遮盖区域的隐藏 OCR 文本）以及一站式 PDF 工具箱（无水印可搜索 PDF、合并拆页、压缩加密、防盗水印、手写电子签名与高清长图拼接）。基础扫描、滤镜、单页 OCR、涂抹脱敏、1:1 A4 证件拼版及无水印 PDF 导出永久免费；免费用户默认获赠 10 次 Pro 高级功能完整体验，清笺 Pro 提供年度订阅（新用户享 7 天免费试用）与一次性终身买断，均支持 Apple 家人共享。

- 统一内存治理架构（MLResourceCoordinator + 2-slot LRU 驱逐）调度 10 款端侧 CoreML 模型，充分发挥 Apple Neural Engine 与 Metal GPU 算力
- 全链路纸面修复引擎：支持 ArbDR 曲面书页展平、DocShadow/GCDRNet 深度去阴影、DocUnfold 试卷去手写、Freqformer 去摩尔纹、LaMa 智能消除与 PiperSR 2x 高清打印超分
- 端侧结构化文档理解：集成 PP-OCRv6 50 语种识别、PP-DocLayoutV4 25 类版面与阅读顺序解析、PP-FormulaNet 公式转 LaTeX，离线直出可编辑 Word (.docx) 与 Excel (.xlsx)
- 像素级真脱敏与本地优先隐私：GRDB SQLite WAL + 自研 cjkfts5 全文检索、钥匙串隐私锁，脱敏与智能消除同步清除 EXIF/GPS 与被遮盖 OCR 文本，杜绝信息泄露

## 工程架构规格 · Technical Spec

- **端侧神经网络矩阵**: 10 Local Models (ArbDR · DocShadow · DocUnfold · Freqformer · PP-OCRv6 · LaMa · PiperSR · PP-DocLayoutV4 · PP-FormulaNet)
- **本地存储与全文检索**: GRDB SQLite WAL + Embedded cjkfts5 Tokenizer + Disk-Streaming Asset Store
- **真脱敏与多格式导出**: Pixel-Baked Redaction (EXIF/OCR Scrub) · Searchable PDF · DOCX · XLSX · LaTeX · StoreKit 2

## 常见问题 · FAQ

### 清笺需要联网或注册账号吗？扫描的合同和证件会上传到服务器吗？

完全不需要账号，也绝不上传任何文档。所有 10 款 CoreML 神经网络模型、Metal 图像管线、50 语种 OCR、版面与公式识别以及 PDF/Word/Excel 导出均 100% 在你的 iPhone 本地离线运行，文档与手写签名仅保存在本机应用沙盒目录中。

### 免费版包含哪些功能？清笺 Pro 的订阅与买断方案如何计费？

基础扫描切边、常用滤镜、单页离线 OCR、像素级真涂抹脱敏、1:1 A4 证件拼版以及无水印可搜索 PDF 导出与合并拆页永久免费，且每位免费用户默认获赠 10 次 Pro 高级功能完整体验。清笺 Pro 通过 Apple 原生 StoreKit 2 提供「年度订阅（符合条件的新用户享 7 天免费试用）」与「一次性终身买断」两种方案，均支持 Apple 家人共享，订阅可随时在系统设置 → Apple 账户 → 订阅中取消。

### 涂抹脱敏和智能消除为什么称为“像素级真脱敏”？

普通 PDF 标注工具往往只在原图上方叠加一层可移除的黑色矩形，底层文字依然可复制或被检索。清笺在保存脱敏或 LaMa 智能消除结果时，会直接将遮盖与修复结果永久重绘到像素中、剥离 EXIF 与 GPS 位置元数据，并同步剔除被遮盖区域的 OCR 文本框，确保敏感信息不会残留在可搜索 PDF 文本层或本地全文索引中。

### 端侧运行 10 个 AI 模型会不会导致 iPhone 内存溢出或卡顿？

不会。应用内置 MLResourceCoordinator 集中内存治理器，严格执行 2 槽位 LRU 常驻上限、可用内存阈值监控、系统内存压力监听与后台自动裁剪，并对多页批量 OCR、批量滤镜、长图拼接与 PDF 导出采用基于磁盘流式读取的逐页 autoreleasepool 释放机制，确保长文档处理稳定流畅。

## 隐私政策 · Privacy Policy

- 生效日期: 2026-12-14
- Standalone URL: https://bitsbyteslab.com/apps/docscanner/privacy/

清笺（DocScanner）坚持“100% 本地离线处理、零数据收集、零云端上传、零第三方追踪”的隐私设计原则。你的所有扫描文档、识别结果、手写签名与检索索引均仅保存在你的 iPhone 本地应用沙盒内。

### 1. 完全本机离线处理与零数据收集

清笺不要求注册账号，不集成任何第三方广告、统计分析、崩溃追踪或行为画像 SDK，不收集、不存储、不传输、不出售也不向任何第三方共享任何个人身份信息、文档内容、使用遥测或设备标识符。所有扫描增强、曲面展平、去阴影、去手写、去摩尔纹、智能消除、文字/版面/公式识别、条码识别及 PDF/Word/Excel 导出均在你的设备本地离线完成，绝不会向任何远端服务器上传你的文件或图片。

### 2. 相机、相册与通讯录权限按需使用

本应用仅在你主动触发相关功能时请求系统权限：相机权限（NSCameraUsageDescription）用于实时识别文档边缘与拍摄扫描；相册读写权限（NSPhotoLibraryUsageDescription / NSPhotoLibraryAddUsageDescription）用于导入已有图片或将扫描结果保存至相册；通讯录权限（NSContactsUsageDescription）仅在你点击将扫描识别出的名片保存为联系人时使用。你可以随时在 iOS 系统设置中撤销任何权限。

### 3. 本地沙盒存储与系统钥匙串隐私锁

你的文档原图、增强后图片、手写电子签名、SQLite 数据库及 cjkfts5 全文检索索引均保存在本机受系统数据保护（Complete Until First User Authentication）机制保护的应用沙盒目录中；若你启用统一隐私锁，隐私密码仅经过安全哈希/加密存储在 iOS 系统钥匙串（Keychain）中。本应用不提供云端同步服务，卸载应用将清除应用内全部本地数据。

### 4. 像素级真脱敏与元数据/OCR 清理

当你使用「敏感脱敏」（实黑、实白或马赛克）或「智能消除」并保存页面时，应用会将遮盖与修复结果永久重绘为位图像素，自动剥离图片中的 EXIF 与 GPS 位置等元数据，并同步清除被遮盖区域的 OCR 文本与条码记录，防止敏感内容残留在导出的可搜索 PDF 文本层或本地全文检索结果中。

### 5. App 内购买与 Apple 账单处理

当你通过 Apple 原生 StoreKit 2 购买、试用或恢复清笺 Pro（年度订阅或终身买断）时，支付结算、订阅状态验证与 Apple 家人共享授权全部由 Apple App Store 安全处理。开发者无法获取你的 Apple 账户凭据、支付卡号或账单地址。

### 6. 政策更新与联系方式

若未来因功能演进或合规要求需要修订本隐私政策，更新后的版本将同步发布于本页面及应用内「设置 → 隐私政策」中并注明生效日期。如有任何隐私相关问题或数据保护咨询，请通过电子邮件 twn39@163.com 或 GitHub（@twn39）联系开发者。

## 使用条款 · Terms of Use

- 生效日期: 2026-12-14
- Standalone URL: https://bitsbyteslab.com/apps/docscanner/terms/

下载、安装或使用清笺（DocScanner）即表示你同意遵守以下使用条款以及 Apple 官方标准许可应用程序最终用户许可协议（Standard EULA：https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）。

### 1. 软件许可与合法使用范围

清笺（DocScanner）依据 Apple 标准许可应用程序最终用户许可协议（Standard EULA，https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）以许可而非出售的方式向你提供，仅限你在受支持的 iOS 设备上用于合法的个人、学习或办公文档扫描与编辑。未经开发者书面授权，不得对应用或内置模型资源进行反向工程、再分发或冒用品牌标识。

### 2. 免费功能、Pro 自动续费订阅与终身买断条款

清笺永久免费提供基础文档扫描、滤镜、单页离线 OCR、像素级真脱敏、1:1 A4 证件拼版、无水印可搜索 PDF 导出及 PDF 合并拆页，并为免费用户默认提供 10 次 Pro 高级功能完整体验。清笺 Pro 提供两种 StoreKit 2 内购方案：（a）年度 Pro 自动续费订阅（符合条件的新用户可享 7 天免费试用）：费用将在确认购买或免费试用结束时从你的 Apple ID 账户扣取，若你在试用期结束前购买订阅，未使用的免费试用部分将自动失效；订阅将在当前周期结束前 24 小时内按当期价格自动续费，你可随时前往 iOS「系统设置 → Apple 账户 → 订阅」管理或取消自动续费；（b）终身 Pro 买断：非消耗型一次性付费，永久有效且无自动续费。两种方案均支持通过同一 Apple 账户恢复购买并支持 Apple 家人共享；所有付款、续费与退款事务均由 Apple App Store 统一处理并受其条款约束。

### 3. 用户内容合规责任

你对通过本应用扫描、编辑、脱敏、签名、导出或分享的所有文档内容承担全部法律责任。请严格遵守所在地区关于著作权、商业秘密、个人隐私保护及身份证明文件使用的适用法律法规，不得将本应用用于伪造、篡改凭证或任何违法用途。

### 4. 端侧 AI 识别与导出结果核对

本应用的文字识别（OCR）、版面还原、表格转 Excel、数学公式转 LaTeX、条码识别、名片解析及票据日期金额提取均由端侧模型自动完成，识别准确度可能受拍摄光线、纸张折痕、清晰度或复杂排版影响。在用于合同、财务、法律或考试等正式场景前，请务必人工逐项核对结果。

### 5. 纯本地数据存储、备份与免责声明

本应用按“现状（AS IS）”提供，且出于隐私保护默认不提供任何云端同步服务，请你定期导出并妥善备份重要文档。在适用法律允许的最大范围内，开发者不对因设备遗失、损坏、系统清理、卸载应用或忘记统一隐私密码导致的数据无法恢复，或因使用本应用产生的任何间接、附带或衍生损失承担责任。

### 6. 开源组件致谢、知识产权与联系方式

清笺集成多项端侧开源模型与工程组件，包括遵循 CC BY 4.0 协议的 ModelPiper PiperSR 等，相关开源组件的版权与许可归原作者所有。清笺应用代码、界面设计、图标与文档版权归 Weinan Tang（bitsbyteslab）所有，Copyright © 2026 Weinan Tang，保留所有权利。Apple、iPhone、iOS、Core ML、Metal 与 App Store 为 Apple Inc. 的注册商标。如需技术支持或条款咨询，请联系 twn39@163.com。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- 联系支持邮箱: twn39@163.com
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/docscanner/id6846714280
