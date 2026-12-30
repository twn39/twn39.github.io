import { localizePath, type Lang } from '../i18n/ui';
import githubProfile from './github-profile.json';

type SyncedRepoStat = {
  stars?: number;
  forks?: number;
  version?: string;
};

const SYNCED_REPO_STATS: Record<string, SyncedRepoStat> =
  ((githubProfile as { repoStats?: Record<string, SyncedRepoStat> }).repoStats) ?? {};

function syncRepoMeta(
  repoKey: string,
  fallback: { version: string; stars: string; forks: string }
): { version: string; stars: string; forks: string } {
  const stat = SYNCED_REPO_STATS[repoKey.toLowerCase()];
  if (!stat) return fallback;
  return {
    version: stat.version || fallback.version,
    stars: typeof stat.stars === 'number' ? String(stat.stars) : fallback.stars,
    forks: typeof stat.forks === 'number' ? String(stat.forks) : fallback.forks,
  };
}

export interface RepoLanguage {
  name: string;
  percent: number;
  color: string;
}

export interface ProjectSpec {
  labelZh: string;
  labelEn: string;
  value: string;
}

export interface EspressoProject {
  slug: string;
  name: string;
  repo: string;
  repoUrl: string;
  docsUrl?: string;
  version: string;
  license: string;
  stars: string;
  forks: string;
  status: 'production' | 'active' | 'experimental';
  primaryLang: string;
  primaryLangColor: string;
  runtimePlatform: string;
  installCmd: {
    uv?: string;
    pip?: string;
    cargo?: string;
    cmake?: string;
    git: string;
  };
  languages: RepoLanguage[];
  specs: ProjectSpec[];
  i18n: {
    zh: {
      tagline: string;
      summary: string;
      highlights: string[];
      category: string;
      prerequisites: string;
    };
    en: {
      tagline: string;
      summary: string;
      highlights: string[];
      category: string;
      prerequisites: string;
    };
  };
}

export const ESPRESSO_PROJECTS: EspressoProject[] = [
  {
    slug: 'pylibheif',
    name: 'pylibheif',
    repo: 'twn39/pylibheif',
    repoUrl: 'https://github.com/twn39/pylibheif',
    docsUrl: 'https://bitsbyteslab.com/pylibheif/',
    ...syncRepoMeta('pylibheif', { version: 'v1.23.1', stars: '1', forks: '0' }),
    license: 'LGPL-3.0',
    status: 'production',
    primaryLang: 'Python',
    primaryLangColor: '#3572A5',
    runtimePlatform: 'Python 3.11+ · macOS / Linux / Windows',
    installCmd: {
      uv: 'uv add pylibheif',
      pip: 'pip install pylibheif',
      git: 'git clone --recursive https://github.com/twn39/pylibheif.git',
    },
    languages: [
      { name: 'Python', percent: 73.0, color: '#3572A5' },
      { name: 'C++', percent: 26.3, color: '#f34b7d' },
      { name: 'CMake', percent: 0.7, color: '#DA3434' },
    ],
    specs: [
      {
        labelZh: '绑定与底层编解码',
        labelEn: 'Binding & Codecs',
        value: 'nanobind + libheif (libde265 / x265 / DAV1D / AOM / OpenJPEG)',
      },
      {
        labelZh: '生态与工具链',
        labelEn: 'Ecosystem & CLI',
        value: 'NumPy · Pillow Plugin · asyncio Wrappers · heif / heic CLI',
      },
    ],
    i18n: {
      zh: {
        category: 'Image Codec · 图像编解码',
        tagline: '基于 nanobind 构建的高性能 libheif (HEIC / AVIF / JPEG2000) Python 零拷贝绑定',
        summary:
          '面向现代高动态图像容器打造的 C++/Python 桥接库。支持通过 Python Buffer Protocol 与 NumPy 双向零拷贝共享像素平面，并提供超 300k OPS 的流式读写、Pillow 插件与命令行工具集。',
        highlights: [
          '支持生命周期解耦的只读 memoryview 零拷贝编码导出（write_to_memoryview）',
          '释放 GIL 的多线程 HEIC / AVIF / JPEG2000 编解码与 BytesIO 高吞吐流式 I/O',
          '无缝对接 NumPy 多维数组、Pillow 图像生态与 ISO 21496-1 HDR Gain Map 重建',
        ],
        prerequisites: 'Python ≥ 3.11 · NumPy ≥ 1.26（可选 Pillow 集成：pip install "pylibheif[pillow]"）',
      },
      en: {
        category: 'Image Codec · C++/Python',
        tagline: 'High-performance Python bindings for libheif (HEIC / AVIF / JPEG2000) via nanobind',
        summary:
          'Zero-copy Python/C++ bridge for modern HEIF containers featuring bidirectional NumPy Buffer Protocol access, >300k OPS streaming I/O, Pillow plugin integration, and a CLI toolkit.',
        highlights: [
          'Zero-copy encoded binary export via lifetime-decoupled read-only memoryview',
          'GIL-free multi-threaded HEIC, AVIF & JPEG2000 codecs with >300k OPS stream I/O',
          'Seamless NumPy plane sharing, Pillow plugin, and ISO 21496-1 HDR Gain Map reconstruction',
        ],
        prerequisites: 'Python ≥ 3.11 · NumPy ≥ 1.26 (optional Pillow extra: pip install "pylibheif[pillow]")',
      },
    },
  },
  {
    slug: 'pyopenxlsx',
    name: 'pyopenxlsx',
    repo: 'twn39/pyopenxlsx',
    repoUrl: 'https://github.com/twn39/pyopenxlsx',
    docsUrl: 'https://bitsbyteslab.com/pyopenxlsx/',
    ...syncRepoMeta('pyopenxlsx', { version: 'v1.6.0', stars: '4', forks: '0' }),
    license: 'BSD-3-Clause',
    status: 'production',
    primaryLang: 'Python',
    primaryLangColor: '#3572A5',
    runtimePlatform: 'Python 3.10+ · macOS / Linux / Windows',
    installCmd: {
      uv: 'uv add pyopenxlsx',
      pip: 'pip install pyopenxlsx',
      git: 'git clone https://github.com/twn39/pyopenxlsx.git',
    },
    languages: [
      { name: 'Python', percent: 71.6, color: '#3572A5' },
      { name: 'C++', percent: 28.1, color: '#f34b7d' },
      { name: 'CMake', percent: 0.3, color: '#DA3434' },
    ],
    specs: [
      {
        labelZh: '底层引擎与绑定',
        labelEn: 'Core Engine & Bridge',
        value: 'OpenXLSX-NX (C++17) + nanobind + scikit-build-core',
      },
      {
        labelZh: '吞吐与内存模式',
        labelEn: 'Throughput & Streaming',
        value: 'Bulk APIs (write_rows / get_range_values) · XLStreamWriter / XLStreamReader',
      },
      {
        labelZh: '企业级特性',
        labelEn: 'Enterprise Features',
        value: 'ECMA-376 Agile Encryption · Async Helpers · Threaded Comments · Vector Shapes',
      },
    ],
    i18n: {
      zh: {
        category: 'Data Engine · 表格加速引擎',
        tagline: '基于 OpenXLSX-NX C++ 内核的高吞吐 Python Excel (.xlsx) 读写引擎',
        summary:
          '在保持符合直觉的 Pythonic API 的同时，由底层 C++17 OpenXLSX-NX 驱动单元格解析与序列化，相比纯 Python 实现的 openpyxl 大幅提升海量工作簿的读写速度并降低内存峰值。',
        highlights: [
          '底层 C++ 批处理读写与流式 I/O，显著超越纯 Python XML 解析方案的吞吐上限',
          '完整支持 Agile 加密文档、矢量图形、线程化批注（Threaded Comments）与自定义属性',
          '提供完备的静态类型注解（.pyi）、asyncio 异步辅助方法与跨平台预编译轮子',
        ],
        prerequisites: '预编译 Wheel 开箱即用，无需本地编译器（从源码构建需 CMake 与 C++17 编译器）',
      },
      en: {
        category: 'Data Engine · C++/Python',
        tagline: 'High-throughput Python Excel (.xlsx) binding powered by the OpenXLSX-NX C++ kernel',
        summary:
          'Delivers order-of-magnitude faster .xlsx read/write throughput and lower memory overhead than pure-Python openpyxl while preserving an idiomatic Pythonic API.',
        highlights: [
          'C++17 native XML & ZIP streaming under the hood with ergonomic Pythonic wrappers',
          'Supports Agile encryption, streaming I/O, vector shapes, and threaded comments',
          'Ships full .pyi type stubs, asyncio I/O helpers, and prebuilt wheels across major OSes',
        ],
        prerequisites: 'Prebuilt wheels work out of the box (building from source requires CMake & a C++17 compiler)',
      },
    },
  },
  {
    slug: 'codegraph-gen',
    name: 'codegraph-gen',
    repo: 'twn39/codegraph-gen',
    repoUrl: 'https://github.com/twn39/codegraph-gen',
    ...syncRepoMeta('codegraph-gen', { version: 'v1.8.3', stars: '0', forks: '0' }),
    license: 'MIT',
    status: 'active',
    primaryLang: 'Python',
    primaryLangColor: '#3572A5',
    runtimePlatform: 'Python 3.11+ · CLI (macOS / Linux / Windows)',
    installCmd: {
      uv: 'uv tool install codegraph-gen',
      pip: 'pip install codegraph-gen',
      git: 'git clone https://github.com/twn39/codegraph-gen.git',
    },
    languages: [{ name: 'Python', percent: 100.0, color: '#3572A5' }],
    specs: [
      {
        labelZh: '多语言静态分析',
        labelEn: 'Static AST Engine',
        value: 'tree-sitter (14 Languages) · WorklistFixpointSolver · C3 MRO',
      },
      {
        labelZh: '聚类与架构诊断',
        labelEn: 'Clustering & Diagnostics',
        value: 'Louvain Community Detection · God Nodes · Circular Imports & Call Cycles',
      },
      {
        labelZh: '产物与交互浏览',
        labelEn: 'Artifacts & Topology',
        value: 'Obsidian-Style Markdown Vault · graph.json · Offline HTML5 Canvas (graph.html)',
      },
    ],
    i18n: {
      zh: {
        category: 'AI Agent Infra · 代码知识图谱',
        tagline: '面向 Claude Code / Codex / Cursor 等编码 Agent 的 14 语言静态代码知识图谱与离线拓扑浏览器',
        summary:
          '基于 tree-sitter 静态解析 14 种编程语言符号与调用边，通过两阶段不动点类型推导与 Louvain 社区发现自动聚类逻辑组件，导出纯 Markdown 知识图谱（.codegraph/）、graph.json 与零 CDN 离线 Canvas 架构浏览器。',
        highlights: [
          '原生解析 C/C++/Rust/Go/Zig/Metal/Swift/Kotlin/Dart/C#/Python/JS/TS/OCaml 共 14 种语言',
          '自动识别 God Nodes 核心抽象、文件级循环导入与符号互调环路，并支持 CI 解析率门禁',
          '内置 Stat-First 增量缓存、离线三档 Canvas 拓扑与 AGENTS.md / 斜杠命令一键接入',
        ],
        prerequisites: 'Python ≥ 3.11 · 零外部图数据库与大模型 API 依赖，推荐使用 uv tool 全局安装',
      },
      en: {
        category: 'AI Agent Infra · Static Analysis',
        tagline: '14-language static codebase knowledge graph & offline Canvas topology browser for AI Coding Agents',
        summary:
          'Parses 14 languages via tree-sitter, resolves cross-file edges with fixpoint inference and C3 MRO, clusters modules via Louvain community detection, and exports a database-free Markdown vault, graph.json, and offline HTML5 Canvas browser.',
        highlights: [
          'Extracts calls, inheritance, implements & import edges across 14 languages via tree-sitter',
          'Detects architectural God Nodes, circular imports, and mutual call cycles with CI strict gates',
          'Stat-First incremental caching, offline 3-level Canvas topology, and one-command Agent setup',
        ],
        prerequisites: 'Python ≥ 3.11 · Zero database or LLM API required; global install via uv tool recommended',
      },
    },
  },
  {
    slug: 'yt-dlp-qt-gui',
    name: 'yt-dlp-qt-gui',
    repo: 'twn39/yt-dlp-qt-gui',
    repoUrl: 'https://github.com/twn39/yt-dlp-qt-gui',
    ...syncRepoMeta('yt-dlp-qt-gui', { version: 'v0.7.1', stars: '7', forks: '2' }),
    license: 'GPL-3.0',
    status: 'active',
    primaryLang: 'Python',
    primaryLangColor: '#3572A5',
    runtimePlatform: 'Python 3.11–3.14 · PySide6 · macOS / Windows / Linux',
    installCmd: {
      uv: 'uv sync && uv run yt-dlp-qt-gui',
      git: 'git clone https://github.com/twn39/yt-dlp-qt-gui.git',
    },
    languages: [{ name: 'Python', percent: 100.0, color: '#3572A5' }],
    specs: [
      {
        labelZh: '桌面界面与内核',
        labelEn: 'GUI & Download Core',
        value: 'PySide6-Essentials (No WebEngine) + yt-dlp + curl_cffi TLS Impersonation',
      },
      {
        labelZh: '并发与持久化',
        labelEn: 'Scheduler & Storage',
        value: 'Non-Blocking Worker Threads · SQLite Task Persistence · Rate Limiting',
      },
      {
        labelZh: '跨平台打包',
        labelEn: 'Native Packaging',
        value: 'PyInstaller Slim Bundles (macOS .app / Windows .exe / Linux)',
      },
    ],
    i18n: {
      zh: {
        category: 'Desktop App · 跨平台桌面端',
        tagline: '基于 PySide6-Essentials 与 yt-dlp 内核构建的轻量级跨平台流媒体下载工具',
        summary:
          '采用非阻塞多线程任务调度器与 SQLite 任务持久化，将音视频流探测、清晰度预设、FFmpeg 自动混流、限速、代理与浏览器 Cookies 封装为流畅的原生桌面体验，支持 macOS、Windows 与 Linux。',
        highlights: [
          'UI 主线程与后台并发工作池严格解耦，多任务下载下保持 60fps 响应并持久化任务状态',
          '支持 YouTube、Bilibili、Vimeo 等上千个站点的格式探测、自动择优与 FFmpeg 音画混流',
          '内置单任务限速、HTTP/SOCKS 代理、浏览器 Cookies 导入与 curl_cffi TLS 指纹模拟',
        ],
        prerequisites: 'Python 3.11–3.14 · uv · FFmpeg（需在 PATH 中）；下载 YouTube 推荐安装 Deno',
      },
      en: {
        category: 'Desktop App · PySide6 GUI',
        tagline: 'Lightweight cross-platform desktop video downloader built with PySide6-Essentials and yt-dlp',
        summary:
          'Wraps yt-dlp format probing, FFmpeg stream muxing, bandwidth rate limiting, proxy routing, and browser cookies inside a responsive multi-threaded PySide6 interface with SQLite persistence across macOS, Windows, and Linux.',
        highlights: [
          'Non-blocking concurrent worker scheduler with SQLite task persistence keeps UI smooth at 60fps',
          'Supports 1,000+ streaming sites with stream inspection, presets, and automatic FFmpeg MP4 muxing',
          'Built-in per-task rate limits, HTTP/SOCKS proxy, browser cookies, and curl_cffi impersonation',
        ],
        prerequisites: 'Python 3.11–3.14 · uv · FFmpeg in PATH (Deno recommended for YouTube extraction)',
      },
    },
  },
  {
    slug: 'openxlsx-nx',
    name: 'OpenXLSX-NX',
    repo: 'twn39/OpenXLSX-NX',
    repoUrl: 'https://github.com/twn39/OpenXLSX-NX',
    docsUrl: 'https://bitsbyteslab.com/OpenXLSX-NX/',
    ...syncRepoMeta('OpenXLSX-NX', { version: 'v1.12.3', stars: '4', forks: '1' }),
    license: 'BSD-3-Clause',
    status: 'production',
    primaryLang: 'C++',
    primaryLangColor: '#f34b7d',
    runtimePlatform: 'C++17 · CMake 3.15+ · macOS / Linux / Windows',
    installCmd: {
      cmake: 'cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j8',
      git: 'git clone https://github.com/twn39/OpenXLSX-NX.git',
    },
    languages: [
      { name: 'C++', percent: 99.6, color: '#f34b7d' },
      { name: 'CMake', percent: 0.4, color: '#DA3434' },
    ],
    specs: [
      {
        labelZh: '语言标准与依赖',
        labelEn: 'Standard & Dependencies',
        value: 'C++17 · Zero Heavy Deps (FetchContent: libzip / pugixml / fmt / fast_float)',
      },
      {
        labelZh: '性能与内存优化',
        labelEn: 'Performance Kernel',
        value: 'Zero-Copy MallocXmlWriter · O(1) Style Hash Cache · XLStreamWriter / Reader',
      },
      {
        labelZh: '公式与安全加固',
        labelEn: 'Formula & Security',
        value: 'XLFormulaEngine (120+ Excel Functions) · LLVM libFuzzer + ASan/UBSan',
      },
    ],
    i18n: {
      zh: {
        category: 'C++ Library · 文档解析内核',
        tagline: '面向现代 C++17 安全加固与流式性能优化的下一代 .xlsx 文档引擎',
        summary:
          '在经典 OpenXLSX 基础上深度演进的零重型依赖 C++17 核心库。集成 LLVM libFuzzer 模糊测试加固、支持 120+ 函数的 AST 公式求值引擎、O(1) 样式哈希去重与零拷贝流式读写管线。',
        highlights: [
          '通过 LLVM libFuzzer 持续模糊测试与 ASan/UBSan 零内存泄漏验证的企业级安全边界',
          '内置 XLFormulaEngine（120+ Excel 函数）、O(1) 样式去重与带样式的 O(1) 内存流式写入',
          '兼容原版 OpenXLSX::OpenXLSX CMake Target，并作为 pyopenxlsx 的底层高性能内核',
        ],
        prerequisites: 'C++17 编译器（GCC / Clang / MSVC）· CMake ≥ 3.15（所有输入输出字符串均需 UTF-8）',
      },
      en: {
        category: 'C++17 Library · Document Kernel',
        tagline: 'Next-generation security-hardened C++17 library for high-speed .xlsx processing',
        summary:
          'An actively engineered C++17 continuation of OpenXLSX featuring LLVM libFuzzer hardening, a 120+ function AST formula engine, O(1) style deduplication, and zero-copy streaming I/O.',
        highlights: [
          'Hardened against malformed OOXML inputs with LLVM libFuzzer plus ASan/UBSan verification',
          'Built-in XLFormulaEngine (120+ Excel functions), O(1) style cache, and styled streaming I/O',
          'Drop-in OpenXLSX::OpenXLSX CMake target powering pyopenxlsx with minimal dependencies',
        ],
        prerequisites: 'C++17 compiler (GCC / Clang / MSVC) · CMake ≥ 3.15 (all strings must be UTF-8)',
      },
    },
  },
  {
    slug: 'tex2math',
    name: 'tex2math',
    repo: 'twn39/tex2math',
    repoUrl: 'https://github.com/twn39/tex2math',
    docsUrl: 'https://bitsbyteslab.com/tex2math/',
    ...syncRepoMeta('tex2math', { version: 'v2.5.0', stars: '0', forks: '0' }),
    license: 'LGPL-3.0',
    status: 'production',
    primaryLang: 'Rust',
    primaryLangColor: '#dea584',
    runtimePlatform: 'Rust 1.70+ · CLI · WebAssembly (Browser / Node.js)',
    installCmd: {
      cargo: 'cargo add tex2math',
      git: 'git clone https://github.com/twn39/tex2math.git',
    },
    languages: [{ name: 'Rust', percent: 100.0, color: '#dea584' }],
    specs: [
      {
        labelZh: '解析与语义管线',
        labelEn: 'Parser & Sema Pipeline',
        value: 'winnow Slice Zero-Copy AST (Cow<str>) · DepthGuard · 450+ Symbol Registry',
      },
      {
        labelZh: '输出标准与容错',
        labelEn: 'Emission & Resilience',
        value: 'MathML Core Native XML (0 Client JS) · Pluggable MathSink · <merror> Recovery',
      },
      {
        labelZh: '分发目标',
        labelEn: 'Distribution Targets',
        value: 'Rust Crate (crates.io) · Standalone CLI (--preview / --html) · WASM / npm',
      },
    ],
    i18n: {
      zh: {
        category: 'Compiler & Typesetting · 公式编译器',
        tagline: '极速、零拷贝、高容错的 Rust LaTeX 数学公式转原生 MathML 编译器与 CLI',
        summary:
          '基于 winnow 解析器组合子构建切片零拷贝数学 AST，并结合 450+ KaTeX 级符号字典直接输出符合 MathML Core 标准的原生 XML —— 无需客户端加载庞大 JS 公式运行时即可渲染复杂嵌套公式。',
        highlights: [
          '基于 winnow 的切片零拷贝 AST（Cow<str> 叶子节点），精准处理嵌套分式、矩阵与 align 环境',
          '输出 Chrome 109+ / Safari / Firefox 原生直出的语义化 MathML Core，前端 0 JS 负担',
          '同时支持 Rust 库、自带浏览器预览的 CLI 以及 WebAssembly / Node.js 边缘编译（本站即采用此内核）',
        ],
        prerequisites: 'Rust ≥ 1.70（安装 CLI：cargo install tex2math --features cli）',
      },
      en: {
        category: 'Compiler & Typesetting · Rust',
        tagline: 'Blazing-fast, zero-copy Rust compiler & CLI converting LaTeX math to native MathML',
        summary:
          'Combines slice-oriented winnow AST parsing with a 450+ KaTeX-grade symbol registry to emit standards-compliant MathML Core XML—rendering complex math in modern browsers with zero client JS.',
        highlights: [
          'Slice-oriented winnow AST (borrowed Cow<str> leaves) handles nested fractions, matrices & align',
          'Emits native MathML Core (Chrome 109+, Safari, Firefox) eliminating heavy JS math runtimes',
          'Ships as a Rust crate, preview-capable CLI, and WebAssembly/npm package (used by this site)',
        ],
        prerequisites: 'Rust ≥ 1.70 (install CLI via: cargo install tex2math --features cli)',
      },
    },
  },
];

