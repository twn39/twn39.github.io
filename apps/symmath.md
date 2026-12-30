# SymMath — 代数科学计算器

> 通过 Swift 原生 C++ 互操作驱动 SymEngine 的 Apple 跨平台符号代数计算器与函数绘图仪

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/symmath.md)
- Canonical URL: https://bitsbyteslab.com/apps/symmath/
- App Store: https://apps.apple.com/cn/app/symmath-%E4%BB%A3%E6%95%B0%E7%A7%91%E5%AD%A6%E8%AE%A1%E7%AE%97%E5%99%A8/id6765642699
- Platform: iOS & macOS | Version: v1.2.3 | Bundle ID: com.curry.tang.SymMath
- Core Stack: Swift/C++ Interop · SymEngine · SwiftTexMath

---

## 产品概览与核心特性

将高性能计算机代数系统（CAS）带入 iOS 与 macOS。支持精确根式与三角恒等化简（如 √8 = 2√2）、多元偏导微积分、多项式精确代数求根、矩阵运算，并以经典 Latin Modern 字体实时渲染原生 LaTeX 公式。

- 基于 Swift 5.9+ 原生 C++ 互操作封装 SymEngineKit，零胶水层安全暴露符号表达式与稠密矩阵
- 通过 SwiftTexMath 实现出版级 LaTeX 数学公式实时排版，搭配专属三角/双曲/微积分快捷键盘
- 内置基于 Swift Charts 的自适应缩放函数曲线绘制引擎与高容错语法安全求值器

## 工程架构规格 · Technical Spec

- **跨语言互操作**: Native Swift C++ Interop (.interoperabilityMode(.Cxx))
- **符号代数内核**: SymEngineKit (Exact Symbolic Roots, Calculus & Matrices)
- **数学排版与绘图**: SwiftTexMath (Latin Modern LaTeX) + Swift Charts

## 常见问题 · FAQ

### SymMath 支持哪些平台与符号代数内核？

SymMath 原生支持 iOS 与 macOS，底层通过 Swift 5.9+ 原生 C++ 互操作直接封装 SymEngineKit（CAS），无中间胶水层。

### 支持哪些符号计算与可视化能力？

支持精确根式与三角恒等化简、多元偏导微积分、多项式精确求根、稠密矩阵运算，并结合 SwiftTexMath（Latin Modern LaTeX）与 Swift Charts 进行公式排版和自适应函数曲线绘图。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/symmath-%E4%BB%A3%E6%95%B0%E7%A7%91%E5%AD%A6%E8%AE%A1%E7%AE%97%E5%99%A8/id6765642699
