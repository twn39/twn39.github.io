# tex2math (twn39/tex2math)

> Blazing-fast, zero-copy Rust compiler & CLI converting LaTeX math to native MathML

- Language: en (Alternate: https://bitsbyteslab.com/projects/tex2math.md)
- Canonical URL: https://bitsbyteslab.com/en/projects/tex2math/
- Repository: https://github.com/twn39/tex2math
- Full Docs: https://bitsbyteslab.com/tex2math/
- Version: v2.5.0 | License: LGPL-3.0 | Stars: 0 | Forks: 0
- Runtime Platform: Rust 1.70+ · CLI · WebAssembly (Browser / Node.js)
- Requirements: Rust ≥ 1.70 (install CLI via: cargo install tex2math --features cli)

---

## Quick Install

- `cargo add tex2math`
- `git clone https://github.com/twn39/tex2math.git`

## Technical Spec

- **Parser & Sema Pipeline**: winnow Slice Zero-Copy AST (Cow<str>) · DepthGuard · 450+ Symbol Registry
- **Emission & Resilience**: MathML Core Native XML (0 Client JS) · Pluggable MathSink · <merror> Recovery
- **Distribution Targets**: Rust Crate (crates.io) · Standalone CLI (--preview / --html) · WASM / npm

## Overview

`tex2math` is a pure **Rust** compiler and CLI that parses LaTeX math into native **MathML Core** XML, available as a Rust crate, standalone CLI, and WebAssembly/npm package (this site compiles all blog equations at Astro build time with `tex2math`).

Its four-stage compiler pipeline avoids fragile regex parsing and heavy client runtimes:

```text
LaTeX &str → winnow combinators → Borrowed AST (Cow<str>) → Sema folds → Heap-iterative MathML
```

- **Slice-oriented zero-copy AST**: Built on `winnow` combinators with `Cow<'s, str>` leaves borrowing directly from input slices or the 450+ symbol registry, cleanly handling arbitrarily nested `\sqrt{\frac{a}{b}}` and `align` matrices.
- **Zero client-side JavaScript**: Emits MathML Core markup natively supported by modern browsers, including display/inline limits, stretchy `\left...\right` delimiters, and tensor `\prescript`.
- **Resilient & pluggable**: Heap-iterative rendering with `DepthGuard` prevents stack overflows on adversarial nesting, while `MathRenderer` / `MathSink` stream directly into any `fmt::Write`.

## Basic Usage

### 1. Rust Library API

Add `tex2math = "2.5"` to `Cargo.toml`, then call `convert()` for one-shot rendering or `parse()` for a borrowed AST:

```rust
use tex2math::{convert, parse, ConvertOptions, ParseOptions, UnknownCommandPolicy};

fn main() {
    // One-shot display-mode conversion to native MathML
    let mathml = convert(
        r"\underbrace{a+b}_{=X} \times \mathbf{R}",
        &ConvertOptions::display(),
    )
    .expect("convert");
    println!("{mathml}");

    // Borrowed zero-copy AST (call into_owned() when outliving input)
    let ast = parse(r"x^2 + y^2", &ParseOptions::default()).unwrap();
    let _owned = ast.into_owned();

    // Emit <merror> strictly on unknown commands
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

### 2. CLI Compilation & Instant Browser Preview

```bash
# Install the standalone CLI
cargo install tex2math --features cli

# Emit inline or display MathML
tex2math "\frac{-b \pm \sqrt{b^2 - 4ac}}{2a}"
tex2math --display "\sum_{i=1}^n x_i"

# Launch an instant dark-themed browser preview or export standalone HTML
tex2math -p "\int_{-\infty}^\infty e^{-x^2} \, dx = \sqrt{\pi}"
tex2math --html "\sum_{n=1}^\infty \frac{1}{n^2} = \frac{\pi^2}{6}" > formula.html
```

### 3. WebAssembly / Node.js

```javascript
import init, { convert_to_mathml } from "tex2math";

await init(); // No-op in Node.js; instantiates .wasm in browsers
const mathml = convert_to_mathml("\\frac{1}{2}");
```

## Frequently Asked Questions

### How does tex2math differ from KaTeX or MathJax?

KaTeX and MathJax ship client-side JS runtimes and custom font stylesheets, whereas tex2math compiles LaTeX at build time or on the server into standards-compliant MathML Core XML rendered natively by Chrome 109+, Safari, and Firefox with zero client JS.

### How does tex2math handle malformed LaTeX or unknown commands?

A nesting DepthGuard and tolerant recovery emit <merror> for unclosed groups while salvaging the rest of the expression, and UnknownCommandPolicy lets you choose between identifier fallback and strict error emission.

## Links

- GitHub: https://github.com/twn39/tex2math
- Issues: https://github.com/twn39/tex2math/issues
- Releases: https://github.com/twn39/tex2math/releases
- Full Docs: https://bitsbyteslab.com/tex2math/