export interface AppFaqItem {
  q: string;
  a: string;
}

export interface AppLegalClause {
  heading: string;
  body: string;
}

export interface AppLegalDocs {
  effectiveDate: string;
  contactEmail: string;
  privacySummary: string;
  privacyClauses: AppLegalClause[];
  termsSummary: string;
  termsClauses: AppLegalClause[];
}

export interface EspressoClosedProject {
  slug: string;
  name: string;
  codeName: string;
  bundleId: string;
  appStoreId: string;
  appStoreUrl: {
    zh: string;
    en: string;
  };
  brewCmd?: string;
  iconPath: string;
  version: string;
  deliveryModel: 'iOS' | 'macOS' | 'iOS & macOS';
  slaMetric: string;
  scaleMetric: string;
  status: 'production' | 'active' | 'experimental';
  primaryLang: string;
  primaryLangColor: string;
  languages: RepoLanguage[];
  specs: {
    labelZh: string;
    labelEn: string;
    value: string;
  }[];
  i18n: {
    zh: {
      displayName: string;
      category: string;
      accessTier: string;
      tagline: string;
      summary: string;
      highlights: string[];
      faqs: AppFaqItem[];
      legal?: AppLegalDocs;
    };
    en: {
      displayName: string;
      category: string;
      accessTier: string;
      tagline: string;
      summary: string;
      highlights: string[];
      faqs: AppFaqItem[];
      legal?: AppLegalDocs;
    };
  };
}

