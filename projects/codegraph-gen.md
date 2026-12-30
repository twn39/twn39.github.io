# codegraph-gen (twn39/codegraph-gen)

> 面向 Claude Code / Codex / Cursor 等编码 Agent 的 14 语言静态代码知识图谱与离线拓扑浏览器

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects/codegraph-gen.md)
- Canonical URL: https://bitsbyteslab.com/projects/codegraph-gen/
- Repository: https://github.com/twn39/codegraph-gen
- Version: v1.8.3 | License: MIT | Stars: 0 | Forks: 0
- Runtime Platform: Python 3.11+ · CLI (macOS / Linux / Windows)
- 环境要求: Python ≥ 3.11 · 零外部图数据库与大模型 API 依赖，推荐使用 uv tool 全局安装

---

## 快速安装 · Quick Install

- `uv tool install codegraph-gen`
- `pip install codegraph-gen`
- `git clone https://github.com/twn39/codegraph-gen.git`

## 技术规格 · Technical Spec

- **多语言静态分析**: tree-sitter (14 Languages) · WorklistFixpointSolver · C3 MRO
- **聚类与架构诊断**: Louvain Community Detection · God Nodes · Circular Imports & Call Cycles
- **产物与交互浏览**: Obsidian-Style Markdown Vault · graph.json · Offline HTML5 Canvas (graph.html)

## 项目介绍

`codegraph-gen` 是专为 Claude Code、Codex、Cursor 等 AI Coding Agent 打造的静态代码知识图谱编译器与离线架构拓扑浏览器。

相比让 Agent 反复全库 `grep` 消耗大量上下文 Token，它在本地通过 **tree-sitter** 静态解析 **14 种编程语言**（C、C++、Rust、Go、Zig、Metal、Swift、Kotlin、Dart、C#、Python、JavaScript、TypeScript、OCaml），经过两阶段 `WorklistFixpointSolver` 不动点类型推导与 C3 MRO 继承链解析，输出三类零依赖产物：

- **纯 Markdown 知识图谱（`.codegraph/`）**：包含总览索引、逻辑组件页（Louvain 聚类）与带双向调用链的符号详情页，Agent 通过普通文件读取即可精准定位影响面。
- **结构化架构诊断**：自动标出高扇入/高扇出 **God Nodes**、文件级循环导入与符号互调环路，并支持在 CI 中启用解析率门禁。
- **零 CDN 离线 Canvas 拓扑浏览器（`graph.html`）**：支持 **Components / Files / Symbols** 三档语义缩放、1-hop 入边/出边高亮与 `/` 实时检索。

## 基本使用方法

### 1. 构建知识图谱并启动离线架构浏览器

在任意目标代码仓库根目录执行：

```bash
# 1. 全局安装（推荐使用 uv）
uv tool install codegraph-gen

# 2. 增量构建 .codegraph/ Markdown Vault 与 graph.json
codegraph build .

# 3. 生成并在浏览器打开零 CDN 离线 Canvas 拓扑图
codegraph visualize .
```

### 2. CI 严格门禁与项目级配置

可通过命令行参数或在仓库根目录放置 `.codegraphrc`（支持 JSON / TOML）固化扫描范围与符号解析率阈值：

```bash
# 排除第三方目录并启用严格解析率门禁
codegraph build . -e third_party/ -e docs/ --strict --min-internal-resolve-rate 0.95
```

```json
{
  "include": ["src", "tests"],
  "exclude": ["third_party", "dist"],
  "languages": ["python"],
  "strict": true,
  "min_internal_resolve_rate": 0.95,
  "max_internal_unresolved_edges": 0
}
```

### 3. 一键接入 AI Coding Agent

```bash
# 为 Claude Code / Codex / Cursor 等平台注册全局 /codegraph 斜杠命令
codegraph install --platform claude

# 查看工具版本与当前已加载的 14 种语言解析器
codegraph info
```

## 常见问题 · FAQ

### 运行 codegraph-gen 需要配置大模型 API Key 或部署 Neo4j 等图数据库吗？

完全不需要。所有 AST 解析、跨文件符号消解、Louvain 社区聚类、Markdown Vault 生成与 HTML5 Canvas 拓扑浏览器全部在本地离线运行，零 API 成本、零外部数据库依赖。

### 增量重建图谱时会覆盖我已经写好的 AI 架构分析报告吗？

不会。只要保留 .codegraph/README.md 中的

## Links

- GitHub: https://github.com/twn39/codegraph-gen
- Issues: https://github.com/twn39/codegraph-gen/issues
- Releases: https://github.com/twn39/codegraph-gen/releases
