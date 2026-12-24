# Cappuccino — 截屏神器 & AI

> 基于纯代码 AppKit、ScreenCaptureKit 与端侧视觉 AI 构建的 macOS 菜单栏截屏利器

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/cappuccino.md)
- Canonical URL: https://bitsbyteslab.com/apps/cappuccino/
- App Store: https://apps.apple.com/cn/app/cappuccino-%E6%88%AA%E5%B1%8F%E7%A5%9E%E5%A5%87-ai/id6792465311?mt=12
- Platform: macOS | Version: v1.3.0 | Bundle ID: com.curry.tang.Cappuccino
- Core Stack: AppKit · ScreenCaptureKit · Vision OCR & AI
- Homebrew Cask: `brew install --cask twn39/apps/cappuccino`

---

## 产品概览与核心特性

摒弃一切 Storyboard/XIB 历史包袱，以 100% 纯代码 AppKit 与 Swift 6 完整数据竞争检查（Strict Concurrency Complete）打造。集区域捕捉、滚动长截图拼接、贴图钉选、矢量标注、端侧 OCR 与多语种 AI 翻译于一体。

- 全链路 Actor 隔离与 autoreleasepool 精细内存池控制，常驻菜单栏极低内存占用
- 基于 ScreenCaptureKit 的高帧率 Retina 窗口捕获与自适应特征点长截图无缝拼接（ImageMerge）
- 集成 Apple Vision 离线文字识别、智能视觉问答/翻译以及原生矢量标注编辑器

## 工程架构规格 · Technical Spec

- **原生桌面框架**: Pure Programmatic AppKit (Zero Storyboard/XIB)
- **并发安全等级**: SWIFT_STRICT_CONCURRENCY = complete (Actor-Isolated)
- **采集与视觉引擎**: ScreenCaptureKit + Scroll Merge + Vision OCR / AI

## 对应技术拆解博客

- [PP-OCRv6 迁移至 Apple Core ML 实战：图改写、数值审计与反直觉调优](https://bitsbyteslab.com/blog/ppocrv6-coreml-migration.md): 记录 macOS 截图工具 Cappuccino 将 PP-OCRv6 从 ONNX Runtime 迁移至 Core ML 的工程复盘：解决 SAME_UPPER 填充溢出与 SVTR 动态宽度固化，以 FP16 将模型体积减半至 14.8 MB，并通过实测推翻 EnumeratedShapes 与 .all 默认配置。

## 常见问题 · FAQ

### Cappuccino 支持哪些 macOS 版本与安装渠道？

支持 macOS 15+，可通过 Mac App Store 直接安装，或通过 Homebrew Cask（brew install --cask twn39/apps/cappuccino）获取。

### 截屏、OCR 与滚动长截图采用什么原生技术实现？

采用 100% 纯代码 AppKit 与 Swift 6 完整严格并发检查，基于 ScreenCaptureKit 捕获高帧率 Retina 窗口，结合自适应特征点拼接与端侧 Apple Vision 离线 OCR。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/cappuccino-%E6%88%AA%E5%B1%8F%E7%A5%9E%E5%A5%87-ai/id6792465311?mt=12
