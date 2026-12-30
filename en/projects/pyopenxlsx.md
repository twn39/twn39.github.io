# pyopenxlsx (twn39/pyopenxlsx)

> High-throughput Python Excel (.xlsx) binding powered by the OpenXLSX-NX C++ kernel

- Language: en (Alternate: https://bitsbyteslab.com/projects/pyopenxlsx.md)
- Canonical URL: https://bitsbyteslab.com/en/projects/pyopenxlsx/
- Repository: https://github.com/twn39/pyopenxlsx
- Full Docs: https://bitsbyteslab.com/pyopenxlsx/
- Version: v1.6.0 | License: BSD-3-Clause | Stars: 4 | Forks: 0
- Runtime Platform: Python 3.10+ · macOS / Linux / Windows
- Requirements: Prebuilt wheels work out of the box (building from source requires CMake & a C++17 compiler)

---

## Quick Install

- `uv add pyopenxlsx`
- `pip install pyopenxlsx`
- `git clone https://github.com/twn39/pyopenxlsx.git`

## Technical Spec

- **Core Engine & Bridge**: OpenXLSX-NX (C++17) + nanobind + scikit-build-core
- **Throughput & Streaming**: Bulk APIs (write_rows / get_range_values) · XLStreamWriter / XLStreamReader
- **Enterprise Features**: ECMA-376 Agile Encryption · Async Helpers · Threaded Comments · Vector Shapes

## Overview

`pyopenxlsx` is a high-throughput Python `.xlsx` library backed by the C++17 [OpenXLSX-NX](https://bitsbyteslab.com/en/projects/openxlsx-nx/) engine and **nanobind**. It keeps an idiomatic Pythonic API familiar to `openpyxl` users while offloading XML parsing, ZIP archiving, and style deduplication to native C++.

Key design choices:

- **Dual-path ergonomics & speed**: Use `ws["A1"]` object access for sparse edits and rich formatting, or switch to bulk methods (`write_rows`, `get_range_values`) and DOM-free `stream_writer()` for million-row ETL dumps.
- **Enterprise OOXML features**: Native read/write support for ECMA-376 Standard and Agile encryption, 20+ vector shapes, Excel 365 threaded comments, pivot table builders, and `asyncio` I/O helpers.
- **Index-based styling**: Declarative style registration via `wb.add_style(...)` reuses shared style indices to keep memory flat across massive sheets.

## Basic Usage

### 1. Create, Style, and Read a Workbook

```python
from pyopenxlsx import Workbook, load_workbook, Font, Fill

with Workbook() as wb:
    ws = wb.active
    ws.title = "Report"

    header_style = wb.add_style(
        font=Font(name="Arial", size=12, bold=True, color="FFFFFF"),
        fill=Fill(pattern_type="solid", color="2563EB"),
    )
    ws["A1"].value = "Product"
    ws["B1"].value = "Revenue"
    ws["A1"].style_index = header_style
    ws["B1"].style_index = header_style

    ws.write_rows(2, [["Espresso", 12800], ["CoreHUD", 9400]])
    wb.save("report.xlsx")

with load_workbook("report.xlsx") as wb:
    ws = wb["Report"]
    print(ws["A1"].value, ws["B2"].value)
```

### 2. Low-Memory Streaming Write (`stream_writer`)

Bypass the in-memory DOM and per-cell Python wrappers when exporting massive tables:

```python
from datetime import date
from pyopenxlsx import Workbook

with Workbook() as wb:
    ws = wb.active
    with ws.stream_writer() as writer:
        writer.append_row(["ID", "Date", "Value"])
        for i in range(1_000_000):
            writer.append_row([i, date(2026, 1, 1), 99.9])

    wb.save("massive_data.xlsx")
```

### 3. Async I/O (FastAPI & Event-Loop Services)

```python
import asyncio
from pyopenxlsx import Workbook, load_workbook_async

async def export_async():
    async with Workbook() as wb:
        ws = wb.active
        await ws.append_async(["Metric", "Status", "LatencyMs"])
        await wb.save_async("async_report.xlsx")

    async with await load_workbook_async("async_report.xlsx") as wb:
        print(wb.active["A1"].value)

asyncio.run(export_async())
```

## Frequently Asked Questions

### When should I choose pyopenxlsx over pure-Python openpyxl?

Switch to pyopenxlsx when processing hundreds of thousands to millions of cells where pure-Python XML parsing hits CPU or OOM bottlenecks, or when you need native ECMA-376 Agile password encryption, asyncio I/O helpers, or threaded comments.

### How do I get maximum throughput on large workbooks?

Prefer bulk APIs (write_rows, set_cells, get_range_values) or DOM-free stream_writer() over per-cell Python Cell wrapper loops, and never mutate a single Workbook instance concurrently across threads.

## Links

- GitHub: https://github.com/twn39/pyopenxlsx
- Issues: https://github.com/twn39/pyopenxlsx/issues
- Releases: https://github.com/twn39/pyopenxlsx/releases
- Full Docs: https://bitsbyteslab.com/pyopenxlsx/
