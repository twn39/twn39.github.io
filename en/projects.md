# Open Source Repositories — bitsbyteslab

> Every repository pairs production source code with illustrated architecture essays for bidirectional traceability.

- Language: en (Alternate: https://bitsbyteslab.com/projects.md)
- Canonical URL: https://bitsbyteslab.com/en/projects/
- GitHub: https://github.com/twn39

---

## twn39/pylibheif (v1.23.1)

- Project Page: https://bitsbyteslab.com/en/projects/pylibheif/ (Markdown: https://bitsbyteslab.com/en/projects/pylibheif.md)
- Category: Image Codec · C++/Python
- Primary Language: Python | License: LGPL-3.0 | Stars: 1
- Repository: https://github.com/twn39/pylibheif
- Docs: https://bitsbyteslab.com/pylibheif/
- Summary: High-performance Python bindings for libheif (HEIC / AVIF / JPEG2000) via nanobind — Zero-copy Python/C++ bridge for modern HEIF containers featuring bidirectional NumPy Buffer Protocol access, >300k OPS streaming I/O, Pillow plugin integration, and a CLI toolkit.
- Highlights:
  * Zero-copy encoded binary export via lifetime-decoupled read-only memoryview
  * GIL-free multi-threaded HEIC, AVIF & JPEG2000 codecs with >300k OPS stream I/O
  * Seamless NumPy plane sharing, Pillow plugin, and ISO 21496-1 HDR Gain Map reconstruction
- Install / Clone:
  * `uv add pylibheif`
  * `pip install pylibheif`
  * `git clone --recursive https://github.com/twn39/pylibheif.git`

## twn39/pyopenxlsx (v1.6.0)

- Project Page: https://bitsbyteslab.com/en/projects/pyopenxlsx/ (Markdown: https://bitsbyteslab.com/en/projects/pyopenxlsx.md)
- Category: Data Engine · C++/Python
- Primary Language: Python | License: BSD-3-Clause | Stars: 4
- Repository: https://github.com/twn39/pyopenxlsx
- Docs: https://bitsbyteslab.com/pyopenxlsx/
- Summary: High-throughput Python Excel (.xlsx) binding powered by the OpenXLSX-NX C++ kernel — Delivers order-of-magnitude faster .xlsx read/write throughput and lower memory overhead than pure-Python openpyxl while preserving an idiomatic Pythonic API.
- Highlights:
  * C++17 native XML & ZIP streaming under the hood with ergonomic Pythonic wrappers
  * Supports Agile encryption, streaming I/O, vector shapes, and threaded comments
  * Ships full .pyi type stubs, asyncio I/O helpers, and prebuilt wheels across major OSes
- Install / Clone:
  * `uv add pyopenxlsx`
  * `pip install pyopenxlsx`
  * `git clone https://github.com/twn39/pyopenxlsx.git`

## twn39/codegraph-gen (v1.8.3)

- Project Page: https://bitsbyteslab.com/en/projects/codegraph-gen/ (Markdown: https://bitsbyteslab.com/en/projects/codegraph-gen.md)
- Category: AI Agent Infra · Static Analysis
- Primary Language: Python | License: MIT | Stars: 0
- Repository: https://github.com/twn39/codegraph-gen
- Summary: 14-language static codebase knowledge graph & offline Canvas topology browser for AI Coding Agents — Parses 14 languages via tree-sitter, resolves cross-file edges with fixpoint inference and C3 MRO, clusters modules via Louvain community detection, and exports a database-free Markdown vault, graph.json, and offline HTML5 Canvas browser.
- Highlights:
  * Extracts calls, inheritance, implements & import edges across 14 languages via tree-sitter
  * Detects architectural God Nodes, circular imports, and mutual call cycles with CI strict gates
  * Stat-First incremental caching, offline 3-level Canvas topology, and one-command Agent setup
- Install / Clone:
  * `uv tool install codegraph-gen`
  * `pip install codegraph-gen`
  * `git clone https://github.com/twn39/codegraph-gen.git`

## twn39/yt-dlp-qt-gui (v0.7.1)

- Project Page: https://bitsbyteslab.com/en/projects/yt-dlp-qt-gui/ (Markdown: https://bitsbyteslab.com/en/projects/yt-dlp-qt-gui.md)
- Category: Desktop App · PySide6 GUI
- Primary Language: Python | License: GPL-3.0 | Stars: 7
- Repository: https://github.com/twn39/yt-dlp-qt-gui
- Summary: Lightweight cross-platform desktop video downloader built with PySide6-Essentials and yt-dlp — Wraps yt-dlp format probing, FFmpeg stream muxing, bandwidth rate limiting, proxy routing, and browser cookies inside a responsive multi-threaded PySide6 interface with SQLite persistence across macOS, Windows, and Linux.
- Highlights:
  * Non-blocking concurrent worker scheduler with SQLite task persistence keeps UI smooth at 60fps
  * Supports 1,000+ streaming sites with stream inspection, presets, and automatic FFmpeg MP4 muxing
  * Built-in per-task rate limits, HTTP/SOCKS proxy, browser cookies, and curl_cffi impersonation
- Install / Clone:
  * `uv sync && uv run yt-dlp-qt-gui`
  * `git clone https://github.com/twn39/yt-dlp-qt-gui.git`

## twn39/OpenXLSX-NX (v1.12.3)

- Project Page: https://bitsbyteslab.com/en/projects/openxlsx-nx/ (Markdown: https://bitsbyteslab.com/en/projects/openxlsx-nx.md)
- Category: C++17 Library · Document Kernel
- Primary Language: C++ | License: BSD-3-Clause | Stars: 4
- Repository: https://github.com/twn39/OpenXLSX-NX
- Docs: https://bitsbyteslab.com/OpenXLSX-NX/
- Summary: Next-generation security-hardened C++17 library for high-speed .xlsx processing — An actively engineered C++17 continuation of OpenXLSX featuring LLVM libFuzzer hardening, a 120+ function AST formula engine, O(1) style deduplication, and zero-copy streaming I/O.
- Highlights:
  * Hardened against malformed OOXML inputs with LLVM libFuzzer plus ASan/UBSan verification
  * Built-in XLFormulaEngine (120+ Excel functions), O(1) style cache, and styled streaming I/O
  * Drop-in OpenXLSX::OpenXLSX CMake target powering pyopenxlsx with minimal dependencies
- Install / Clone:
  * `cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j8`
  * `git clone https://github.com/twn39/OpenXLSX-NX.git`

## twn39/tex2math (v2.5.0)

- Project Page: https://bitsbyteslab.com/en/projects/tex2math/ (Markdown: https://bitsbyteslab.com/en/projects/tex2math.md)
- Category: Compiler & Typesetting · Rust
- Primary Language: Rust | License: LGPL-3.0 | Stars: 0
- Repository: https://github.com/twn39/tex2math
- Docs: https://bitsbyteslab.com/tex2math/
- Summary: Blazing-fast, zero-copy Rust compiler & CLI converting LaTeX math to native MathML — Combines slice-oriented winnow AST parsing with a 450+ KaTeX-grade symbol registry to emit standards-compliant MathML Core XML—rendering complex math in modern browsers with zero client JS.
- Highlights:
  * Slice-oriented winnow AST (borrowed Cow<str> leaves) handles nested fractions, matrices & align
  * Emits native MathML Core (Chrome 109+, Safari, Firefox) eliminating heavy JS math runtimes
  * Ships as a Rust crate, preview-capable CLI, and WebAssembly/npm package (used by this site)
- Install / Clone:
  * `cargo add tex2math`
  * `git clone https://github.com/twn39/tex2math.git`
