# 开源项目矩阵 — bitsbyteslab

> 每个仓库均配有架构设计文档与对应的深度技术拆解博客，代码与思想双向溯源。

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects.md)
- Canonical URL: https://bitsbyteslab.com/projects/
- GitHub: https://github.com/twn39

---

## twn39/pylibheif (v1.23.1)

- Category: Image Codec · 图像编解码
- Primary Language: Python | License: LGPL-3.0 | Stars: 1
- Repository: https://github.com/twn39/pylibheif
- Docs: https://bitsbyteslab.com/pylibheif/
- Summary: 基于 nanobind 构建的高性能 libheif (HEIC / AVIF / JPEG2000) Python 零拷贝绑定 — 面向现代高动态图像容器打造的 C++/Python 桥接库。支持通过 Python Buffer Protocol 与 NumPy 双向零拷贝共享像素平面，并提供超 300k OPS 的流式读写、Pillow 插件与命令行工具集。
- Highlights:
  * 支持生命周期解耦的只读 memoryview 零拷贝编码导出（write_to_memoryview）
  * 释放 GIL 的多线程 HEIC / AVIF / JPEG2000 编解码与 BytesIO 高吞吐流式 I/O
  * 无缝对接 NumPy 多维数组与 Pillow 图像生态，预编译跨平台独立二进制轮子
- Install / Clone:
  * `uv add pylibheif`
  * `pip install pylibheif`
  * `git clone https://github.com/twn39/pylibheif.git`

## twn39/pyopenxlsx (v1.6.0)

- Category: Data Engine · 表格加速引擎
- Primary Language: Python | License: BSD-3-Clause | Stars: 4
- Repository: https://github.com/twn39/pyopenxlsx
- Docs: https://bitsbyteslab.com/pyopenxlsx/
- Summary: 基于 OpenXLSX-NX C++ 内核的高吞吐 Python Excel (.xlsx) 读写引擎 — 在保持符合直觉的 Pythonic API 的同时，由底层 C++17 OpenXLSX-NX 驱动单元格解析与序列化，相比纯 Python 实现的 openpyxl 大幅提升海量工作簿的读写速度并降低内存峰值。
- Highlights:
  * 底层 C++ 批处理读写与流式 I/O，显著超越纯 Python XML 解析方案的吞吐上限
  * 完整支持 Agile 加密文档、矢量图形、线程化批注（Threaded Comments）与自定义属性
  * 提供完备的静态类型注解（.pyi）与高覆盖率跨平台单元测试套件
- Install / Clone:
  * `uv add pyopenxlsx`
  * `pip install pyopenxlsx`
  * `git clone https://github.com/twn39/pyopenxlsx.git`

## twn39/codegraph-gen (v1.7.0)

- Category: AI Agent Infra · 代码知识图谱
- Primary Language: Python | License: MIT | Stars: 0
- Repository: https://github.com/twn39/codegraph-gen
- Summary: 面向 Claude Code / Codex 等编码 Agent 的多语言静态代码知识图谱编译器 — 基于 tree-sitter 静态解析 11 种编程语言符号与调用边，通过 Louvain 模块度社区发现算法自动聚类逻辑组件，导出零数据库依赖的扁平关联 Markdown 图谱库（Obsidian Vault）。
- Highlights:
  * 原生解析 Python / TS / Go / Rust / C++ / Swift / Kotlin 等 11 种语言的跨文件调用与继承边
  * 自动识别 God Nodes 核心抽象、文件级循环导入（Circular Imports）与函数互调环路
  * 具备 Stat-First 纳秒级增量缓存与 AGENTS.md 导航协议，实现零 API 成本本地架构洞察
- Install / Clone:
  * `uv tool install codegraph-gen`
  * `pip install codegraph-gen`
  * `git clone https://github.com/twn39/codegraph-gen.git`

## twn39/yt-dlp-qt-gui (v0.7.0)

- Category: Desktop App · 跨平台桌面端
- Primary Language: Python | License: GPL-3.0 | Stars: 7
- Repository: https://github.com/twn39/yt-dlp-qt-gui
- Summary: 基于 PySide6 与 yt-dlp 内核构建的轻量级现代化跨平台流媒体下载工具 — 采用响应式多线程后台工作队列架构，将复杂的音视频流探测、清晰度编码筛选、字幕合并与代理配置封装为简洁流畅的原生桌面体验，支持 Windows、macOS 与 Linux。
- Highlights:
  * UI 主线程与后台多线程下载池严格解耦，多任务高并发拉流下界面始终丝滑响应
  * 支持 YouTube、Bilibili、Vimeo 等上千个音视频站点的音画分离流自动择优与 FFmpeg 混流
  * 内置中英双语界面、断点续传、剪贴板监听与格式预设管理
- Install / Clone:
  * `uv sync && uv run python main.py`
  * `git clone https://github.com/twn39/yt-dlp-qt-gui.git`

## twn39/OpenXLSX-NX (v1.12.1)

- Category: C++ Library · 文档解析内核
- Primary Language: C++ | License: BSD-3-Clause | Stars: 4
- Repository: https://github.com/twn39/OpenXLSX-NX
- Docs: https://bitsbyteslab.com/OpenXLSX-NX/
- Summary: 面向现代 C++17 安全加固与流式性能优化的下一代 .xlsx 文档引擎 — 在经典 OpenXLSX 基础上深度演进的零重型依赖 C++17 核心库。集成 LLVM libFuzzer 模糊测试加固、AST 公式求值引擎、样式哈希去重与高吞吐流式写入管线。
- Highlights:
  * 通过 LLVM libFuzzer 持续模糊测试与 ASan/UBSan 零内存泄漏验证的企业级安全边界
  * 新增 AST 公式解析计算、共享样式自动去重（Style Deduplication）与流式大表读写
  * 极简外部依赖，无缝跨平台编译并直接作为 pyopenxlsx 的底层高性能内核
- Install / Clone:
  * `cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build`
  * `git clone https://github.com/twn39/OpenXLSX-NX.git`

## twn39/tex2math (v2.4.1)

- Category: Compiler & Typesetting · 公式编译器
- Primary Language: Rust | License: LGPL-3.0 | Stars: 0
- Repository: https://github.com/twn39/tex2math
- Docs: https://bitsbyteslab.com/tex2math/
- Summary: 极速、零拷贝、高容错的 Rust LaTeX 数学公式转原生 MathML 编译器与 CLI — 基于 winnow 解析器组合子构建完整数学 AST，并结合 KaTeX 级符号字典直接输出符合浏览器标准的原生 MathML XML —— 无需客户端加载庞大 JS 公式运行时即可渲染复杂嵌套公式。
- Highlights:
  * 基于 winnow 的切片零拷贝完整 AST 解析，精准处理多层嵌套分式、根式与矩阵环境
  * 输出现代浏览器（Chrome / Safari / Firefox）原生直出的语义化 MathML，前端 0 JS 负担
  * 纯 Rust 无外部运行时依赖，天然适配服务端静态预渲染与 WebAssembly 边缘编译
- Install / Clone:
  * `cargo add tex2math`
  * `git clone https://github.com/twn39/tex2math.git`
