# codegraph-gen (twn39/codegraph-gen)

> 14-language static codebase knowledge graph & offline Canvas topology browser for AI Coding Agents

- Language: en (Alternate: https://bitsbyteslab.com/projects/codegraph-gen.md)
- Canonical URL: https://bitsbyteslab.com/en/projects/codegraph-gen/
- Repository: https://github.com/twn39/codegraph-gen
- Version: v1.8.3 | License: MIT | Stars: 0 | Forks: 0
- Runtime Platform: Python 3.11+ · CLI (macOS / Linux / Windows)
- Requirements: Python ≥ 3.11 · Zero database or LLM API required; global install via uv tool recommended

---

## Quick Install

- `uv tool install codegraph-gen`
- `pip install codegraph-gen`
- `git clone https://github.com/twn39/codegraph-gen.git`

## Technical Spec

- **Static AST Engine**: tree-sitter (14 Languages) · WorklistFixpointSolver · C3 MRO
- **Clustering & Diagnostics**: Louvain Community Detection · God Nodes · Circular Imports & Call Cycles
- **Artifacts & Topology**: Obsidian-Style Markdown Vault · graph.json · Offline HTML5 Canvas (graph.html)

## Overview

`codegraph-gen` is a static codebase knowledge graph compiler and offline architecture topology browser built for AI Coding Agents such as Claude Code, Codex, and Cursor.

Instead of burning context tokens on repeated repository-wide greps, it parses **14 programming languages** locally via **tree-sitter** (C, C++, Rust, Go, Zig, Metal, Swift, Kotlin, Dart, C#, Python, JavaScript, TypeScript, and OCaml), resolves cross-file `calls` / `inherits` / `implements` / `imports` edges with a two-stage `WorklistFixpointSolver` and C3 MRO, and emits three zero-dependency artifacts:

- **Obsidian-style Markdown Vault (`.codegraph/`)**: Top-level summary index, Louvain-clustered logical component pages, and symbol pages with bidirectional call chains readable with plain file tools.
- **Architectural diagnostics**: Automatically surfaces high-fan-in/fan-out **God Nodes**, circular file imports, and mutual call cycles, with optional CI resolve-rate gates.
- **Zero-CDN offline Canvas browser (`graph.html`)**: Three semantic zoom levels (**Components / Files / Symbols**), live 1-hop edge highlighting, and `/` instant search.

## Basic Usage

### 1. Build the Knowledge Graph & Launch Offline Topology

Run from the root of any target repository:

```bash
# 1. Install globally (uv recommended)
uv tool install codegraph-gen

# 2. Incrementally build .codegraph/ Markdown vault & graph.json
codegraph build .

# 3. Generate and open the offline HTML5 Canvas topology browser
codegraph visualize .
```

### 2. Strict CI Gates & Project Config (`.codegraphrc`)

Pin scan boundaries and symbol-resolution quality gates via CLI flags or a root `.codegraphrc` (JSON / TOML):

```bash
# Exclude third-party folders and enforce a 95% internal resolve rate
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

### 3. One-Command AI Agent Integration

```bash
# Register the /codegraph slash command for Claude Code, Codex, Cursor, etc.
codegraph install --platform claude

# Inspect installed version and active tree-sitter language parsers
codegraph info
```

## Frequently Asked Questions

### Does codegraph-gen require an LLM API key or a graph database like Neo4j?

No. All tree-sitter parsing, cross-file resolution, Louvain clustering, Markdown vault generation, and the interactive HTML5 Canvas topology browser execute 100% locally offline with zero API or database dependencies.

### Will incremental rebuilds overwrite existing AI architectural insights?

No. Keeping the

## Links

- GitHub: https://github.com/twn39/codegraph-gen
- Issues: https://github.com/twn39/codegraph-gen/issues
- Releases: https://github.com/twn39/codegraph-gen/releases
