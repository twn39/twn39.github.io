# CoreHUD — Mac 系统性能悬浮监控

> 基于 Swift 6 与零分配 Rust 遥测内核打造的轻量级 macOS 桌面悬浮与菜单栏硬件监控工具

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/corehud.md)
- Canonical URL: https://bitsbyteslab.com/apps/corehud/
- App Store: https://apps.apple.com/cn/app/corehud/id6842302319?mt=12
- Platform: macOS | Version: v1.0 | Bundle ID: com.curry.tang.CoreHUD
- Core Stack: Swift 6 · Rust C FFI · AppKit NSPanel · Metal 3 · StoreKit 2

---

## 产品概览与核心特性

专为 macOS 15+ 与 Apple Silicon 打造的原生实时硬件监控 HUD。底层通过零堆分配 Rust 静态库经由 C FFI 采集 sysctl、Mach、IOKit 与 Metal 3 公开系统指标，上层以 AppKit 非抢占式浮动 NSPanel 与 SwiftUI 呈现桌面悬浮卡片及菜单栏实时状态，覆盖 CPU P-Core/E-Core 核心矩阵、Metal 3 GPU 与 Renderer/Tiler 管线、统一显存（VRAM）、内存压力与 Swap、网络实时吞吐及 APFS 多卷磁盘 I/O。严格运行于 Mac App Store 沙盒内，零后台提权守护进程、零联网权限、绝不扫描其他应用进程。基础概览卡片、菜单栏实时监控、明暗双主题与自定义刷新率永久免费；CoreHUD Pro 提供一次性买断永久解锁（支持家人共享、零订阅），开启 5 个独立硬件详情面板、Mini HUD 迷你模式与磁吸边缘对齐。

- 零堆分配 Rust 遥测引擎（crates/corehud_core）通过 C FFI 对接 Swift 6，就地差量更新避免高频轮询开销
- 原生 Metal 3 GPU 监控与单遍 Metal Canvas 绘图，实时呈现 P-Core/E-Core 逐核负载、Renderer/Tiler 与统一 VRAM
- 模块化浮动 NSPanel 架构：支持独立拆分的 CPU/GPU/内存/网络/磁盘面板、Mini HUD 迷你模式与窗口磁吸对齐
- 100% 符合 Mac App Store 沙盒与隐私规范：纯离线运行、零第三方 SDK、零进程扫描，内置 8 国语言与明暗双主题

## 工程架构规格 · Technical Spec

- **原生遥测内核**: Zero-Allocation Rust Static Library via C FFI (sysctl · Mach · IOKit)
- **图形与 GPU 监测**: Metal 3 GPU + Renderer/Tiler + Unified VRAM · Single-Pass Metal Canvas
- **交互与合规分发**: Swift 6 · AppKit NSPanel + SwiftUI · Mac App Store Sandbox · StoreKit 2

## 常见问题 · FAQ

### CoreHUD 支持哪些 macOS 版本与机型？需要安装额外后台服务或内核扩展吗？

CoreHUD 原生支持 macOS 15 及以上版本，针对 Apple Silicon 深度优化并兼容 Intel Mac。应用 100% 运行在 Mac App Store 官方沙盒内，仅调用 sysctl、Mach、IOKit 与 Metal 公开接口，无需安装任何外部 Helper 守护进程、Root 权限或内核扩展。

### 免费版与 CoreHUD Pro 有什么区别？是订阅制吗？

非订阅制。免费版永久提供系统概览 HUD 悬浮窗、菜单栏实时监控、Bright Sky 浅色与 Deep Slate 深色双主题、自定义刷新率（0.5s / 1s / 2s / 5s）及 8 种界面语言；CoreHUD Pro 为基于 StoreKit 2 的一次性终身买断（支持家人共享），解锁 5 个独立硬件详情面板（CPU、GPU、内存、网络、磁盘）、Mini HUD 迷你悬浮模式以及多窗口磁吸对齐。

### 为什么采用 Rust + Swift 6 混合架构？对系统资源占用如何？

底层硬件采样由零堆分配的 Rust 静态库通过 C FFI 完成，配合 Swift 侧的就地差量快照更新与单遍 Metal Canvas 渲染，避免在每秒刷新循环中产生额外堆分配和冗余 SwiftUI 视图失效，确保在长时间驻留桌面或菜单栏时保持极低的 CPU 与能耗占用。

### CoreHUD 会收集用户数据或扫描电脑上运行的其他软件吗？

完全不会。CoreHUD 不具备网络访问权限、不集成任何第三方统计或崩溃追踪 SDK，也绝不调用进程遍历接口读取其他应用的 PID、内存或活动信息。所有硬件指标均在本地内存中实时采样并即时渲染，绝不离开你的 Mac。

