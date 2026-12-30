# OpenXLSX-NX (twn39/OpenXLSX-NX)

> 面向现代 C++17 安全加固与流式性能优化的下一代 .xlsx 文档引擎

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects/openxlsx-nx.md)
- Canonical URL: https://bitsbyteslab.com/projects/openxlsx-nx/
- Repository: https://github.com/twn39/OpenXLSX-NX
- Full Docs: https://bitsbyteslab.com/OpenXLSX-NX/
- Version: v1.12.3 | License: BSD-3-Clause | Stars: 4 | Forks: 1
- Runtime Platform: C++17 · CMake 3.15+ · macOS / Linux / Windows
- 环境要求: C++17 编译器（GCC / Clang / MSVC）· CMake ≥ 3.15（所有输入输出字符串均需 UTF-8）

---

## 快速安装 · Quick Install

- `cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j8`
- `git clone https://github.com/twn39/OpenXLSX-NX.git`

## 技术规格 · Technical Spec

- **语言标准与依赖**: C++17 · Zero Heavy Deps (FetchContent: libzip / pugixml / fmt / fast_float)
- **性能与内存优化**: Zero-Copy MallocXmlWriter · O(1) Style Hash Cache · XLStreamWriter / Reader
- **公式与安全加固**: XLFormulaEngine (120+ Excel Functions) · LLVM libFuzzer + ASan/UBSan

## 项目介绍

`OpenXLSX-NX`（Next Generation）是在经典 `OpenXLSX` 基础上持续演进的现代 **C++17** `.xlsx` 文档内核，同时也是 [pyopenxlsx](https://bitsbyteslab.com/projects/pyopenxlsx/) 的底层引擎。

它针对生产环境处理海量与不可信 OOXML 文档时的三大痛点做了底层重构：

- **零拷贝与低分配写入管线**：`XLStreamWriter` 基于栈缓冲与 `std::to_chars` 实现 O(1) 内存流式写行；大体积 XML 通过 `MallocXmlWriter` 直接流式移交 `libzip`，省去中间 `std::ostringstream` 复制。
- **O(1) 样式去重与 120+ 函数公式引擎**：64 位结构哈希缓存（`XLStyleHash` + `ankerl::unordered_dense`）确保百万单元格复用同一样式时仅生成 1 个 `styles.xml` 节点；内置 `XLFormulaEngine` 可在不依赖 Excel 的情况下静态求值 120+ 标准函数。
- **企业级安全与跨引擎兼容**：持续接入 **LLVM libFuzzer** 与 **ASan/UBSan** 模糊测试防畸形输入，并针对 openpyxl、excelize、Google Sheets 与腾讯文档导出的真实 `.xlsx` 做无损回写验证。

## 基本使用方法

### 1. 通过 CMake `FetchContent` 集成

```cmake
include(FetchContent)
FetchContent_Declare(
  OpenXLSX_NX
  GIT_REPOSITORY https://github.com/twn39/OpenXLSX-NX.git
  GIT_TAG        v1.12.3
)
FetchContent_MakeAvailable(OpenXLSX_NX)

target_link_libraries(my_app PRIVATE OpenXLSX::OpenXLSX)
```

### 2. 创建工作簿、批量写入矩阵与声明式样式

```cpp
#include <OpenXLSX.hpp>
#include <vector>

using namespace OpenXLSX;

int main() {
    XLDocument doc;
    doc.create("Example.xlsx", XLForceOverwrite);
    auto wks = doc.workbook().worksheet("Sheet1");

    wks.cell("A1").value() = "Hello, OpenXLSX-NX!";

    XLStyle style;
    style.font.bold = true;
    style.font.color = XLColor("FF0000");
    wks.cell("A1").setStyle(style);

    // 批量写入二维矩阵并添加外框
    std::vector<std::vector<int>> matrix = { {1, 2, 3}, {4, 5, 6} };
    auto range = wks.range("A2:C3");
    range.setValue(matrix);
    range.setBorderOutline(XLLineStyleThick, XLColor("2563EB"));

    wks.cell("D2").formula() = "SUM(A2:C2)";
    wks.autoFitColumn(1);

    doc.save();
    return 0;
}
```

### 3. 流式读取超大工作表（`XLStreamReader`）

```cpp
auto reader = doc.workbook().worksheet("MassiveData").streamReader();
while (reader.hasNext()) {
    auto row = reader.nextRow();
    // 滑动窗口逐行处理，避免加载全量 DOM 引发 OOM
}
```

## 常见问题 · FAQ

### OpenXLSX-NX 和原版 troldal/OpenXLSX 是否兼容？

保持 CMake 目标名 OpenXLSX::OpenXLSX 兼容，在此基础上引入 C++17 现代化重构、LLVM libFuzzer + ASan/UBSan 安全加固、120+ 函数 AST 公式引擎、O(1) 样式哈希去重以及带样式的流式读写管线。

### 在 C++ 项目中集成 OpenXLSX-NX 需要手工配置哪些第三方库？

无需手工安装重型外部依赖。核心依赖（libzip、pugixml、fmt、fast_float）均通过 CMake FetchContent 或标准库自动集成，仅需 C++17 编译器与 CMake 3.15+。

## Links

- GitHub: https://github.com/twn39/OpenXLSX-NX
- Issues: https://github.com/twn39/OpenXLSX-NX/issues
- Releases: https://github.com/twn39/OpenXLSX-NX/releases
- Full Docs: https://bitsbyteslab.com/OpenXLSX-NX/