export const CLOSED_SOURCE_PROJECTS: EspressoClosedProject[] = [
  {
    slug: 'photocleaner',
    name: 'PhotoCleaner',
    codeName: 'APP STORE · ID 6849510458',
    bundleId: 'com.curry.tang.PhotoCleaner',
    appStoreId: '6849510458',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/photocleaner/id6849510458',
      en: 'https://apps.apple.com/us/app/photocleaner/id6849510458',
    },
    iconPath: '/images/apps/photocleaner.png',
    version: 'v1.0',
    deliveryModel: 'iOS',
    slaMetric: 'com.curry.tang.PhotoCleaner',
    scaleMetric: 'Swift 6 · SwiftUI · SwiftData (@ModelActor) · PhotoKit · Vision · AVFoundation',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'Swift 6 / SwiftUI', percent: 94.5, color: '#F05138' },
      { name: 'Localization (12 Locales)', percent: 4.0, color: '#10B981' },
      { name: 'Python / Build Scripts', percent: 1.5, color: '#3572A5' },
    ],
    specs: [
      {
        labelZh: '端侧清理与瘦身引擎',
        labelEn: 'On-Device Cleanup & Slimming',
        value: 'Vision FeaturePrint Similarity & Blur/Utility Scoring · AVFoundation 4K HEVC/H.264 Compression · Live Photo to Still',
      },
      {
        labelZh: '并发与持久化架构',
        labelEn: 'Concurrency & Persistence',
        value: 'Swift 6 Approachable Concurrency · @ModelActor SwiftData Store · PHCachingImageManager Preheating',
      },
      {
        labelZh: '隐私安全与内购体系',
        labelEn: 'Privacy & Monetization',
        value: '100% Offline · Zero Cloud · Safe Trash Staging (30-Day Recovery) · EXIF/GPS Share Scrub · StoreKit 2',
      },
    ],
    i18n: {
      zh: {
        displayName: '轻拾 — 相册整理与瘦身',
        category: 'Photo & Video · 端侧相册整理与空间瘦身',
        accessTier: 'iOS 18.2+ · App Store',
        tagline: '100% 纯离线原生 iOS 相册整理与瘦身工具：按月轻划清理、4K 视频与实况照片瘦身、本机相似与模糊废片筛查，无账号零上传',
        summary:
          '「轻拾（PhotoCleaner）」是一款专为 iPhone 打造的 100% 纯离线相册整理与空间瘦身工具。无需注册账号、无广告、绝不上传任何照片——通过按月进度视图拆解上万张存量照片，在轻划工作台中单手左划待删、右划保留并一键归入相册；内置大文件空间瘦身（按体积揪出超大视频并支持 4K/1080p 高清压缩保留原拍摄日期，支持实况照片批量转静态）、本机相似与连拍照片精选对比、以及失焦糊片与票据截图快速筛查。所有删除操作均先进入安全待删除回收站，支持随时撤销、收藏照片二次保护与系统「最近删除」30 天找回机制，并支持分享照片时自动抹除 GPS/EXIF 敏感元数据。支持 12 种语言本地化；核心按月轻划整理、相册归类、安全回收站及每月免费瘦身/筛查额度免费使用，PhotoCleaner Pro 通过 StoreKit 2 提供年度订阅（享 3 天免费试用）、月度订阅与一次性终身买断。',
        highlights: [
          '按月拆解 + 单手轻划工作台：按年月追踪整理进度，左右轻划即时保留或待删，底部相册栏一键归档，支持断点续整、随时撤销与随机/那年今日回顾',
          '不删回忆也能腾出数 GB 空间：按文件体积排序超大视频与录屏，使用 AVFoundation 进行高清压缩并保留原始拍摄日期与元数据，支持实况照片批量转为清晰静态照',
          '100% 本机端侧识别引擎：基于 Apple Vision 框架在设备本地完成相似连拍分组对比、模糊失焦废片评分与票据/临时截图筛选，全程零云端传输',
          '三重防误删与隐私保护：所有清理先入待删除回收站统一复核、收藏照片删除前二次确认、最终交由 iOS 系统「最近删除」保留 30 天，支持分享去 GPS/EXIF 隐私信息',
        ],
        faqs: [
          {
            q: '轻拾需要联网或登录账号吗？我的照片和视频会上传到服务器吗？',
            a: '完全不需要登录账号，也绝不上传任何照片或视频。轻拾采用 100% 本机离线架构，所有图片加载、相似分组、模糊与票据筛查、4K 视频压缩、实况照片瘦身以及整理记录均在你的 iPhone 本地运行与存储，零第三方广告或统计追踪 SDK。',
          },
          {
            q: '左划删除会直接永久清空照片吗？如果不小心划错怎么办？',
            a: '不会直接永久删除。轻拾采用三重防误删保护：轻划时支持一键「撤销」立即恢复；所有待删照片会先暂存在「待删除回收站」中供你按体积/类型集中复核；即使最终确认清理，也是交由 iOS 系统相册移入「最近删除」相簿保留 30 天，且默认对已收藏（红心）照片提供二次确认保护。',
          },
          {
            q: '压缩 4K 视频或将实况照片转为静态照后，拍摄时间和地点会丢失吗？',
            a: '不会。轻拾在压缩大视频或将实况照片转为静态照时，会保留原始的拍摄日期、地理位置与基础元数据，并在完成保存后由你确认处理原文件，既能显著释放数 GB 存储空间，又不打乱系统相册的时间轴顺序。',
          },
          {
            q: '免费版包含哪些功能？PhotoCleaner Pro 的订阅与终身买断如何计费？',
            a: '核心按月轻划整理、相册快速归类、待删除回收站、收藏保护、分享抹除敏感元数据以及每月基础瘦身与筛查体验均可免费使用。PhotoCleaner Pro 通过 Apple 原生 StoreKit 2 提供年度订阅（符合条件的新用户享 3 天免费试用）、月度订阅与一次性终身买断，解锁无限制视频与实况瘦身及全库扫描，订阅可随时在系统设置 → Apple 账户 → 订阅中取消。',
          },
        ],
        legal: {
          effectiveDate: '2026-12-20',
          contactEmail: 'twn39@163.com',
          privacySummary:
            '轻拾（PhotoCleaner）坚持“100% 本机离线处理、零账号注册、零数据收集、零云端上传、零第三方追踪”的隐私设计原则。你的所有照片、视频与整理记录始终留在你的 iPhone 本地。',
          privacyClauses: [
            {
              heading: '1. 100% 本机离线处理与零数据收集',
              body: '轻拾无需注册账号，不集成任何第三方广告、统计分析、崩溃追踪或用户画像 SDK，不收集、不存储、不传输、不出售也不向任何第三方共享任何个人身份信息、照片/视频内容、使用遥测或设备标识符。所有相册扫描、相似照片分组、模糊与票据识别、视频压缩及实况照片瘦身均 100% 在你的 iPhone 本地离线完成，绝不上传至任何远端服务器。',
            },
            {
              heading: '2. 相册权限按需最小化使用',
              body: '本应用仅请求照片图库读写权限（NSPhotoLibraryUsageDescription），用于在本地展示你的照片与视频、将照片归类到指定相册、保存压缩/瘦身后的媒体文件以及在你明确确认后将选定项目移入系统「最近删除」。本应用完全兼容 iOS「部分照片访问（Limited Library）」模式，你可随时在系统设置中调整或撤销相册权限。',
            },
            {
              heading: '3. 本地沙盒数据存储与元数据保护',
              body: '你的整理状态、最近使用的相册、待删除队列索引、清理统计数据与偏好设置仅存储在本地应用沙盒的 SwiftData 数据库与 UserDefaults 中，卸载应用即全部清除。本应用亦提供「分享时自动抹除 GPS 与 EXIF 敏感元数据」选项，帮助你保护拍摄地点与设备隐私。',
            },
            {
              heading: '4. 安全删除与系统回收站机制',
              body: '轻拾不会在未经你明确确认的情况下修改或删除系统相册中的任何照片。所有批量清理操作均须经由你复核并点击系统授权弹窗，被清理项目由 iOS 系统照片移入「最近删除」并保留 30 天。',
            },
            {
              heading: '5. App 内购买与 Apple 账单处理',
              body: '当你通过 Apple 原生 StoreKit 2 购买、试用或恢复 PhotoCleaner Pro（年度订阅、月度订阅或终身买断）时，支付结算、订阅状态验证与收据校验完全由 Apple App Store 处理。开发者无法获取你的 Apple 账户凭据、支付卡号或账单地址。',
            },
            {
              heading: '6. 政策更新与联系方式',
              body: '若因功能更新或合规要求修订本隐私政策，最新版本将同步更新于本页面及应用内离线「设置 → 隐私政策」中并注明生效日期。如有任何隐私相关问题，请发邮件至 twn39@163.com 联系开发者。',
            },
          ],
          termsSummary:
            '下载、安装或使用轻拾（PhotoCleaner）即表示你同意遵守以下使用条款以及 Apple 官方标准许可应用程序最终用户许可协议（Standard EULA：https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）。',
          termsClauses: [
            {
              heading: '1. 软件许可与使用范围',
              body: '轻拾（PhotoCleaner）依据 Apple 标准许可应用程序最终用户许可协议（Standard EULA，https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）以许可而非出售的方式向你提供，仅限你在受支持的 iOS 设备上用于合法的个人照片与视频整理及空间优化。未经开发者书面授权，不得对应用进行反向工程、再分发或冒用品牌标识。',
            },
            {
              heading: '2. 免费功能、Pro 自动续费订阅与终身买断条款',
              body: '轻拾免费提供核心按月轻划整理、相册归类、安全待删除回收站、收藏保护及每月基础瘦身/筛查额度。PhotoCleaner Pro 通过 StoreKit 2 提供三种方案：（a）年度 Pro 自动续费订阅（符合条件的新用户享 3 天免费试用）；（b）月度 Pro 自动续费订阅；（c）终身 Pro 买断（非消耗型一次性付费，永久有效且无自动续费）。自动续费订阅费用将在确认购买或免费试用期结束时从你的 Apple ID 账户扣取，若在试用期结束前购买订阅，未使用的试用部分将自动失效；除非在当前周期结束前至少 24 小时取消，订阅将在周期结束前 24 小时内自动续费，你可随时在 iOS「系统设置 → Apple 账户 → 订阅」中管理或取消。所有付款、续费与退款均由 Apple App Store 统一处理。',
            },
            {
              heading: '3. 媒体删除、压缩与用户核对责任',
              body: '在使用批量删除、视频压缩或实况照片转静态功能前，请你仔细核对待处理项目及导出效果。确认删除后，项目将移入 iOS 系统相册「最近删除」保留 30 天，逾期将由 iOS 系统永久清除；对特别珍贵的照片与视频，建议提前通过 iCloud 或其他方式做好备份。',
            },
            {
              heading: '4. 端侧识别结果说明',
              body: '相似照片分组、模糊失焦评分与票据/信息截图分类均由本机 Vision 框架自动计算生成，仅作为辅助整理建议，不保证 100% 符合个人主观审美或分类预期，最终保留或删除决定始终由你本人做出。',
            },
            {
              heading: '5. 免责声明与责任限制',
              body: '本应用按“现状（AS IS）”提供，且出于隐私保护不提供云端备份服务。在适用法律允许的最大范围内，开发者不对因用户误删并清空系统「最近删除」、设备故障或卸载应用造成的数据损失，或因使用本应用产生的任何间接、附带或衍生损失承担责任。',
            },
            {
              heading: '6. 知识产权与技术支持',
              body: '轻拾（PhotoCleaner）应用代码、界面设计、品牌图标与文档版权归 Weinan Tang（bitsbyteslab）所有，Copyright © 2026 Weinan Tang，保留所有权利。Apple、iPhone、iOS、PhotoKit、Vision 与 App Store 为 Apple Inc. 的注册商标。如需技术支持或条款咨询，请联系 twn39@163.com。',
            },
          ],
        },
      },
      en: {
        displayName: 'PhotoCleaner — Swipe & Slim',
        category: 'Photo & Video · Offline Photo Organizer & Storage Slimmer',
        accessTier: 'iOS 18.2+ · App Store',
        tagline:
          '100% offline native iOS photo organizer & storage slimmer: month-by-month swipe triage, 4K video & Live Photo compression, and on-device duplicate & blurry photo cleanup',
        summary:
          'PhotoCleaner helps you declutter thousands of photos and reclaim gigabytes of iPhone storage completely offline—with no account, no ads, and zero cloud uploads. Break down an overwhelming camera roll month by month, swipe left to trash or right to keep with one hand, and file photos into albums in a single tap. Shrink massive 4K videos in crisp HD while preserving original capture dates, convert Live Photos into lightweight stills, compare similar bursts side by side, and catch blurry shots and temporary receipts locally on-device. Every deletion goes through a Safe Trash staging queue with instant Undo, Favorites double-protection, and Apple Photos’ 30-day Recently Deleted safety net, plus optional EXIF/GPS metadata scrubbing when sharing. Localized in 12 languages; core monthly swipe cleanup, album filing, Safe Trash, and starter monthly slimming/scan quotas are free, while PhotoCleaner Pro via StoreKit 2 offers Yearly (3-day free trial), Monthly, and one-time Lifetime unlocks.',
        highlights: [
          'Bite-sized monthly progress & fluid swipe workspace: track unorganized photos by month, swipe left/right with one hand, file straight into albums, undo instantly, and resume right where you left off',
          'Reclaim gigabytes without deleting memories: rank heaviest 4K videos and screen recordings by size, compress in HD via AVFoundation with original dates intact, and slim Live Photos to crisp stills',
          '100% on-device Vision detection: group similar shots for side-by-side comparison and spot blurry photos, receipts, and temporary screenshots locally with zero cloud transmission',
          'Triple safety net & privacy first: stage deletions in Safe Trash, protect Favorites with extra confirmation, rely on Apple Photos’ 30-day Recently Deleted window, and strip GPS/EXIF on share',
        ],
        faqs: [
          {
            q: 'Does PhotoCleaner require an account or upload my photos to the cloud?',
            a: 'No. PhotoCleaner requires no sign-up and never uploads your photos or videos anywhere. Every thumbnail, similarity scan, blurry/receipt filter, 4K video compression, Live Photo conversion, and progress record runs 100% offline on your iPhone with zero third-party ad or analytics SDKs.',
          },
          {
            q: 'Will swiping left permanently delete my photos right away?',
            a: 'Never. PhotoCleaner uses a triple safety net: tap Undo immediately if you swipe by mistake; all marked items wait in the Safe Trash queue so you can review them by size or type; and even after you confirm cleanup, Apple Photos moves items to Recently Deleted for 30 days, while Favorites receive extra confirmation protection.',
          },
          {
            q: 'Do compressed videos and slimmed Live Photos keep their original capture dates?',
            a: 'Yes. When PhotoCleaner compresses heavy videos or converts Live Photos into crisp stills, original capture dates and essential metadata are preserved so your Apple Photos timeline stays completely intact while freeing gigabytes of storage.',
          },
          {
            q: 'What is included for free vs. PhotoCleaner Pro?',
            a: 'Monthly swipe triage, one-tap album filing, Safe Trash review, Favorites protection, share metadata scrubbing, and starter monthly slimming/scan quotas are free. PhotoCleaner Pro via native StoreKit 2 is available as a Yearly Subscription (with a 3-day free trial for eligible new subscribers), a Monthly Subscription, or a one-time Lifetime purchase—unlocking unlimited video/Live Photo slimming and full-library scans. Manage or cancel subscriptions anytime in Settings > Apple Account > Subscriptions.',
          },
        ],
        legal: {
          effectiveDate: '2026-12-20',
          contactEmail: 'twn39@163.com',
          privacySummary:
            'PhotoCleaner is built on a strict 100% On-Device Offline Processing, No Account, Zero Data Collection, Zero Cloud Upload, and Zero Third-Party Tracking architecture. Your photos, videos, and organization state never leave your iPhone.',
          privacyClauses: [
            {
              heading: '1. 100% Offline On-Device Processing & Zero Data Collection',
              body: 'PhotoCleaner requires no account, contains zero third-party advertising, analytics, crash-reporting, or behavioral tracking SDKs, and does not collect, store, transmit, sell, or share any personal information, media files, usage telemetry, or device identifiers. All photo scanning, similarity grouping, blur and receipt detection, video compression, and Live Photo slimming run entirely offline on your device.',
            },
            {
              heading: '2. Minimal On-Demand Photo Library Permission',
              body: 'PhotoCleaner requests Photo Library read/write access (NSPhotoLibraryUsageDescription) solely to display your photos and videos locally, file items into albums, save compressed media, and move confirmed items to Apple Photos’ Recently Deleted folder. Limited Photo Library access is fully supported, and you may adjust or revoke access anytime in iOS Settings.',
            },
            {
              heading: '3. Local Sandbox Storage & Share Metadata Scrubbing',
              body: 'Your review progress, recent albums, Safe Trash queue index, cleanup statistics, and preferences are stored strictly inside your local iOS app sandbox (SwiftData and UserDefaults) and are removed when you uninstall the app. PhotoCleaner also offers automatic GPS and EXIF metadata stripping when sharing photos.',
            },
            {
              heading: '4. Safe Staging & System Recently Deleted',
              body: 'PhotoCleaner never modifies or removes items from Apple Photos without your explicit confirmation and the native iOS system permission dialog. Confirmed deletions are moved to Apple Photos’ Recently Deleted album for 30 days.',
            },
            {
              heading: '5. In-App Purchases & Apple Billing',
              body: 'When you subscribe to, trial, purchase, or restore PhotoCleaner Pro (Yearly, Monthly, or Lifetime) via native StoreKit 2, payment processing and entitlement verification are handled exclusively by the Apple App Store. The developer never receives your Apple Account credentials, payment method, or billing address.',
            },
            {
              heading: '6. Policy Updates & Contact',
              body: 'Any future updates to this Privacy Policy will be published on this page and inside the app’s offline Settings → Privacy Policy view with an updated effective date. For privacy questions, contact twn39@163.com.',
            },
          ],
          termsSummary:
            'By downloading, installing, or using PhotoCleaner, you agree to these Terms of Use together with the Apple Standard Licensed Application End User License Agreement (Standard EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/).',
          termsClauses: [
            {
              heading: '1. License & Permitted Use',
              body: 'PhotoCleaner is licensed, not sold, to you for lawful personal photo and video organization on supported iOS devices under the Apple Standard Licensed Application End User License Agreement (Standard EULA, https://www.apple.com/legal/internet-services/itunes/dev/stdeula/). You may not reverse-engineer, redistribute, or misrepresent the application or its brand assets without prior written consent.',
            },
            {
              heading: '2. Free Tier, Auto-Renewing Subscriptions & Lifetime Purchase',
              body: 'Core monthly swipe cleanup, album filing, Safe Trash staging, Favorites protection, and monthly starter slimming/scan quotas are available for free. PhotoCleaner Pro offers three StoreKit 2 options: (a) Yearly Pro Auto-Renewing Subscription (with a 3-day free trial for eligible new subscribers); (b) Monthly Pro Auto-Renewing Subscription; and (c) Lifetime Pro (a one-time non-consumable purchase with permanent access and no auto-renewal). Payment is charged to your Apple ID at confirmation of purchase or at the end of the free trial, and any unused portion of a free trial is forfeited upon purchasing a subscription. Subscriptions automatically renew within 24 hours prior to the end of the current period unless canceled at least 24 hours before renewal in iOS Settings > Apple Account > Subscriptions. All billing, renewals, and refunds are handled exclusively by the Apple App Store.',
            },
            {
              heading: '3. Media Deletion, Compression & User Review Responsibility',
              body: 'Please review queued items and compressed output carefully before confirming permanent cleanup. Confirmed deletions move to Apple Photos’ Recently Deleted folder for 30 days before permanent removal by iOS. You are encouraged to maintain backups of irreplaceable memories via iCloud or external storage.',
            },
            {
              heading: '4. On-Device Detection Suggestions',
              body: 'Similarity grouping, blur scoring, and receipt/screenshot filtering are computed locally via Apple’s Vision framework as organizational suggestions only; final keep or delete decisions always remain under your control.',
            },
            {
              heading: '5. Disclaimer of Warranties & Limitation of Liability',
              body: 'PhotoCleaner is provided "as is" without warranties of any kind and intentionally omits cloud storage to protect privacy. To the maximum extent permitted by applicable law, the developer shall not be liable for data loss after emptying iOS Recently Deleted, device failure, or app deletion, nor for any indirect, incidental, or consequential damages.',
            },
            {
              heading: '6. Intellectual Property & Support',
              body: 'All PhotoCleaner code, interface design, icons, and documentation are Copyright © 2026 Weinan Tang (bitsbyteslab). All rights reserved. Apple, iPhone, iOS, PhotoKit, Vision, and App Store are trademarks of Apple Inc. For support or legal inquiries, contact twn39@163.com.',
            },
          ],
        },
      },
    },
  },
  {
    slug: 'docscanner',
    name: 'DocScanner',
    codeName: 'APP STORE · ID 6846714280',
    bundleId: 'com.curry.tang.DocScanner',
    appStoreId: '6846714280',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/docscanner/id6846714280',
      en: 'https://apps.apple.com/us/app/docscanner/id6846714280',
    },
    iconPath: '/images/apps/docscanner.png',
    version: 'v1.0',
    deliveryModel: 'iOS',
    slaMetric: 'com.curry.tang.DocScanner',
    scaleMetric: 'Swift 6 · 10 CoreML ANE/GPU Models · Metal · GRDB WAL · CJK FTS5',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'Swift 6 / SwiftUI', percent: 78.8, color: '#F05138' },
      { name: 'Python (CoreML Pipeline)', percent: 19.0, color: '#3572A5' },
      { name: 'Metal Shaders', percent: 2.2, color: '#8f57e6' },
    ],
    specs: [
      {
        labelZh: '端侧神经网络矩阵',
        labelEn: 'On-Device CoreML Fleet',
        value: '10 Local Models (ArbDR · DocShadow · DocUnfold · Freqformer · PP-OCRv6 · LaMa · PiperSR · PP-DocLayoutV4 · PP-FormulaNet)',
      },
      {
        labelZh: '本地存储与全文检索',
        labelEn: 'Storage & Search',
        value: 'GRDB SQLite WAL + Embedded cjkfts5 Tokenizer + Disk-Streaming Asset Store',
      },
      {
        labelZh: '真脱敏与多格式导出',
        labelEn: 'Privacy & Export',
        value: 'Pixel-Baked Redaction (EXIF/OCR Scrub) · Searchable PDF · DOCX · XLSX · LaTeX · StoreKit 2',
      },
    ],
    i18n: {
      zh: {
        displayName: '清笺 — 离线 PDF 文档扫描仪',
        category: 'Document Intelligence · 端侧文档扫描与 OCR',
        accessTier: 'iOS 18.6+ · App Store',
        tagline: '100% 纯离线端侧 AI 文档扫描仪：集成 10 款本地 CoreML 模型，集曲面展平、去影去手写、50 语种 OCR 与多格式导出于一体',
        summary:
          '「清笺」是一款专为追求效率与隐私的用户打造的纯离线原生 iOS 文档扫描仪。无需注册账号、不依赖网络、绝不上传云端——从相机实时边缘检测、透视矫正、曲面书页展平、深度去阴影、试卷去手写与屏幕去摩尔纹，到 50 种语言离线 OCR、版面结构解析、表格转 Excel (.xlsx)、公式转 LaTeX 与版面还原转 Word (.docx)，全部在你的 iPhone 本地高速完成。内置像素级真涂抹脱敏（永久免费，自动剥离 EXIF/GPS 并清除被遮盖区域的隐藏 OCR 文本）以及一站式 PDF 工具箱（无水印可搜索 PDF、合并拆页、压缩加密、防盗水印、手写电子签名与高清长图拼接）。基础扫描、滤镜、单页 OCR、涂抹脱敏、1:1 A4 证件拼版及无水印 PDF 导出永久免费；免费用户默认获赠 10 次 Pro 高级功能完整体验，清笺 Pro 提供年度订阅（新用户享 7 天免费试用）与一次性终身买断，均支持 Apple 家人共享。',
        highlights: [
          '统一内存治理架构（MLResourceCoordinator + 2-slot LRU 驱逐）调度 10 款端侧 CoreML 模型，充分发挥 Apple Neural Engine 与 Metal GPU 算力',
          '全链路纸面修复引擎：支持 ArbDR 曲面书页展平、DocShadow/GCDRNet 深度去阴影、DocUnfold 试卷去手写、Freqformer 去摩尔纹、LaMa 智能消除与 PiperSR 2x 高清打印超分',
          '端侧结构化文档理解：集成 PP-OCRv6 50 语种识别、PP-DocLayoutV4 25 类版面与阅读顺序解析、PP-FormulaNet 公式转 LaTeX，离线直出可编辑 Word (.docx) 与 Excel (.xlsx)',
          '像素级真脱敏与本地优先隐私：GRDB SQLite WAL + 自研 cjkfts5 全文检索、钥匙串隐私锁，脱敏与智能消除同步清除 EXIF/GPS 与被遮盖 OCR 文本，杜绝信息泄露',
        ],
        faqs: [
          {
            q: '清笺需要联网或注册账号吗？扫描的合同和证件会上传到服务器吗？',
            a: '完全不需要账号，也绝不上传任何文档。所有 10 款 CoreML 神经网络模型、Metal 图像管线、50 语种 OCR、版面与公式识别以及 PDF/Word/Excel 导出均 100% 在你的 iPhone 本地离线运行，文档与手写签名仅保存在本机应用沙盒目录中。',
          },
          {
            q: '免费版包含哪些功能？清笺 Pro 的订阅与买断方案如何计费？',
            a: '基础扫描切边、常用滤镜、单页离线 OCR、像素级真涂抹脱敏、1:1 A4 证件拼版以及无水印可搜索 PDF 导出与合并拆页永久免费，且每位免费用户默认获赠 10 次 Pro 高级功能完整体验。清笺 Pro 通过 Apple 原生 StoreKit 2 提供「年度订阅（符合条件的新用户享 7 天免费试用）」与「一次性终身买断」两种方案，均支持 Apple 家人共享，订阅可随时在系统设置 → Apple 账户 → 订阅中取消。',
          },
          {
            q: '涂抹脱敏和智能消除为什么称为“像素级真脱敏”？',
            a: '普通 PDF 标注工具往往只在原图上方叠加一层可移除的黑色矩形，底层文字依然可复制或被检索。清笺在保存脱敏或 LaMa 智能消除结果时，会直接将遮盖与修复结果永久重绘到像素中、剥离 EXIF 与 GPS 位置元数据，并同步剔除被遮盖区域的 OCR 文本框，确保敏感信息不会残留在可搜索 PDF 文本层或本地全文索引中。',
          },
          {
            q: '端侧运行 10 个 AI 模型会不会导致 iPhone 内存溢出或卡顿？',
            a: '不会。应用内置 MLResourceCoordinator 集中内存治理器，严格执行 2 槽位 LRU 常驻上限、可用内存阈值监控、系统内存压力监听与后台自动裁剪，并对多页批量 OCR、批量滤镜、长图拼接与 PDF 导出采用基于磁盘流式读取的逐页 autoreleasepool 释放机制，确保长文档处理稳定流畅。',
          },
        ],
        legal: {
          effectiveDate: '2026-12-14',
          contactEmail: 'twn39@163.com',
          privacySummary:
            '清笺（DocScanner）坚持“100% 本地离线处理、零数据收集、零云端上传、零第三方追踪”的隐私设计原则。你的所有扫描文档、识别结果、手写签名与检索索引均仅保存在你的 iPhone 本地应用沙盒内。',
          privacyClauses: [
            {
              heading: '1. 完全本机离线处理与零数据收集',
              body: '清笺不要求注册账号，不集成任何第三方广告、统计分析、崩溃追踪或行为画像 SDK，不收集、不存储、不传输、不出售也不向任何第三方共享任何个人身份信息、文档内容、使用遥测或设备标识符。所有扫描增强、曲面展平、去阴影、去手写、去摩尔纹、智能消除、文字/版面/公式识别、条码识别及 PDF/Word/Excel 导出均在你的设备本地离线完成，绝不会向任何远端服务器上传你的文件或图片。',
            },
            {
              heading: '2. 相机、相册与通讯录权限按需使用',
              body: '本应用仅在你主动触发相关功能时请求系统权限：相机权限（NSCameraUsageDescription）用于实时识别文档边缘与拍摄扫描；相册读写权限（NSPhotoLibraryUsageDescription / NSPhotoLibraryAddUsageDescription）用于导入已有图片或将扫描结果保存至相册；通讯录权限（NSContactsUsageDescription）仅在你点击将扫描识别出的名片保存为联系人时使用。你可以随时在 iOS 系统设置中撤销任何权限。',
            },
            {
              heading: '3. 本地沙盒存储与系统钥匙串隐私锁',
              body: '你的文档原图、增强后图片、手写电子签名、SQLite 数据库及 cjkfts5 全文检索索引均保存在本机受系统数据保护（Complete Until First User Authentication）机制保护的应用沙盒目录中；若你启用统一隐私锁，隐私密码仅经过安全哈希/加密存储在 iOS 系统钥匙串（Keychain）中。本应用不提供云端同步服务，卸载应用将清除应用内全部本地数据。',
            },
            {
              heading: '4. 像素级真脱敏与元数据/OCR 清理',
              body: '当你使用「敏感脱敏」（实黑、实白或马赛克）或「智能消除」并保存页面时，应用会将遮盖与修复结果永久重绘为位图像素，自动剥离图片中的 EXIF 与 GPS 位置等元数据，并同步清除被遮盖区域的 OCR 文本与条码记录，防止敏感内容残留在导出的可搜索 PDF 文本层或本地全文检索结果中。',
            },
            {
              heading: '5. App 内购买与 Apple 账单处理',
              body: '当你通过 Apple 原生 StoreKit 2 购买、试用或恢复清笺 Pro（年度订阅或终身买断）时，支付结算、订阅状态验证与 Apple 家人共享授权全部由 Apple App Store 安全处理。开发者无法获取你的 Apple 账户凭据、支付卡号或账单地址。',
            },
            {
              heading: '6. 政策更新与联系方式',
              body: '若未来因功能演进或合规要求需要修订本隐私政策，更新后的版本将同步发布于本页面及应用内「设置 → 隐私政策」中并注明生效日期。如有任何隐私相关问题或数据保护咨询，请通过电子邮件 twn39@163.com 或 GitHub（@twn39）联系开发者。',
            },
          ],
          termsSummary:
            '下载、安装或使用清笺（DocScanner）即表示你同意遵守以下使用条款以及 Apple 官方标准许可应用程序最终用户许可协议（Standard EULA：https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）。',
          termsClauses: [
            {
              heading: '1. 软件许可与合法使用范围',
              body: '清笺（DocScanner）依据 Apple 标准许可应用程序最终用户许可协议（Standard EULA，https://www.apple.com/legal/internet-services/itunes/dev/stdeula/）以许可而非出售的方式向你提供，仅限你在受支持的 iOS 设备上用于合法的个人、学习或办公文档扫描与编辑。未经开发者书面授权，不得对应用或内置模型资源进行反向工程、再分发或冒用品牌标识。',
            },
            {
              heading: '2. 免费功能、Pro 自动续费订阅与终身买断条款',
              body: '清笺永久免费提供基础文档扫描、滤镜、单页离线 OCR、像素级真脱敏、1:1 A4 证件拼版、无水印可搜索 PDF 导出及 PDF 合并拆页，并为免费用户默认提供 10 次 Pro 高级功能完整体验。清笺 Pro 提供两种 StoreKit 2 内购方案：（a）年度 Pro 自动续费订阅（符合条件的新用户可享 7 天免费试用）：费用将在确认购买或免费试用结束时从你的 Apple ID 账户扣取，若你在试用期结束前购买订阅，未使用的免费试用部分将自动失效；订阅将在当前周期结束前 24 小时内按当期价格自动续费，你可随时前往 iOS「系统设置 → Apple 账户 → 订阅」管理或取消自动续费；（b）终身 Pro 买断：非消耗型一次性付费，永久有效且无自动续费。两种方案均支持通过同一 Apple 账户恢复购买并支持 Apple 家人共享；所有付款、续费与退款事务均由 Apple App Store 统一处理并受其条款约束。',
            },
            {
              heading: '3. 用户内容合规责任',
              body: '你对通过本应用扫描、编辑、脱敏、签名、导出或分享的所有文档内容承担全部法律责任。请严格遵守所在地区关于著作权、商业秘密、个人隐私保护及身份证明文件使用的适用法律法规，不得将本应用用于伪造、篡改凭证或任何违法用途。',
            },
            {
              heading: '4. 端侧 AI 识别与导出结果核对',
              body: '本应用的文字识别（OCR）、版面还原、表格转 Excel、数学公式转 LaTeX、条码识别、名片解析及票据日期金额提取均由端侧模型自动完成，识别准确度可能受拍摄光线、纸张折痕、清晰度或复杂排版影响。在用于合同、财务、法律或考试等正式场景前，请务必人工逐项核对结果。',
            },
            {
              heading: '5. 纯本地数据存储、备份与免责声明',
              body: '本应用按“现状（AS IS）”提供，且出于隐私保护默认不提供任何云端同步服务，请你定期导出并妥善备份重要文档。在适用法律允许的最大范围内，开发者不对因设备遗失、损坏、系统清理、卸载应用或忘记统一隐私密码导致的数据无法恢复，或因使用本应用产生的任何间接、附带或衍生损失承担责任。',
            },
            {
              heading: '6. 开源组件致谢、知识产权与联系方式',
              body: '清笺集成多项端侧开源模型与工程组件，包括遵循 CC BY 4.0 协议的 ModelPiper PiperSR 等，相关开源组件的版权与许可归原作者所有。清笺应用代码、界面设计、图标与文档版权归 Weinan Tang（bitsbyteslab）所有，Copyright © 2026 Weinan Tang，保留所有权利。Apple、iPhone、iOS、Core ML、Metal 与 App Store 为 Apple Inc. 的注册商标。如需技术支持或条款咨询，请联系 twn39@163.com。',
            },
          ],
        },
      },
      en: {
        displayName: 'DocScanner — Offline PDF Scan',
        category: 'Document Intelligence · On-Device OCR',
        accessTier: 'iOS 18.6+ · App Store',
        tagline:
          '100% offline on-device AI document scanner uniting 10 local CoreML models for page flattening, shadow & handwriting removal, 50-language OCR, and DOCX/XLSX/LaTeX export',
        summary:
          'DocScanner turns your iPhone into a fast, crisp, 100% offline document scanner and document intelligence studio. No account, no internet required, and zero cloud uploads—real-time border detection, perspective straightening, curved book flattening, deep shadow removal, exam handwriting erasure, screen moire removal, 2x print super-resolution, 50-language offline OCR, layout analysis, tables to Excel (.xlsx), math equations to LaTeX, and layout-preserving Word (.docx) export all run locally on-device. Pixel-true redaction is free forever—permanently baking pixels, stripping EXIF/GPS metadata, and scrubbing covered OCR text—paired with an all-in-one PDF toolbox (watermark-free searchable PDFs, merge/split, compression, password encryption, anti-theft watermarks, handwritten e-signatures, and long image stitching). Core scanning, filters, single-page OCR, redaction, 1:1 A4 ID layouts, and watermark-free PDFs are free forever with 10 complimentary Pro uses included; DocScanner Pro offers an Annual Subscription (with a 7-day free trial) or a one-time Lifetime purchase, both supporting Apple Family Sharing.',
        highlights: [
          'Centralized MLResourceCoordinator (2-slot LRU cap + memory-pressure eviction) orchestrates 10 on-device CoreML models across Apple Neural Engine and Metal GPU',
          'Full-stack paper restoration: ArbDR curved page unwarping, DocShadow/GCDRNet shadow removal, DocUnfold handwriting erasure, Freqformer demoire, LaMa smart erase & PiperSR 2x print upscaling',
          'Structured offline document understanding: 50-language PP-OCRv6, 25-class PP-DocLayoutV4 reading-order analysis, and PP-FormulaNet LaTeX recognition exporting real .docx & .xlsx files',
          'Pixel-true redaction & local-first privacy: GRDB SQLite WAL + embedded cjkfts5 search, Keychain privacy lock, and destructive redaction that strips EXIF/GPS and scrubs hidden OCR text',
        ],
        faqs: [
          {
            q: 'Does DocScanner require an account or upload my scanned documents to the cloud?',
            a: 'No. DocScanner requires no sign-up and never uploads your scans or documents to any server. All 10 CoreML models, Metal shaders, 50-language OCR, layout/formula recognition, and PDF/Word/Excel exports execute 100% offline on your iPhone, with all files stored strictly inside your local app sandbox.',
          },
          {
            q: 'What is free forever vs. DocScanner Pro? How do the subscription and Lifetime unlock work?',
            a: 'Core scanning, filters, single-page offline OCR, pixel-true redaction, 1:1 A4 ID layouts, watermark-free searchable PDF export, and lossless PDF merge/extract are free forever, plus every free user receives 10 complimentary Pro uses. DocScanner Pro via StoreKit 2 is available as an Annual Subscription (with a 7-day free trial for eligible new subscribers) or a one-time Lifetime purchase—both support Apple Family Sharing, and subscriptions can be canceled anytime in Settings > Apple Account > Subscriptions.',
          },
          {
            q: 'What makes DocScanner’s redaction and Smart Erase "pixel-true"?',
            a: 'Many PDF tools merely place a removable black overlay on top of underlying pixels and text. When you save a redaction or LaMa Smart Erase in DocScanner, pixels are destructively rebaked, EXIF and GPS metadata are stripped, and any covered OCR lines and barcodes are permanently scrubbed so hidden text never leaks into searchable PDF layers or local full-text search.',
          },
          {
            q: 'How does DocScanner run 10 CoreML models smoothly without exhausting iPhone memory?',
            a: 'All 10 CoreML engines are governed by MLResourceCoordinator, enforcing a strict 2-slot LRU residency cap, available-memory thresholds, system memory-pressure eviction, and background trimming. Multi-page batch OCR, filtering, PDF export, and long-image stitching stream pages directly from disk inside per-page autoreleasepools.',
          },
        ],
        legal: {
          effectiveDate: '2026-12-14',
          contactEmail: 'twn39@163.com',
          privacySummary:
            'DocScanner is engineered on a strict 100% On-Device Offline Processing, Zero Data Collection, Zero Cloud Upload, and Zero Third-Party Tracking architecture. All scanned documents, OCR indices, and handwritten signatures remain strictly in your iPhone’s local app sandbox.',
          privacyClauses: [
            {
              heading: '1. 100% Offline On-Device Processing & Zero Data Collection',
              body: 'DocScanner requires no account, contains zero third-party advertising, analytics, crash-reporting, or behavioral tracking SDKs, and does not collect, store, transmit, sell, or share any personal information, scanned documents, usage telemetry, or device identifiers. Every scan enhancement, curved unwarp, shadow/handwriting/moire removal, smart erase, OCR/layout/formula recognition, barcode scan, and PDF/Word/Excel export executes entirely offline on your device.',
            },
            {
              heading: '2. On-Demand Camera, Photos & Contacts Permissions',
              body: 'System permissions are requested only when you actively invoke a feature: Camera (NSCameraUsageDescription) for live document edge detection and capture; Photo Library read/write (NSPhotoLibraryUsageDescription / NSPhotoLibraryAddUsageDescription) for importing existing photos or saving scans to Photos; and Contacts (NSContactsUsageDescription) solely when you choose to save a scanned business card to Contacts. You may revoke any permission at any time in iOS Settings.',
            },
            {
              heading: '3. Local Sandbox Storage & Keychain Privacy Lock',
              body: 'Original and enhanced page images, handwritten signatures, the SQLite database, and the cjkfts5 full-text search index are stored exclusively inside your local iOS app sandbox protected by Complete Until First User Authentication file protection. If you enable the unified Privacy Lock, your passcode is stored encrypted/hashed solely in the iOS Keychain. Because DocScanner offers no cloud sync, uninstalling the app permanently removes all local app data.',
            },
            {
              heading: '4. Pixel-True Redaction & Metadata / OCR Scrubbing',
              body: 'When you apply Redaction (solid black, solid white, or mosaic) or Smart Erase and save a page, DocScanner destructively rebakes pixels, strips EXIF and GPS location metadata, and permanently scrubs overlapping OCR text lines and barcode records so covered information never leaks into exported searchable PDFs or local search results.',
            },
            {
              heading: '5. In-App Purchases & Apple Billing',
              body: 'When you subscribe to, trial, purchase, or restore DocScanner Pro (Annual Subscription or Lifetime) via native StoreKit 2, payment processing, entitlement verification, and Apple Family Sharing are handled exclusively by the Apple App Store. The developer never receives your Apple Account credentials, payment method, or billing address.',
            },
            {
              heading: '6. Policy Updates & Contact',
              body: 'If this Privacy Policy is updated in the future, the revised version and effective date will be published on this page and inside the app under Settings → Privacy Policy. For any privacy inquiries, contact twn39@163.com or GitHub (@twn39).',
            },
          ],
          termsSummary:
            'By downloading, installing, or using DocScanner, you agree to these Terms of Use together with the Apple Standard Licensed Application End User License Agreement (Standard EULA: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/).',
          termsClauses: [
            {
              heading: '1. License & Permitted Use',
              body: 'DocScanner is licensed, not sold, to you for lawful personal, academic, or business document scanning and editing on supported iOS devices under the Apple Standard Licensed Application End User License Agreement (Standard EULA, https://www.apple.com/legal/internet-services/itunes/dev/stdeula/). You may not reverse-engineer, redistribute, or misrepresent the application, its bundled models, or its trademarks without prior written permission.',
            },
            {
              heading: '2. Free Tier, Auto-Renewing Annual Pro Subscription & Lifetime Purchase',
              body: 'Core scanning, filters, single-page offline OCR, pixel-true redaction, 1:1 A4 ID layouts, watermark-free searchable PDF export, and lossless PDF merge/extract are free forever, and free users receive 10 complimentary Pro uses. DocScanner Pro offers two StoreKit 2 purchase options: (a) Annual Pro Auto-Renewing Subscription (with a 7-day free trial for eligible new subscribers): payment is charged to your Apple ID at confirmation of purchase or at the end of the free trial, and any unused portion of a free trial is forfeited when you purchase a subscription; the subscription automatically renews at the applicable price within 24 hours prior to the end of the current period unless canceled at least 24 hours before renewal in iOS Settings > Apple Account > Subscriptions; (b) Lifetime Pro: a one-time non-consumable purchase with permanent access and no auto-renewal. Both options support purchase restoration and Apple Family Sharing. All payments, renewals, and refunds are managed exclusively by the Apple App Store.',
            },
            {
              heading: '3. User Content & Legal Responsibility',
              body: 'You bear sole responsibility for all documents scanned, edited, redacted, signed, exported, or shared with DocScanner. You agree to comply with all applicable copyright, confidentiality, personal data protection, and identification-document laws in your jurisdiction and not to use the app for forgery or unlawful purposes.',
            },
            {
              heading: '4. Verification of On-Device AI Recognition Results',
              body: 'Text recognition (OCR), layout reconstruction, table-to-Excel conversion, math-to-LaTeX recognition, barcode decoding, business card parsing, and receipt extraction are performed automatically by on-device models and may be affected by lighting, paper folds, blur, or complex layouts. Always verify recognized output manually before relying on it for legal, financial, contractual, or official use.',
            },
            {
              heading: '5. Local Data Backup, No Warranty & Limitation of Liability',
              body: 'DocScanner is provided "as is" without warranties of any kind and intentionally omits cloud synchronization to preserve privacy. You are responsible for regularly exporting and backing up important documents. To the maximum extent permitted by applicable law, the developer shall not be liable for unrecoverable local data due to device loss, damage, system cleanup, app deletion, or a forgotten privacy passcode, nor for any indirect, incidental, or consequential damages.',
            },
            {
              heading: '6. Open-Source Attributions, Intellectual Property & Contact',
              body: 'DocScanner incorporates on-device open-source models and libraries, including ModelPiper PiperSR licensed under CC BY 4.0; all third-party rights remain with their respective authors. All DocScanner application code, visual assets, icons, and documentation are Copyright © 2026 Weinan Tang (bitsbyteslab). All rights reserved. Apple, iPhone, iOS, Core ML, Metal, and App Store are trademarks of Apple Inc. For support or legal inquiries, contact twn39@163.com.',
            },
          ],
        },
      },
    },
  },
  {
    slug: 'corehud',
    name: 'CoreHUD',
    codeName: 'APP STORE · ID 6842302319',
    bundleId: 'com.curry.tang.CoreHUD',
    appStoreId: '6842302319',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/corehud/id6842302319?mt=12',
      en: 'https://apps.apple.com/us/app/corehud/id6842302319?mt=12',
    },
    iconPath: '/images/apps/corehud.png',
    version: 'v1.0',
    deliveryModel: 'macOS',
    slaMetric: 'com.curry.tang.CoreHUD',
    scaleMetric: 'Swift 6 · Rust C FFI · AppKit NSPanel · Metal 3 · StoreKit 2',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'Swift 6 / AppKit & SwiftUI', percent: 67.2, color: '#F05138' },
      { name: 'Rust (Telemetry Core)', percent: 31.9, color: '#DEA584' },
      { name: 'C FFI', percent: 0.9, color: '#555555' },
    ],
    specs: [
      {
        labelZh: '原生遥测内核',
        labelEn: 'Telemetry Core',
        value: 'Zero-Allocation Rust Static Library via C FFI (sysctl · Mach · IOKit)',
      },
      {
        labelZh: '图形与 GPU 监测',
        labelEn: 'GPU & Rendering',
        value: 'Metal 3 GPU + Renderer/Tiler + Unified VRAM · Single-Pass Metal Canvas',
      },
      {
        labelZh: '交互与合规分发',
        labelEn: 'UI & Distribution',
        value: 'Swift 6 · AppKit NSPanel + SwiftUI · Mac App Store Sandbox · StoreKit 2',
      },
    ],
    i18n: {
      zh: {
        displayName: 'CoreHUD — Mac 系统性能悬浮监控',
        category: 'System Telemetry · macOS 原生悬浮 HUD',
        accessTier: 'macOS 15+ · Mac App Store',
        tagline: '基于 Swift 6 与零分配 Rust 遥测内核打造的轻量级 macOS 桌面悬浮与菜单栏硬件监控工具',
        summary:
          '专为 macOS 15+ 与 Apple Silicon 打造的原生实时硬件监控 HUD。底层通过零堆分配 Rust 静态库经由 C FFI 采集 sysctl、Mach、IOKit 与 Metal 3 公开系统指标，上层以 AppKit 非抢占式浮动 NSPanel 与 SwiftUI 呈现桌面悬浮卡片及菜单栏实时状态，覆盖 CPU P-Core/E-Core 核心矩阵、Metal 3 GPU 与 Renderer/Tiler 管线、统一显存（VRAM）、内存压力与 Swap、网络实时吞吐及 APFS 多卷磁盘 I/O。严格运行于 Mac App Store 沙盒内，零后台提权守护进程、零联网权限、绝不扫描其他应用进程。基础概览卡片、菜单栏实时监控、明暗双主题与自定义刷新率永久免费；CoreHUD Pro 提供一次性买断永久解锁（支持家人共享、零订阅），开启 5 个独立硬件详情面板、Mini HUD 迷你模式与磁吸边缘对齐。',
        highlights: [
          '零堆分配 Rust 遥测引擎（crates/corehud_core）通过 C FFI 对接 Swift 6，就地差量更新避免高频轮询开销',
          '原生 Metal 3 GPU 监控与单遍 Metal Canvas 绘图，实时呈现 P-Core/E-Core 逐核负载、Renderer/Tiler 与统一 VRAM',
          '模块化浮动 NSPanel 架构：支持独立拆分的 CPU/GPU/内存/网络/磁盘面板、Mini HUD 迷你模式与窗口磁吸对齐',
          '100% 符合 Mac App Store 沙盒与隐私规范：纯离线运行、零第三方 SDK、零进程扫描，内置 8 国语言与明暗双主题',
        ],
        faqs: [
          {
            q: 'CoreHUD 支持哪些 macOS 版本与机型？需要安装额外后台服务或内核扩展吗？',
            a: 'CoreHUD 原生支持 macOS 15 及以上版本，针对 Apple Silicon 深度优化并兼容 Intel Mac。应用 100% 运行在 Mac App Store 官方沙盒内，仅调用 sysctl、Mach、IOKit 与 Metal 公开接口，无需安装任何外部 Helper 守护进程、Root 权限或内核扩展。',
          },
          {
            q: '免费版与 CoreHUD Pro 有什么区别？是订阅制吗？',
            a: '非订阅制。免费版永久提供系统概览 HUD 悬浮窗、菜单栏实时监控、Bright Sky 浅色与 Deep Slate 深色双主题、自定义刷新率（0.5s / 1s / 2s / 5s）及 8 种界面语言；CoreHUD Pro 为基于 StoreKit 2 的一次性终身买断（支持家人共享），解锁 5 个独立硬件详情面板（CPU、GPU、内存、网络、磁盘）、Mini HUD 迷你悬浮模式以及多窗口磁吸对齐。',
          },
          {
            q: '为什么采用 Rust + Swift 6 混合架构？对系统资源占用如何？',
            a: '底层硬件采样由零堆分配的 Rust 静态库通过 C FFI 完成，配合 Swift 侧的就地差量快照更新与单遍 Metal Canvas 渲染，避免在每秒刷新循环中产生额外堆分配和冗余 SwiftUI 视图失效，确保在长时间驻留桌面或菜单栏时保持极低的 CPU 与能耗占用。',
          },
          {
            q: 'CoreHUD 会收集用户数据或扫描电脑上运行的其他软件吗？',
            a: '完全不会。CoreHUD 不具备网络访问权限、不集成任何第三方统计或崩溃追踪 SDK，也绝不调用进程遍历接口读取其他应用的 PID、内存或活动信息。所有硬件指标均在本地内存中实时采样并即时渲染，绝不离开你的 Mac。',
          },
        ],
        legal: {
          effectiveDate: '2026-12-03',
          contactEmail: 'twn39@163.com',
          privacySummary:
            'CoreHUD 坚持“零数据收集、100% 本地离线运行、零进程扫描”的隐私设计原则。本应用严格运行在 macOS App Sandbox 沙盒环境内，无联网权限，不收集、不存储、不传输也不共享任何个人数据。',
          privacyClauses: [
            {
              heading: '1. 零数据收集',
              body: 'CoreHUD 不收集、不存储、不传输、不出售也不向任何第三方共享任何个人身份信息、使用行为分析、遥测上报、崩溃日志、IP 地址或设备标识符。',
            },
            {
              heading: '2. 100% 本地离线硬件采样',
              body: '所有 CPU、Metal 3 GPU、统一显存、内存压力与 Swap、热状态、磁盘 I/O 及网络接口吞吐指标，均仅通过 macOS 公开系统 API（sysctl、Mach、IOKit 与 Metal）在你的 Mac 本地内存中实时采样并展示，绝不会写入远端服务器或离开你的设备。',
            },
            {
              heading: '3. 严格 App Store 沙盒与零进程扫描',
              body: 'CoreHUD 严格运行在 macOS App Sandbox 沙盒中，不包含网络客户端/服务端权限、不包含任何第三方追踪或广告 SDK，且绝不扫描、枚举或读取设备上其他应用程序的进程列表、窗口内容或用户活动。',
            },
            {
              heading: '4. 仅保存在本机的偏好设置',
              body: '应用仅通过 macOS 本地 UserDefaults 在你的设备上保存界面与使用偏好（包括外观主题、界面语言、刷新频率、面板显示开关及窗口停靠坐标），这些配置完全受本地系统控制，卸载应用或清除偏好即可移除。',
            },
            {
              heading: '5. App 内购买与 Apple 账单处理',
              body: '当你通过 Apple 原生 StoreKit 2 购买或恢复 CoreHUD Pro（一次性买断）时，支付结算、票据校验与家人共享授权全部由 Apple App Store 安全处理。开发者无法获取你的 Apple 账户信息、支付卡号或账单地址。',
            },
            {
              heading: '6. 政策更新与联系方式',
              body: '若未来因功能或合规要求需要修订本隐私政策，更新后的版本将同步发布于本页面及应用内“关于 → 隐私政策”中，并注明生效日期。如有任何隐私相关问题，请通过电子邮件 twn39@163.com 或 GitHub（@twn39）联系开发者。',
            },
          ],
          termsSummary:
            '下载、安装或使用 CoreHUD 即表示你同意遵守以下使用条款以及 Apple 官方标准许可应用程序最终用户许可协议（Standard EULA）。',
          termsClauses: [
            {
              heading: '1. 软件许可与使用范围',
              body: 'CoreHUD 依据 Apple 标准许可应用程序最终用户许可协议（Standard EULA）以许可而非出售的方式向你提供，仅限你在受支持的 macOS 设备上出于合法目的个人或商业使用。未经开发者书面授权，不得对应用进行反向工程、再分发或冒用品牌标识。',
            },
            {
              heading: '2. 免费功能与 CoreHUD Pro 一次性买断',
              body: 'CoreHUD 免费提供系统概览 HUD、菜单栏监控、明暗双主题、刷新频率调节及多语言支持。CoreHUD Pro 为非消耗型一次性买断内购项目（无自动续费订阅），支持通过同一 Apple 账户在多台 Mac 上恢复购买并支持 Apple 家人共享。所有付款、退款与账单事务均遵循 Apple App Store 服务条款。',
            },
            {
              heading: '3. 硬件遥测数据参考说明',
              body: 'CoreHUD 仅通过 macOS 公开系统接口（sysctl、Mach、IOKit 与 Metal）实时采集系统级硬件运行状态。由于不同芯片架构、macOS 版本及沙盒采样策略的客观差异，所展示的数值仅供状态参考与性能诊断辅助，不构成实验室计量精度承诺。',
            },
            {
              heading: '4. 免责声明与责任限制',
              body: '本应用按“现状（AS IS）”提供，不作任何明示或默示的适销性、特定用途适用性或不侵权担保。在适用法律允许的最大范围内，开发者不对因安装、使用或无法使用本应用而产生的任何直接、间接、附带或衍生损失承担责任。',
            },
            {
              heading: '5. 知识产权与联系方式',
              body: 'CoreHUD 的软件代码、视觉设计、图标与文档版权归 Weinan Tang（bitsbyteslab）所有，Copyright © 2026 Weinan Tang，保留所有权利。Apple、macOS、Apple Silicon、Metal 与 App Store 为 Apple Inc. 的注册商标。如需支持或条款咨询，请联系 twn39@163.com。',
            },
          ],
        },
      },
      en: {
        displayName: 'CoreHUD — Mac System Monitor',
        category: 'System Telemetry · macOS Floating HUD',
        accessTier: 'macOS 15+ · Mac App Store',
        tagline:
          'Ultra-lightweight macOS floating desktop & menu bar hardware monitor powered by Swift 6 and a zero-allocation Rust telemetry core',
        summary:
          'A native real-time hardware monitor built for macOS 15+ and Apple Silicon. CoreHUD pairs a zero-allocation Rust telemetry engine bridged over C FFI (sampling public sysctl, Mach, IOKit, and Metal 3 APIs) with non-intrusive floating AppKit NSPanel cards and a live menu bar HUD—tracking per-core P-Core/E-Core CPU load, Metal 3 GPU utilization with Renderer/Tiler stages and unified VRAM, memory pressure and swap, live network throughput, and APFS multi-volume disk I/O. Strictly Mac App Store sandboxed with zero helper daemons, zero network entitlements, and zero process scanning. The Overview HUD, live menu bar monitor, Bright Sky & Deep Slate themes, and custom refresh rates are free forever; CoreHUD Pro is a one-time Lifetime unlock via StoreKit 2 (Family Sharing supported, no subscriptions) that adds 5 dedicated hardware detail panels, Mini HUD compact mode, and magnetic panel snapping.',
        highlights: [
          'Zero-allocation Rust telemetry engine (crates/corehud_core) bridged to Swift 6 via C FFI with in-place diff updates',
          'Native Metal 3 GPU telemetry & single-pass Metal Canvas charts for per-core P-Core/E-Core CPU, Renderer/Tiler, and unified VRAM',
          'Modular floating AppKit NSPanel architecture: 5 detachable hardware cards, edge-dockable Mini HUD, and magnetic snapping',
          '100% Mac App Store Sandbox compliant: fully offline, zero third-party SDKs, zero process scanning, 8 languages & dual themes',
        ],
        faqs: [
          {
            q: 'Which macOS versions and Macs does CoreHUD support? Does it require a background daemon?',
            a: 'CoreHUD natively targets macOS 15+, optimized for Apple Silicon and compatible with Intel Macs. It runs 100% inside the Mac App Store Sandbox using only public sysctl, Mach, IOKit, and Metal APIs—no external helper daemon, root privileges, or kernel extensions required.',
          },
          {
            q: 'What is included for free vs. CoreHUD Pro? Is there a subscription?',
            a: 'There is no subscription. The Overview desktop HUD, live menu bar monitor, Bright Sky (light) and Deep Slate (dark) themes, custom refresh intervals (0.5s / 1s / 2s / 5s), and all 8 languages are free forever. CoreHUD Pro is a one-time Lifetime purchase via StoreKit 2 (with Family Sharing) that unlocks the 5 dedicated detail panels (CPU, GPU, Memory, Network, Disk), Mini HUD compact mode, and magnetic panel snapping.',
          },
          {
            q: 'Why combine Rust and Swift 6, and how lightweight is the runtime footprint?',
            a: 'High-frequency hardware polling runs inside a zero-allocation Rust static library over C FFI, paired with in-place snapshot diffing in Swift 6 and single-pass Metal Canvas rendering to avoid per-tick heap allocations and redundant SwiftUI redraws—keeping CPU and energy impact minimal while docked on your desktop or menu bar.',
          },
          {
            q: 'Does CoreHUD collect personal data or inspect other running applications?',
            a: 'No. CoreHUD has no network entitlements, includes zero third-party analytics or crash-reporting SDKs, and never scans or inspects other applications’ PIDs, memory, or user activity. Every metric is sampled in local memory and never leaves your Mac.',
          },
        ],
        legal: {
          effectiveDate: '2026-12-03',
          contactEmail: 'twn39@163.com',
          privacySummary:
            'CoreHUD is built on a strict Zero Data Collection, 100% local offline telemetry, and zero process-scanning architecture. The app runs entirely within the macOS App Sandbox without network permissions and never collects, stores, transmits, or shares personal data.',
          privacyClauses: [
            {
              heading: '1. Zero Data Collection',
              body: 'CoreHUD does not collect, store, transmit, sell, or share any personal information, usage analytics, telemetry reports, crash logs, IP addresses, or device identifiers with the developer or any third party.',
            },
            {
              heading: '2. 100% Local & Offline Hardware Telemetry',
              body: 'All CPU, Metal 3 GPU, unified VRAM, memory pressure and swap, thermal state, disk I/O, and network throughput metrics are sampled strictly in memory on your Mac using public macOS APIs (sysctl, Mach, IOKit, and Metal) and never leave your device.',
            },
            {
              heading: '3. App Store Sandbox & Zero Process Scanning',
              body: 'CoreHUD operates strictly inside the macOS App Sandbox with no network client/server entitlements, no third-party analytics or advertising SDKs, and zero process-level scanning of other applications, windows, or user activity.',
            },
            {
              heading: '4. Local Preferences Only',
              body: 'Only your local display and layout preferences (appearance theme, interface language, refresh interval, panel visibility toggles, and window coordinates) are stored locally in macOS UserDefaults on your device. Removing the app or clearing its preferences deletes these settings.',
            },
            {
              heading: '5. In-App Purchases & Apple Billing',
              body: 'When you purchase or restore CoreHUD Pro (Lifetime) via native StoreKit 2, payment processing, receipt verification, and Family Sharing entitlements are handled exclusively by Apple App Store. The developer never receives your Apple Account details, payment credentials, or billing address.',
            },
            {
              heading: '6. Policy Updates & Contact',
              body: 'If this Privacy Policy is updated in the future, the revised version and effective date will be published on this page and inside the app under About → Privacy Policy. For privacy questions, contact twn39@163.com or GitHub (@twn39).',
            },
          ],
          termsSummary:
            'By downloading, installing, or using CoreHUD, you agree to these Terms of Use together with the Apple Standard Licensed Application End User License Agreement (Standard EULA).',
          termsClauses: [
            {
              heading: '1. License & Permitted Use',
              body: 'CoreHUD is licensed, not sold, to you for lawful use on supported macOS devices under the Apple Standard Licensed Application End User License Agreement (Standard EULA). You may not reverse-engineer, redistribute, or misrepresent the application or its trademarks without prior written permission.',
            },
            {
              heading: '2. Free Tier & CoreHUD Pro Lifetime Unlock',
              body: 'CoreHUD provides the Overview HUD, live menu bar monitor, dual themes, refresh controls, and localization free of charge. CoreHUD Pro is an optional non-consumable one-time Lifetime in-app purchase (no recurring subscription) supporting purchase restoration across your Macs and Apple Family Sharing. All payments, refunds, and billing inquiries are governed by Apple App Store terms.',
            },
            {
              heading: '3. Hardware Telemetry Informational Disclaimer',
              body: 'CoreHUD displays real-time, system-wide hardware telemetry sampled via public macOS APIs (sysctl, Mach, IOKit, and Metal). Readings are provided for informational and diagnostic reference only and may vary across hardware architectures, macOS versions, and sandbox telemetry boundaries.',
            },
            {
              heading: '4. No Warranty & Limitation of Liability',
              body: 'CoreHUD is provided "as is" without warranties of any kind, express or implied, including merchantability, fitness for a particular purpose, or non-infringement. To the maximum extent permitted by applicable law, the developer shall not be liable for any direct, indirect, incidental, or consequential damages arising from your use of or inability to use the application.',
            },
            {
              heading: '5. Intellectual Property & Contact',
              body: 'All CoreHUD software code, visual assets, icons, and documentation are Copyright © 2026 Weinan Tang (bitsbyteslab). All rights reserved. Apple, macOS, Apple Silicon, Metal, and App Store are trademarks of Apple Inc. For support or legal inquiries, contact twn39@163.com.',
            },
          ],
        },
      },
    },
  },
  {
    slug: 'espresso',
    name: 'Espresso',
    codeName: 'APP STORE · ID 6802915035',
    bundleId: 'com.curry.tang.espresso',
    appStoreId: '6802915035',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/espresso-%E7%9C%9F%E5%AE%9E%E8%89%B2%E5%BD%A9%E8%83%B6%E7%89%87%E7%9B%B8%E6%9C%BA/id6802915035',
      en: 'https://apps.apple.com/us/app/espresso-true-color-film-cam/id6802915035',
    },
    iconPath: '/images/apps/espresso.png',
    version: 'v1.7.18',
    deliveryModel: 'iOS',
    slaMetric: 'com.curry.tang.espresso',
    scaleMetric: 'Swift 6 · Metal 3D LUT · Bayer RAW · CoreML ANE',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'Swift 6 / SwiftUI', percent: 79.5, color: '#F05138' },
      { name: 'Metal Shaders', percent: 14.0, color: '#8f57e6' },
      { name: 'CoreML / Color Math', percent: 6.5, color: '#10b981' },
    ],
    specs: [
      { labelZh: '色彩与渲染管线', labelEn: 'Color & GPU Pipeline', value: 'Metal 3D .cube LUT Render + Compute Shaders' },
      { labelZh: '底片显影引擎', labelEn: 'RAW Development', value: 'Scene-Referred Bayer CFA & Apple ProRAW Linear' },
      { labelZh: '端侧神经网络', labelEn: 'Neural Engine', value: 'CoreML ANE PiperSR-2x Telephoto Super-Resolution' },
    ],
    i18n: {
      zh: {
        displayName: 'Espresso — 真实色彩胶片相机',
        category: 'Computational Photography · 计算摄影',
        accessTier: 'iOS · App Store',
        tagline: '基于 Metal 3D LUT 实时渲染与场景线性 Bayer RAW 显影的专业胶片模拟相机',
        summary:
          '将严谨色彩科学（Bradford / CAT16 色适应、OETF 曲线、卤化高光溢出 Halation 与物理颗粒模型）注入 iOS 实时取景器与 Metal 计算着色器成片管线，还原富士、柯达、徕卡与理光经典胶片质感。',
        highlights: [
          '实时 MTKView Metal 渲染管线与后台 Actor 隔离的 Metal Compute 全分辨率暗房成片引擎',
          '自研无 UI 依赖色彩数学核心包 EspressoCore（支持单帧 Bayer RAW 与 Apple ProRAW 线性解码）',
          '集成 CoreML ANE 2x 神经超分（PiperSR-2x）、相机控制扩展（Camera Control）与暗房画框排印引擎',
        ],
        faqs: [
          {
            q: 'Espresso 支持哪些平台与 RAW 格式？',
            a: 'Espresso 为原生 iOS 应用，底层 EspressoCore 支持单帧 Bayer CFA RAW 与 Apple ProRAW 的场景线性解码。',
          },
          {
            q: '实时胶片色彩模拟管线是如何工作的？',
            a: '采用 Bradford / CAT16 色适应、OETF 曲线与 Metal 3D .cube LUT 实时取景渲染，成片阶段由后台 Actor 隔离的 Metal Compute 着色器与 CoreML ANE PiperSR-2x 2x 超分协同完成。',
          },
        ],
      },
      en: {
        displayName: 'Espresso — True Color Film Cam',
        category: 'Computational Photography · iOS',
        accessTier: 'iOS · App Store',
        tagline: 'Real-time Metal 3D LUT film-simulation camera with scene-referred Bayer RAW development',
        summary:
          'Brings color-accurate film science (Bradford/CAT16 chromatic adaptation, halation, bloom, organic grain, and spline tone curves) to both a 60fps Metal live viewfinder and full-resolution Metal compute photo processing.',
        highlights: [
          'Dual GPU architecture: MTKView live render pass + actor-isolated Metal compute darkroom pipeline',
          'Headless EspressoCore color-science engine with scene-referred Bayer CFA & Apple ProRAW strategies',
          'CoreML ANE PiperSR-2x neural super-resolution, iOS Camera Control widget & EXIF border typography',
        ],
        faqs: [
          {
            q: 'Which platforms and RAW formats does Espresso support?',
            a: 'Espresso is a native iOS application whose EspressoCore engine decodes both single-frame Bayer CFA RAW and Apple ProRAW in scene-referred linear space.',
          },
          {
            q: 'How does the real-time film simulation pipeline work?',
            a: 'It pairs a 60fps MTKView Metal 3D .cube LUT viewfinder with Bradford/CAT16 chromatic adaptation, an actor-isolated Metal compute darkroom pipeline, and CoreML ANE PiperSR-2x super-resolution.',
          },
        ],
      },
    },
  },
  {
    slug: 'fangcun',
    name: 'Fangcun',
    codeName: 'APP STORE · ID 6795181081',
    bundleId: 'com.curry.tang.fangcun',
    appStoreId: '6795181081',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/%E6%96%B9%E5%AF%B8-%E9%82%AE%E7%A5%A8%E7%9B%B8%E6%9C%BA/id6795181081',
      en: 'https://apps.apple.com/us/app/fangcun-stamp-camera/id6795181081',
    },
    iconPath: '/images/apps/fangcun.png',
    version: 'v1.1.0',
    deliveryModel: 'iOS',
    slaMetric: 'com.curry.tang.fangcun',
    scaleMetric: 'Swift 6 · GRDB WAL · CJK FTS5 · CKSyncEngine',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'Swift 6 / SwiftUI', percent: 84.2, color: '#F05138' },
      { name: 'C (cjkfts5 SQLite)', percent: 11.4, color: '#555555' },
      { name: 'WidgetKit / CloudKit', percent: 4.4, color: '#3178c6' },
    ],
    specs: [
      { labelZh: '本地搜索引擎', labelEn: 'Full-Text Search', value: 'Custom Embedded CJK FTS5 SQLite Tokenizer' },
      { labelZh: '存储与云同步', labelEn: 'Storage & Sync', value: 'GRDB 7 SQLite WAL + CloudKit CKSyncEngine (LWW)' },
      { labelZh: '无损几何重建', labelEn: 'Stamp Geometry', value: 'Normalized Coordinates + Procedural Perforation' },
    ],
    i18n: {
      zh: {
        displayName: '方寸 — 邮票相机',
        category: 'Creative Camera · 影像手账',
        accessTier: 'iOS 18+ · App Store',
        tagline: '拍摄即创作：融合程序化齿孔几何、本地优先 GRDB 存储与 iCloud 同步的复古邮票相机',
        summary:
          '将日常瞬间定格为可收藏的专属邮票。采用原图与归一化裁切坐标分离的无损存档设计，支持任意分辨率完美重建三档邮票锯齿边缘，并内置地图足迹聚合、日历集邮册与桌面小组件。',
        highlights: [
          '三阶段 Saga 拍摄落盘流水线（Temp → Commit → GRDB WAL + 补偿回滚），确保极端断电零丢图',
          '内嵌自研 cjkfts5 中日韩分词器与 Keyset 游标分页，海量手账札记毫秒级全文检索',
          '基于 CloudKit CKSyncEngine 的软删除墓碑（Tombstone LWW）多端同步与 App Group 小组件快照',
        ],
        faqs: [
          {
            q: '方寸的数据如何存储与多端同步？',
            a: '采用本地优先的 GRDB 7 SQLite WAL 存储与三阶段 Saga 落盘流水线，并通过 Apple CloudKit CKSyncEngine（Tombstone LWW）在你的设备间同步。',
          },
          {
            q: '邮票齿孔裁切会破坏原始照片吗？',
            a: '不会。应用采用原图与归一化裁切坐标分离的无损存档设计，支持任意分辨率下程序化重建三档邮票锯齿边缘，并内嵌 cjkfts5 分词器支持毫秒级检索。',
          },
        ],
      },
      en: {
        displayName: 'Fangcun — Stamp Camera',
        category: 'Creative Camera · Local-First',
        accessTier: 'iOS 18+ · App Store',
        tagline: 'Vintage stamp camera combining procedural perforation geometry, CJK FTS5 & CloudKit sync',
        summary:
          'Turns everyday captures into collectible postage stamps using non-destructive normalized crop coordinates, procedural UIBezierPath perforations, viewport-clustered GPS maps, and tactile stamp albums.',
        highlights: [
          'Three-phase Saga capture pipeline over GRDB 7 SQLite WAL guarantees crash-safe photo persistence',
          'Embedded custom cjkfts5 SQLite tokenizer + keyset pagination for instant CJK full-text search',
          'CloudKit CKSyncEngine tombstone LWW multi-device sync paired with lock-free App Group WidgetKit snapshots',
        ],
        faqs: [
          {
            q: 'How does Fangcun store and sync stamp albums?',
            a: 'Fangcun is local-first on GRDB 7 SQLite WAL with a three-phase Saga persistence pipeline, syncing across your Apple devices via CloudKit CKSyncEngine (tombstone LWW).',
          },
          {
            q: 'Do procedural stamp perforations modify the original photo?',
            a: 'No. Normalized crop coordinates are stored separately from the original image, allowing non-destructive UIBezierPath perforation rendering alongside instant cjkfts5 full-text search.',
          },
        ],
      },
    },
  },
  {
    slug: 'cappuccino',
    name: 'Cappuccino',
    codeName: 'MAC APP STORE · ID 6792465311',
    bundleId: 'com.curry.tang.Cappuccino',
    appStoreId: '6792465311',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/cappuccino-%E6%88%AA%E5%B1%8F%E7%A5%9E%E5%A5%87-ai/id6792465311?mt=12',
      en: 'https://apps.apple.com/us/app/cappuccino-smart-screen-ai/id6792465311?mt=12',
    },
    brewCmd: 'brew install --cask twn39/apps/cappuccino',
    iconPath: '/images/apps/cappuccino.png',
    version: 'v1.3.0',
    deliveryModel: 'macOS',
    slaMetric: 'com.curry.tang.Cappuccino',
    scaleMetric: 'AppKit · ScreenCaptureKit · Vision OCR & AI',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'Swift (Strict Concurrency)', percent: 94.0, color: '#F05138' },
      { name: 'AppKit / CoreGraphics', percent: 6.0, color: '#00ADD8' },
    ],
    specs: [
      { labelZh: '原生桌面框架', labelEn: 'Desktop Architecture', value: 'Pure Programmatic AppKit (Zero Storyboard/XIB)' },
      { labelZh: '并发安全等级', labelEn: 'Concurrency Model', value: 'SWIFT_STRICT_CONCURRENCY = complete (Actor-Isolated)' },
      { labelZh: '采集与视觉引擎', labelEn: 'Capture & Vision', value: 'ScreenCaptureKit + Scroll Merge + Vision OCR / AI' },
    ],
    i18n: {
      zh: {
        displayName: 'Cappuccino — 截屏神器 & AI',
        category: 'macOS Productivity · 原生效率工具',
        accessTier: 'macOS 15+ · Mac App Store',
        tagline: '基于纯代码 AppKit、ScreenCaptureKit 与端侧视觉 AI 构建的 macOS 菜单栏截屏利器',
        summary:
          '摒弃一切 Storyboard/XIB 历史包袱，以 100% 纯代码 AppKit 与 Swift 6 完整数据竞争检查（Strict Concurrency Complete）打造。集区域捕捉、滚动长截图拼接、贴图钉选、矢量标注、端侧 OCR 与多语种 AI 翻译于一体。',
        highlights: [
          '全链路 Actor 隔离与 autoreleasepool 精细内存池控制，常驻菜单栏极低内存占用',
          '基于 ScreenCaptureKit 的高帧率 Retina 窗口捕获与自适应特征点长截图无缝拼接（ImageMerge）',
          '集成 Apple Vision 离线文字识别、智能视觉问答/翻译以及原生矢量标注编辑器',
        ],
        faqs: [
          {
            q: 'Cappuccino 支持哪些 macOS 版本与安装渠道？',
            a: '支持 macOS 15+，可通过 Mac App Store 直接安装，或通过 Homebrew Cask（brew install --cask twn39/apps/cappuccino）获取。',
          },
          {
            q: '截屏、OCR 与滚动长截图采用什么原生技术实现？',
            a: '采用 100% 纯代码 AppKit 与 Swift 6 完整严格并发检查，基于 ScreenCaptureKit 捕获高帧率 Retina 窗口，结合自适应特征点拼接与端侧 Apple Vision 离线 OCR。',
          },
        ],
      },
      en: {
        displayName: 'Cappuccino — Smart Screen & AI',
        category: 'macOS Productivity · AppKit',
        accessTier: 'macOS 15+ · Mac App Store',
        tagline: 'Menu-bar macOS capture, scroll-stitching, OCR & AI suite built in pure programmatic AppKit',
        summary:
          'Engineered from scratch in 100% programmatic AppKit (zero Storyboards/XIBs) under complete Swift 6 strict concurrency checking—unifying Retina capture, scrolling screenshot merge, vector markup, Vision OCR, and AI translation.',
        highlights: [
          'Complete actor-isolated pipeline with deterministic autoreleasepool scoping for minimal menu-bar RSS',
          'High-DPI ScreenCaptureKit window/region capture paired with seamless scrolling image stitching',
          'On-device Apple Vision OCR, AI visual translation, floating pin windows & universal macOS binary',
        ],
        faqs: [
          {
            q: 'What macOS versions and install methods does Cappuccino support?',
            a: 'Cappuccino targets macOS 15+ as a universal binary via the Mac App Store or Homebrew Cask (brew install --cask twn39/apps/cappuccino).',
          },
          {
            q: 'How are capture, scroll-stitching, and OCR implemented?',
            a: 'Built in 100% programmatic AppKit under complete Swift 6 strict concurrency checking, combining ScreenCaptureKit capture, adaptive scrolling stitch, and on-device Apple Vision OCR.',
          },
        ],
      },
    },
  },
  {
    slug: 'symmath',
    name: 'SymMath',
    codeName: 'APP STORE · ID 6765642699',
    bundleId: 'com.curry.tang.SymMath',
    appStoreId: '6765642699',
    appStoreUrl: {
      zh: 'https://apps.apple.com/cn/app/symmath-%E4%BB%A3%E6%95%B0%E7%A7%91%E5%AD%A6%E8%AE%A1%E7%AE%97%E5%99%A8/id6765642699',
      en: 'https://apps.apple.com/us/app/symmath-symbolic-calculator/id6765642699',
    },
    iconPath: '/images/apps/symmath.png',
    version: 'v1.2.3',
    deliveryModel: 'iOS & macOS',
    slaMetric: 'com.curry.tang.SymMath',
    scaleMetric: 'Swift/C++ Interop · SymEngine · SwiftTexMath',
    status: 'production',
    primaryLang: 'Swift',
    primaryLangColor: '#F05138',
    languages: [
      { name: 'SwiftUI', percent: 62.5, color: '#F05138' },
      { name: 'C++ (SymEngine CAS)', percent: 29.0, color: '#f34b7d' },
      { name: 'LaTeX Typesetting', percent: 8.5, color: '#3178c6' },
    ],
    specs: [
      { labelZh: '跨语言互操作', labelEn: 'C++ Bridge', value: 'Native Swift C++ Interop (.interoperabilityMode(.Cxx))' },
      { labelZh: '符号代数内核', labelEn: 'CAS Kernel', value: 'SymEngineKit (Exact Symbolic Roots, Calculus & Matrices)' },
      { labelZh: '数学排版与绘图', labelEn: 'Typesetting & Plot', value: 'SwiftTexMath (Latin Modern LaTeX) + Swift Charts' },
    ],
    i18n: {
      zh: {
        displayName: 'SymMath — 代数科学计算器',
        category: 'Computer Algebra · 符号计算科学',
        accessTier: 'iOS & macOS · App Store',
        tagline: '通过 Swift 原生 C++ 互操作驱动 SymEngine 的 Apple 跨平台符号代数计算器与函数绘图仪',
        summary:
          '将高性能计算机代数系统（CAS）带入 iOS 与 macOS。支持精确根式与三角恒等化简（如 √8 = 2√2）、多元偏导微积分、多项式精确代数求根、矩阵运算，并以经典 Latin Modern 字体实时渲染原生 LaTeX 公式。',
        highlights: [
          '基于 Swift 5.9+ 原生 C++ 互操作封装 SymEngineKit，零胶水层安全暴露符号表达式与稠密矩阵',
          '通过 SwiftTexMath 实现出版级 LaTeX 数学公式实时排版，搭配专属三角/双曲/微积分快捷键盘',
          '内置基于 Swift Charts 的自适应缩放函数曲线绘制引擎与高容错语法安全求值器',
        ],
        faqs: [
          {
            q: 'SymMath 支持哪些平台与符号代数内核？',
            a: 'SymMath 原生支持 iOS 与 macOS，底层通过 Swift 5.9+ 原生 C++ 互操作直接封装 SymEngineKit（CAS），无中间胶水层。',
          },
          {
            q: '支持哪些符号计算与可视化能力？',
            a: '支持精确根式与三角恒等化简、多元偏导微积分、多项式精确求根、稠密矩阵运算，并结合 SwiftTexMath（Latin Modern LaTeX）与 Swift Charts 进行公式排版和自适应函数曲线绘图。',
          },
        ],
      },
      en: {
        displayName: 'SymMath — Symbolic Calculator',
        category: 'Computer Algebra · iOS & macOS',
        accessTier: 'iOS & macOS · App Store',
        tagline: 'Native Apple Computer Algebra System powered by Swift-C++ interop, SymEngine & LaTeX typesetting',
        summary:
          'Brings exact symbolic computation to iOS and macOS via SymEngineKit—solving exact polynomial roots, partial derivatives (∂/∂x), algebraic expansions, and interactive function plots rendered in true Latin Modern LaTeX.',
        highlights: [
          'Uses native Swift C++ interoperability (.interoperabilityMode(.Cxx)) over the C++ symengine CAS core',
          'Publication-grade live LaTeX rendering via SwiftTexMath paired with a custom mathematical ribbon keyboard',
          'Interactive auto-scaling function curve plotter powered by Swift Charts plus snapshot-tested UI stability',
        ],
        faqs: [
          {
            q: 'Which platforms and CAS engine does SymMath use?',
            a: 'SymMath runs natively on iOS and macOS, bridging directly to the C++ SymEngine CAS core via Swift C++ interoperability (.interoperabilityMode(.Cxx)).',
          },
          {
            q: 'What symbolic math and plotting features are included?',
            a: 'It handles exact radical and trigonometric simplification, partial derivatives, polynomial roots, and matrix operations alongside live Latin Modern LaTeX rendering (SwiftTexMath) and Swift Charts function plotting.',
          },
        ],
      },
    },
  },
];