## 隐私政策 · Privacy Policy

- 生效日期: 2026-12-03
- Standalone URL: https://bitsbyteslab.com/apps/corehud/privacy/

CoreHUD 坚持“零数据收集、100% 本地离线运行、零进程扫描”的隐私设计原则。本应用严格运行在 macOS App Sandbox 沙盒环境内，无联网权限，不收集、不存储、不传输也不共享任何个人数据。

### 1. 零数据收集

CoreHUD 不收集、不存储、不传输、不出售也不向任何第三方共享任何个人身份信息、使用行为分析、遥测上报、崩溃日志、IP 地址或设备标识符。

### 2. 100% 本地离线硬件采样

所有 CPU、Metal 3 GPU、统一显存、内存压力与 Swap、热状态、磁盘 I/O 及网络接口吞吐指标，均仅通过 macOS 公开系统 API（sysctl、Mach、IOKit 与 Metal）在你的 Mac 本地内存中实时采样并展示，绝不会写入远端服务器或离开你的设备。

### 3. 严格 App Store 沙盒与零进程扫描

CoreHUD 严格运行在 macOS App Sandbox 沙盒中，不包含网络客户端/服务端权限、不包含任何第三方追踪或广告 SDK，且绝不扫描、枚举或读取设备上其他应用程序的进程列表、窗口内容或用户活动。

### 4. 仅保存在本机的偏好设置

应用仅通过 macOS 本地 UserDefaults 在你的设备上保存界面与使用偏好（包括外观主题、界面语言、刷新频率、面板显示开关及窗口停靠坐标），这些配置完全受本地系统控制，卸载应用或清除偏好即可移除。

### 5. App 内购买与 Apple 账单处理

当你通过 Apple 原生 StoreKit 2 购买或恢复 CoreHUD Pro（一次性买断）时，支付结算、票据校验与家人共享授权全部由 Apple App Store 安全处理。开发者无法获取你的 Apple 账户信息、支付卡号或账单地址。

### 6. 政策更新与联系方式

若未来因功能或合规要求需要修订本隐私政策，更新后的版本将同步发布于本页面及应用内“关于 → 隐私政策”中，并注明生效日期。如有任何隐私相关问题，请通过电子邮件 twn39@163.com 或 GitHub（@twn39）联系开发者。

## 使用条款 · Terms of Use

- 生效日期: 2026-12-03
- Standalone URL: https://bitsbyteslab.com/apps/corehud/terms/

下载、安装或使用 CoreHUD 即表示你同意遵守以下使用条款以及 Apple 官方标准许可应用程序最终用户许可协议（Standard EULA）。

### 1. 软件许可与使用范围

CoreHUD 依据 Apple 标准许可应用程序最终用户许可协议（Standard EULA）以许可而非出售的方式向你提供，仅限你在受支持的 macOS 设备上出于合法目的个人或商业使用。未经开发者书面授权，不得对应用进行反向工程、再分发或冒用品牌标识。

### 2. 免费功能与 CoreHUD Pro 一次性买断

CoreHUD 免费提供系统概览 HUD、菜单栏监控、明暗双主题、刷新频率调节及多语言支持。CoreHUD Pro 为非消耗型一次性买断内购项目（无自动续费订阅），支持通过同一 Apple 账户在多台 Mac 上恢复购买并支持 Apple 家人共享。所有付款、退款与账单事务均遵循 Apple App Store 服务条款。

### 3. 硬件遥测数据参考说明

CoreHUD 仅通过 macOS 公开系统接口（sysctl、Mach、IOKit 与 Metal）实时采集系统级硬件运行状态。由于不同芯片架构、macOS 版本及沙盒采样策略的客观差异，所展示的数值仅供状态参考与性能诊断辅助，不构成实验室计量精度承诺。

### 4. 免责声明与责任限制

本应用按“现状（AS IS）”提供，不作任何明示或默示的适销性、特定用途适用性或不侵权担保。在适用法律允许的最大范围内，开发者不对因安装、使用或无法使用本应用而产生的任何直接、间接、附带或衍生损失承担责任。

### 5. 知识产权与联系方式

CoreHUD 的软件代码、视觉设计、图标与文档版权归 Weinan Tang（bitsbyteslab）所有，Copyright © 2026 Weinan Tang，保留所有权利。Apple、macOS、Apple Silicon、Metal 与 App Store 为 Apple Inc. 的注册商标。如需支持或条款咨询，请联系 twn39@163.com。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- 联系支持邮箱: twn39@163.com
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/corehud/id6842302319?mt=12
