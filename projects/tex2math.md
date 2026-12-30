# tex2math (twn39/tex2math)

> 极速、零拷贝、高容错的 Rust LaTeX 数学公式转原生 MathML 编译器与 CLI

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects/tex2math.md)
- Canonical URL: https://bitsbyteslab.com/projects/tex2math/
- Repository: https://github.com/twn39/tex2math
- Full Docs: https://bitsbyteslab.com/tex2math/
- Version: v2.5.0 | License: LGPL-3.0 | Stars: 0 | Forks: 0
- Runtime Platform: Rust 1.70+ · CLI · WebAssembly (Browser / Node.js)
- 环境要求: Rust ≥ 1.70（安装 CLI：cargo install tex2math --features cli）

---

## 快速安装 · Quick Install

- `cargo add tex2math`
- `git clone https://github.com/twn39/tex2math.git`

## 技术规格 · Technical Spec

- **解析与语义管线**: winnow Slice Zero-Copy AST (Cow<str>) · DepthGuard · 450+ Symbol Registry
- **输出标准与容错**: MathML Core Native XML (0 Client JS) · Pluggable MathSink · <merror> Recovery
- **分发目标**: Rust Crate (crates.io) · Standalone CLI (--preview / --html) · WASM / npm

## 项目介绍

`tex2math` 是一个纯 **Rust** 编写的 LaTeX 数学公式到原生 **MathML Core** 编译器，提供 Rust Crate、独立 CLI 以及 WebAssembly / npm 产物（本站技术博客中的所有数学公式均由 `tex2math` 在 Astro 构建阶段直接预编译为原生 MathML）。

它的架构遵循清晰的四段式编译管线：

```text
LaTeX &str → winnow 组合子解析 → 借用 AST (Cow<str>) → 语义折叠 (sema) → 堆迭代 MathML 渲染
```

- **切片零拷贝解析**：基于 `winnow` 解析器组合子构建完整数学 AST，叶子节点采用 `Cow<'s, str>` 直接借用输入切片或 450+ 内置符号表，避免正则解析在 `\sqrt{\frac{a}{b}}` 等多层嵌套下失效。
- **前端零 JS 负担**：默认输出 **MathML Core** 友好标签，支持行内/块级极限、多列 `align`/`array`、自适应 `\left...\right` 与张量前标 `\prescript`。
- **防栈溢出与可插拔输出**：采用堆迭代渲染器与 `DepthGuard` 防御恶意深层嵌套，并通过 `MathRenderer` / `MathSink` 支持向任意 `fmt::Write` 流式输出。

## 基本使用方法

### 1. Rust Library API

在 `Cargo.toml` 中添加 `tex2math = "2.5"` 后，通过 `convert()` 一步完成编译，或用 `parse()` 获取借用 AST：

```rust
use tex2math::{convert, parse, ConvertOptions, ParseOptions, UnknownCommandPolicy};

fn main() {
    // 块级公式一步转原生 MathML
    let mathml = convert(
        r"\underbrace{a+b}_{=X} \times \mathbf{R}",
        &ConvertOptions::display(),
    )
    .expect("convert");
    println!("{mathml}");

    // 零拷贝解析 AST（按需调用 into_owned() 脱离输入生命周期）
    let ast = parse(r"x^2 + y^2", &ParseOptions::default()).unwrap();
    let _owned = ast.into_owned();

    // 将未知命令严格转为 <merror>
    let opts = ConvertOptions {
        parse: ParseOptions {
            unknown_command: UnknownCommandPolicy::Error,
            ..Default::default()
        },
        wrap_math: false,
        ..Default::default()
    };
    let _ = convert(r"\notreal{x}", &opts);
}
```

### 2. CLI 命令行编译与浏览器即时预览

```bash
# 安装独立 CLI
cargo install tex2math --features cli

# 输出原生 MathML 或块级公式
tex2math "\frac{-b \pm \sqrt{b^2 - 4ac}}{2a}"
tex2math --display "\sum_{i=1}^n x_i"

# 一键在浏览器打开深色预览页，或导出独立 HTML
tex2math -p "\int_{-\infty}^\infty e^{-x^2} \, dx = \sqrt{\pi}"
tex2math --html "\sum_{n=1}^\infty \frac{1}{n^2} = \frac{\pi^2}{6}" > formula.html
```

### 3. WebAssembly / Node.js 调用

```javascript
import init, { convert_to_mathml } from "tex2math";

await init(); // Node.js 下为空操作，浏览器中初始化 .wasm
const mathml = convert_to_mathml("\\frac{1}{2}");
```

## 常见问题 · FAQ

### 相比 KaTeX / MathJax，tex2math 的定位区别是什么？

KaTeX 和 MathJax 通常需要在客户端加载 JS 运行时与自定义字体/样式表；tex2math 在构建期或服务端直接将 LaTeX 编译为符合 MathML Core 标准的语义化 XML，由现代浏览器（Chrome 109+、Safari、Firefox）原生零 JS 渲染，适合静态站、SSR 与边缘 WASM 环境。

### 遇到不完整或未知的 LaTeX 命令时会直接崩溃吗？

不会。tex2math 内置嵌套深度守卫（DepthGuard）与容错恢复机制：未闭合环境会降级输出 <merror> 并尽量挽救后续表达式，未知命令可通过 UnknownCommandPolicy 在标识符回退与报错之间切换。

## Links

- GitHub: https://github.com/twn39/tex2math
- Issues: https://github.com/twn39/tex2math/issues
- Releases: https://github.com/twn39/tex2math/releases
- Full Docs: https://bitsbyteslab.com/tex2math/