export function getProjectBySlug(slug: string): EspressoProject | undefined {
  return ESPRESSO_PROJECTS.find((p) => p.slug === slug);
}

export function getClosedProjectBySlug(slug: string): EspressoClosedProject | undefined {
  return CLOSED_SOURCE_PROJECTS.find((p) => p.slug === slug);
}

export interface UnifiedProjectMeta {
  slug: string;
  name: string;
  label: string;
  isClosed: boolean;
  iconPath?: string;
  primaryLang: string;
  primaryLangColor: string;
  version: string;
  badgeText: string;
  tagline: string;
  href: string;
  externalRepoUrl?: string;
  appStoreUrl?: string;
}

export function resolveProjectMeta(slug: string, lang: Lang): UnifiedProjectMeta | undefined {
  const openProj = getProjectBySlug(slug);
  if (openProj) {
    return {
      slug: openProj.slug,
      name: openProj.name,
      label: openProj.repo,
      isClosed: false,
      primaryLang: openProj.primaryLang,
      primaryLangColor: openProj.primaryLangColor,
      version: openProj.version,
      badgeText: `★ ${openProj.stars}`,
      tagline: openProj.i18n[lang].tagline,
      href: localizePath(`/projects/${openProj.slug}/`, lang),
      externalRepoUrl: openProj.repoUrl,
    };
  }

  const closedProj = getClosedProjectBySlug(slug);
  if (closedProj) {
    return {
      slug: closedProj.slug,
      name: closedProj.name,
      label: closedProj.i18n[lang].displayName,
      isClosed: true,
      iconPath: closedProj.iconPath,
      primaryLang: closedProj.primaryLang,
      primaryLangColor: closedProj.primaryLangColor,
      version: closedProj.version,
      badgeText: closedProj.i18n[lang].accessTier,
      tagline: closedProj.i18n[lang].tagline,
      href: localizePath(`/apps/${closedProj.slug}/`, lang),
      appStoreUrl: closedProj.appStoreUrl[lang],
    };
  }

  return undefined;
}

export function getStatusLabel(status: EspressoProject['status'], lang: Lang): string {
  const map = {
    zh: {
      production: '生产就绪',
      active: '活跃维护',
      experimental: '实验探索',
    },
    en: {
      production: 'Production',
      active: 'Active',
      experimental: 'Experimental',
    },
  };
  return map[lang][status];
}
