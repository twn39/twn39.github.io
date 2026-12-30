# 开源项目矩阵 — bitsbyteslab

> 每个仓库均配有架构设计文档与对应的深度技术拆解博客，代码与思想双向溯源。

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects.md)
- Canonical URL: https://bitsbyteslab.com/projects/
- GitHub: https://github.com/twn39

---

## twn39/pylibheif (v1.23.1)

- Project Page: https://bitsbyteslab.com/projects/pylibheif/ (Markdown: https://bitsbyteslab.com/projects/pylibheif.md)
- Category: Image Codec · 图像编解码
- Primary Language: Python | License: LGPL-3.0 | Stars: 1
- Repository: https://github.com/twn39/pylibheif
- Docs: https://bitsbyteslab.com/pylibheif/
- Summary: 基于 nanobind 构建的高性能 libheif (HEIC / AVIF / JPEG2000) Python 零拷贝绑定 — 面向现代高动态图像容器打造的 C++/Python 桥接库。支持通过 Python Buffer Protocol 与 NumPy 双向零拷贝共享像素平面，并提供超 300k OPS 的流式读写、Pillow 插件与命令行工具集。
- Highlights:
  * 支持生命周期解耦的只读 memoryview 零拷贝编码导出（write_to_memoryview）
  * 释放 GIL 的多线程 HEIC / AVIF / JPEG2000 编解码与 BytesIO 高吞吐流式 I/O
  * 无缝对接 NumPy 多维数组、Pillow 图像生态与 ISO 21496-1 HDR Gain Map 重建
- Install / Clone:
  * `uv add pylibheif`
  * `pip install pylibheif`
  * `git clone --recursive https://github.com/twn39/pylibheif.git`

## twn39/pyopenxlsx (v1.6.0)

- Project Page: https://bitsbyteslab.com/projects/pyopenxlsx/ (Markdown: https://bitsbyteslab.com/projects/pyopenxlsx.md)
- Category: Data Engine · 表格加速引擎
- Primary Language: Python | License: BSD-3-Clause | Stars: 4
- Repository: https://github.com/twn39/pyopenxlsx
- Docs: https://bitsbyteslab.com/pyopenxlsx/
- Summary: 基于 OpenXLSX-NX C++ 内核的高吞吐 Python Excel (.xlsx) 读写引擎 — 在保持符合直觉的 Pythonic API 的同时，由底层 C++17 OpenXLSX-NX 驱动单元格解析与序列化，相比纯 Python 实现的 openpyxl 大幅提升海量工作簿的读写速度并降低内存峰值。
- Highlights:
  * 底层 C++ 批处理读写与流式 I/O，显著超越纯 Python XML 解析方案的吞吐上限
  * 完整支持 Agile 加密文档、矢量图形、线程化批注（Threaded Comments）与自定义属性
  * 提供完备的静态类型注解（.pyi）、asyncio 异步辅助方法与跨平台预编译轮子
- Install / Clone:
  * `uv add pyopenxlsx`
  * `pip install pyopenxlsx`
  * `git clone https://github.com/twn39/pyopenxlsx.git`

## twn39/codegraph-gen (v1.8.3)

- Project Page: https://bitsbyteslab.com/projects/codegraph-gen/ (Markdown: https://bitsbyteslab.com/projects/codegraph-gen.md)
- Category: AI Agent Infra · 代码知识图谱
- Primary Language: Python | License: MIT | Stars: 0
- Repository: https://github.com/twn39/codegraph-gen
- Summary: 面向 Claude Code / Codex / Cursor 等编码 Agent 的 14 语言静态代码知识图谱与离线拓扑浏览器 — 基于 tree-sitter 静态解析 14 种编程语言符号与调用边，通过两阶段不动点类型推导与 Louvain 社区发现自动聚类逻辑组件，导出纯 Markdown 知识图谱（.codegraph/）、graph.json 与零 CDN 离线 Canvas 架构浏览器。
- Highlights:
  * 原生解析 C/C++/Rust/Go/Zig/Metal/Swift/Kotlin/Dart/C#/Python/JS/TS/OCaml 共 14 种语言
  * 自动识别 God Nodes 核心抽象、文件级循环导入与符号互调环路，并支持 CI 解析率门禁
  * 内置 Stat-First 增量缓存、离线三档 Canvas 拓扑与 AGENTS.md / 斜杠命令一键接入
