# Espresso — 真实色彩胶片相机

> 基于 Metal 3D LUT 实时渲染与场景线性 Bayer RAW 显影的专业胶片模拟相机

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/espresso.md)
- Canonical URL: https://bitsbyteslab.com/apps/espresso/
- App Store: https://apps.apple.com/cn/app/espresso-%E7%9C%9F%E5%AE%9E%E8%89%B2%E5%BD%A9%E8%83%B6%E7%89%87%E7%9B%B8%E6%9C%BA/id6802915035
- Platform: iOS | Version: v1.7.18 | Bundle ID: com.curry.tang.espresso
- Core Stack: Swift 6 · Metal 3D LUT · Bayer RAW · CoreML ANE

---

## 产品概览与核心特性

将严谨色彩科学（Bradford / CAT16 色适应、OETF 曲线、卤化高光溢出 Halation 与物理颗粒模型）注入 iOS 实时取景器与 Metal 计算着色器成片管线，还原富士、柯达、徕卡与理光经典胶片质感。

- 实时 MTKView Metal 渲染管线与后台 Actor 隔离的 Metal Compute 全分辨率暗房成片引擎
- 自研无 UI 依赖色彩数学核心包 EspressoCore（支持单帧 Bayer RAW 与 Apple ProRAW 线性解码）
- 集成 CoreML ANE 2x 神经超分（PiperSR-2x）、相机控制扩展（Camera Control）与暗房画框排印引擎

## 工程架构规格 · Technical Spec

- **色彩与渲染管线**: Metal 3D .cube LUT Render + Compute Shaders
- **底片显影引擎**: Scene-Referred Bayer CFA & Apple ProRAW Linear
- **端侧神经网络**: CoreML ANE PiperSR-2x Telephoto Super-Resolution

## 对应技术拆解博客

- [跨相机同色异谱（Cross-Camera Metamerism）科学量化与可视化分析](https://bitsbyteslab.com/blog/cross-camera-metamerism-analysis.md): 基于 CIE 1931 2° 标准观察者、CIEDE2000、ISO 17321 SMI 与 Vora–Trussell 子空间测度，系统量化 iPhone Pro 传感器与 Fujifilm、Sony、ARRI 专业相机之间的同色异谱残差与窄带 LED 色相边界。
- [胶片光学泛光（Bloom）架构解析：米氏散射建模、Metal 金字塔与 EDR 线性管线](https://bitsbyteslab.com/blog/film-bloom-optical-diffusion-architecture.md): 解析 iOS 胶片相机 Espresso 的光学泛光（Bloom）架构：以 Cauchy-Lorentzian 幂律重尾复刻黑柔滤镜，在 Apple Silicon Metal 上构建 11 级 FP16 原地金字塔与 Bridge-Fine 混合，并论证 Pre-LUT EDR 场景线性管线的物理必要性。
- [Apple ProRAW 胶片显影参数标定：破除 Smart HDR 双重压缩与 EV100 三级分级策略](https://bitsbyteslab.com/blog/proraw-film-tone-calibration.md): 基于 13 组 48 MP ProRAW 实拍样本与 5 类胶片 LUT 端到端评测，量化剖析 CIRAWFilter 默认 boost=1.0 / ltm=1.0 引发的双重压缩与空间 HDR 扭曲，并给出 B3-NightAdapt 自适应曲线与三级意图分级落地实现。

## 常见问题 · FAQ

### Espresso 支持哪些平台与 RAW 格式？

Espresso 为原生 iOS 应用，底层 EspressoCore 支持单帧 Bayer CFA RAW 与 Apple ProRAW 的场景线性解码。

### 实时胶片色彩模拟管线是如何工作的？

采用 Bradford / CAT16 色适应、OETF 曲线与 Metal 3D .cube LUT 实时取景渲染，成片阶段由后台 Actor 隔离的 Metal Compute 着色器与 CoreML ANE PiperSR-2x 2x 超分协同完成。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/espresso-%E7%9C%9F%E5%AE%9E%E8%89%B2%E5%BD%A9%E8%83%B6%E7%89%87%E7%9B%B8%E6%9C%BA/id6802915035
