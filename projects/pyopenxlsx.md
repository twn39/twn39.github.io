# pyopenxlsx (twn39/pyopenxlsx)

> 基于 OpenXLSX-NX C++ 内核的高吞吐 Python Excel (.xlsx) 读写引擎

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects/pyopenxlsx.md)
- Canonical URL: https://bitsbyteslab.com/projects/pyopenxlsx/
- Repository: https://github.com/twn39/pyopenxlsx
- Full Docs: https://bitsbyteslab.com/pyopenxlsx/
- Version: v1.6.0 | License: BSD-3-Clause | Stars: 4 | Forks: 0
- Runtime Platform: Python 3.10+ · macOS / Linux / Windows
- 环境要求: 预编译 Wheel 开箱即用，无需本地编译器（从源码构建需 CMake 与 C++17 编译器）

---

## 快速安装 · Quick Install

- `uv add pyopenxlsx`
- `pip install pyopenxlsx`
- `git clone https://github.com/twn39/pyopenxlsx.git`

## 技术规格 · Technical Spec

- **底层引擎与绑定**: OpenXLSX-NX (C++17) + nanobind + scikit-build-core
- **吞吐与内存模式**: Bulk APIs (write_rows / get_range_values) · XLStreamWriter / XLStreamReader
- **企业级特性**: ECMA-376 Agile Encryption · Async Helpers · Threaded Comments · Vector Shapes

## 项目介绍

`pyopenxlsx` 是基于自研 C++17 内核 [OpenXLSX-NX](https://bitsbyteslab.com/projects/openxlsx-nx/) 与 **nanobind** 构建的 Python `.xlsx` 读写引擎。它保留了与 `openpyxl` 相近的 Pythonic 使用直觉，同时将 XML 解析、ZIP 归档与样式索引去重下沉至原生 C++，解决纯 Python 表格库在海量报表与 ETL 场景下的速度与内存瓶颈。

核心设计取舍：

- **双路径 API 设计**：稀疏编辑与复杂排版可使用 `ws["A1"]` 对象路径；大批量数据导出与 ETL 可切换至 `write_rows` / `get_range_values` 批量路径或直接绕过 DOM 的 `stream_writer()`，实现极低内存占用。
- **内置企业级特性**：原生支持 ECMA-376 Standard / Agile 加密读写、20+ 矢量图形、Excel 365 线程化批注、数据透视表构建器与 `asyncio` 异步辅助方法。
- **索引式声明样式**：通过 `wb.add_style(...)` 复用样式索引，避免大表中重复对象膨胀。

## 基本使用方法

### 1. 创建、样式化与读取工作簿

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

### 2. 百万行低内存流式写入（`stream_writer`）

当导出超大数据集时，使用 `stream_writer()` 可直接绕过内存 DOM 与 Python 单元格对象分配：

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

### 3. 异步 I/O（适配 FastAPI / 异步服务）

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

## 常见问题 · FAQ

### 什么时候应该从 openpyxl 切换到 pyopenxlsx？

当需要处理数十万到百万级单元格、面临纯 Python XML 解析导致的 CPU 耗时或 OOM 内存瓶颈，或需要原生读写 ECMA-376 Agile 密码加密工作簿、asyncio 非阻塞 I/O 与线程化批注时，pyopenxlsx 能带来显著收益。

### 批量写入数据时怎样才能跑出最佳性能？

热循环应优先使用批量接口（write_rows、set_cells、get_range_values）或绕过 DOM 的 stream_writer() 流式写入，避免逐单元格创建 Python Cell 包装对象；多线程场景下不要共享同一个 Workbook 实例。

## Links

- GitHub: https://github.com/twn39/pyopenxlsx
- Issues: https://github.com/twn39/pyopenxlsx/issues
- Releases: https://github.com/twn39/pyopenxlsx/releases
- Full Docs: https://bitsbyteslab.com/pyopenxlsx/