- Install / Clone:
  * `uv tool install codegraph-gen`
  * `pip install codegraph-gen`
  * `git clone https://github.com/twn39/codegraph-gen.git`

## twn39/yt-dlp-qt-gui (v0.7.1)

- Project Page: https://bitsbyteslab.com/projects/yt-dlp-qt-gui/ (Markdown: https://bitsbyteslab.com/projects/yt-dlp-qt-gui.md)
- Category: Desktop App · 跨平台桌面端
- Primary Language: Python | License: GPL-3.0 | Stars: 7
- Repository: https://github.com/twn39/yt-dlp-qt-gui
- Summary: 基于 PySide6-Essentials 与 yt-dlp 内核构建的轻量级跨平台流媒体下载工具 — 采用非阻塞多线程任务调度器与 SQLite 任务持久化，将音视频流探测、清晰度预设、FFmpeg 自动混流、限速、代理与浏览器 Cookies 封装为流畅的原生桌面体验，支持 macOS、Windows 与 Linux。
- Highlights:
  * UI 主线程与后台并发工作池严格解耦，多任务下载下保持 60fps 响应并持久化任务状态
  * 支持 YouTube、Bilibili、Vimeo 等上千个站点的格式探测、自动择优与 FFmpeg 音画混流
  * 内置单任务限速、HTTP/SOCKS 代理、浏览器 Cookies 导入与 curl_cffi TLS 指纹模拟
- Install / Clone:
  * `uv sync && uv run yt-dlp-qt-gui`
  * `git clone https://github.com/twn39/yt-dlp-qt-gui.git`

## twn39/OpenXLSX-NX (v1.12.3)

- Project Page: https://bitsbyteslab.com/projects/openxlsx-nx/ (Markdown: https://bitsbyteslab.com/projects/openxlsx-nx.md)
- Category: C++ Library · 文档解析内核
- Primary Language: C++ | License: BSD-3-Clause | Stars: 4
- Repository: https://github.com/twn39/OpenXLSX-NX
- Docs: https://bitsbyteslab.com/OpenXLSX-NX/
- Summary: 面向现代 C++17 安全加固与流式性能优化的下一代 .xlsx 文档引擎 — 在经典 OpenXLSX 基础上深度演进的零重型依赖 C++17 核心库。集成 LLVM libFuzzer 模糊测试加固、支持 120+ 函数的 AST 公式求值引擎、O(1) 样式哈希去重与零拷贝流式读写管线。
- Highlights:
  * 通过 LLVM libFuzzer 持续模糊测试与 ASan/UBSan 零内存泄漏验证的企业级安全边界
  * 内置 XLFormulaEngine（120+ Excel 函数）、O(1) 样式去重与带样式的 O(1) 内存流式写入
  * 兼容原版 OpenXLSX::OpenXLSX CMake Target，并作为 pyopenxlsx 的底层高性能内核
- Install / Clone:
  * `cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j8`
  * `git clone https://github.com/twn39/OpenXLSX-NX.git`

## twn39/tex2math (v2.5.0)

- Project Page: https://bitsbyteslab.com/projects/tex2math/ (Markdown: https://bitsbyteslab.com/projects/tex2math.md)
- Category: Compiler & Typesetting · 公式编译器
- Primary Language: Rust | License: LGPL-3.0 | Stars: 0
- Repository: https://github.com/twn39/tex2math
- Docs: https://bitsbyteslab.com/tex2math/
- Summary: 极速、零拷贝、高容错的 Rust LaTeX 数学公式转原生 MathML 编译器与 CLI — 基于 winnow 解析器组合子构建切片零拷贝数学 AST，并结合 450+ KaTeX 级符号字典直接输出符合 MathML Core 标准的原生 XML —— 无需客户端加载庞大 JS 公式运行时即可渲染复杂嵌套公式。
- Highlights:
  * 基于 winnow 的切片零拷贝 AST（Cow<str> 叶子节点），精准处理嵌套分式、矩阵与 align 环境
  * 输出 Chrome 109+ / Safari / Firefox 原生直出的语义化 MathML Core，前端 0 JS 负担
  * 同时支持 Rust 库、自带浏览器预览的 CLI 以及 WebAssembly / Node.js 边缘编译（本站即采用此内核）
- Install / Clone:
  * `cargo add tex2math`
  * `git clone https://github.com/twn39/tex2math.git`
