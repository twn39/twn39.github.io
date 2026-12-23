---
title: "nanobind 3.x 高性能数值扩展实战：从 pytafast 封装 150+ TA-Lib 指标看零拷贝、Free-Threading 与架构取舍"
description: "结合 pytafast v0.6.2 在 nanobind 3.2.0 上封装 150+ TA-Lib 指标的工程实践，剖析 Split Mode 与 Linked Mode 选型、nb::ndarray 零拷贝与 nb::capsule 交接、Free-Threaded 并发边界，以及反过度抽象的 Python 适配层设计。"
lang: "zh"
translationSlug: "nanobind-3-pytafast-architecture"
pubDate: 2026-12-23
project: "pytafast"
tags: ["nanobind", "C++17", "Python", "TA-Lib", "Free-Threading", "Zero-Copy"]
readingTime: 12
coverImage: "/images/blog/nanobind3_fig1_pytafast_benchmark.png"
coverAlt: "Apple M1 Pro 上 pytafast 0.6.2 (nanobind 3.2.0) 与官方 TA-Lib 0.8.4 (Cython) 的单线程微秒延迟与 4 线程并发批处理耗时对比"
coverSpec: "FIG 01 · NANOBIND 3.2.0 VS CYTHON · PYTAFAST 0.6.2 · APPLE M1 PRO · N = 5,000"
featured: true
faqs:
  - q: "nanobind 3.x 的 Split Mode (BACKEND_MODULE) 适合所有数值扩展吗？"
    a: "不一定。Split Mode 用 Python 3.10 稳定 ABI 前端配合独立的 nanobind-backend 轮子，大幅压缩多版本 wheel 构建矩阵，但它引入了额外的运行时包依赖；结合 FREE_THREADED 时需要 Python 3.15+ 的试验性 abi3t。对于 pytafast 这类单扩展、面向 Python 3.11–3.15 且追求零额外运行时依赖的库，Linked Mode 配合 FREE_THREADED、LTO 与 NOMINSIZE 是更直接的默认选择。"
  - q: "为什么不能直接给 nanobind 的 ndarray 绑定函数加 nb::call_guard<nb::gil_scoped_release>()？"
    a: "nb::call_guard 会在进入函数体前释放 GIL、退出函数体后重新获取。若函数体内调用了 nb::capsule 构造、nb::make_tuple 或任何 Python C API，无 GIL 状态下会直接触发崩溃或未定义行为。正确做法是在 C++ 模板内仅对纯 C/C++ 计算块局部使用 nb::gil_scoped_release。"
  - q: "pytafast 与官方 Cython 版 TA-Lib 相比，单线程和多线程性能差距有多大？"
    a: "在 Apple M1 Pro、Python 3.12.8、N = 5,000 float64 数组实测下，单线程 SMA(30)、RSI(14)、MACD 中位耗时分别为 10.50 µs、18.75 µs、11.42 µs，与官方 TA-Lib 0.8.4 基本持平（0.99x–1.02x）；4 线程并发执行 100 次计算时，pytafast 的 SMA/RSI/MACD 中位批处理耗时为 1.79 ms、2.07 ms、2.31 ms，比官方 TA-Lib 快 1.37x–1.61x。"
  - q: "启用 FREE_THREADED 后，TA-Lib 的 C 库在多线程下安全吗？"
    a: "根据 TA-Lib 官方线程规范（rT10/rT11），只要进程内没有并发修改全局设置（TA_SetUnstablePeriod、TA_SetCandleSettings 或 TA_Shutdown），多线程同时调用指标函数是安全的。pytafast 通过 std::once_flag 保证单次 TA_Initialize，并用 std::atomic<bool> 保护 TA_Shutdown 的幂等退出。"
---

> **实验环境**：Apple M1 Pro（10 核 arm64）、macOS 26.6.2、Python 3.12.8（构建支持 3.11–3.15）、`nanobind 3.2.0`、`scikit-build-core >= 1.1.2`、`NumPy 2.5.5`、`Pandas 3.1.2`、`TA-Lib 0.8.4`、`pytafast 0.6.2`  
> **核心问题**：用 `nanobind 3.x` 封装超过 150 个 C 数值函数时，如何在不引入过度抽象的前提下，同时兼顾零拷贝张量交互、Free-Threaded 并发安全、自动 `.pyi` 存根与克制的 Python 适配层？

## 核心结论（TL;DR）

基于 `nanobind 3.2.0` 与 C++17 构建的 `pytafast`（静态链接 TA-Lib，最终单 `.so` 约 2,387.8 KB，自动生成 352 行 `pytafast_ext.pyi`）在 `N = 5,000` `float64` 数组实测中，单线程单输入指标延迟与官方 Cython 版 `TA-Lib 0.8.4` 持平（`SMA(30)` 为 10.50 µs 对 10.67 µs），在 4 线程并发批处理下凭借局部 `nb::gil_scoped_release` 领先 **1.37x–1.61x**。工程落地的关键决策包括：单扩展场景优先 Linked Mode（`FREE_THREADED LTO NOMINSIZE`）而非盲目切入 Split Mode；用 `unique_ptr -> nb::capsule` 守住输出所有权；仅在纯 C 计算块局部释放 GIL 并以 `std::atomic<bool>` 保护 `TA_Shutdown`；Python 侧收敛为 `_prepare_input` 单次判断热路径与单一 NumPy 算法源。

---

## 1. nanobind 3.x 的工程分水岭：Split Mode、Free-Threading 与构建选型

`nanobind` 从 2.x 跨入 3.x（3.0–3.2）后，最容易被误读的变化是 **Split Mode**。很多项目看到“单平台单 wheel 覆盖全 Python 版本”就想立刻切换，但在数值计算扩展里，构建模式直接绑定了运行时依赖、ABI 下限与分发复杂度。

### 1.1 Linked Mode、STABLE_ABI 与 Split Mode 选型矩阵

`nanobind 3.0.0` 引入 Split Mode 的背景很具体：传统的 Python Limited API（`STABLE_ABI`）要求最低 Python 3.12，且禁止函数分发器访问 CPython 内部结构，会带来性能损耗并把特性锁死在 3.12 水平。Split Mode 把扩展拆成两部分：你的业务扩展作为前端，只链接 Python 3.10 稳定 ABI；性能敏感的分发与类型系统下沉到 PyPI 上独立的 `nanobind-backend` 包，按 Python 版本分别预编译。

不同构建选项的实际权衡如下：

| 构建模式 | CMake 关键参数 | ABI 与版本要求 | 运行时额外依赖 | 适用边界 |
| :--- | :--- | :--- | :--- | :--- |
| **传统 Linked Mode（静态）** | `NB_STATIC`（默认）`FREE_THREADED LTO` | 按 Python 次版本分别编译 wheel | 无（单 `.so` 自包含） | 扩展模块少（1–2 个）、追求零运行时依赖与全速分发 |
| **Linked + `STABLE_ABI`** | `STABLE_ABI` | Python 3.12+（自由线程构建下被忽略） | 无 | 仅面向 3.12+ 且不追求极限调用延迟的通用库 |
| **Split Mode** | `BACKEND_MODULE nanobind_backend` | 前端覆盖 Python 3.10+ 稳定 ABI | 依赖 `nanobind-backend` | 多扩展大型项目、wheel 构建矩阵爆炸、需要缩减 CI 产物数 |
| **Split Mode + `FREE_THREADED`** | `BACKEND_MODULE ... FREE_THREADED` | Python 3.15+ 试验性 `abi3t`（PEP 803） | 依赖对应 backend | 提前布局 3.15t+ 长期 ABI 的前沿仓库 |

`pytafast` 的需求落在第一行：全包只有一个 C++ 扩展 `pytafast_ext`，支持 Python 3.11–3.15（含 3.13t+ 无 GIL 构建），且不希望用户安装时多拉一个外部运行时后端包。因此在 `CMakeLists.txt` 中保持 Linked Mode，同时显式开启了 `FREE_THREADED`、`LTO`、`NOMINSIZE` 与自动存根生成：

```cmake
# CMakeLists.txt
nanobind_add_module(pytafast_ext
  FREE_THREADED
  LTO
  NOMINSIZE
  src/pytafast_ext.cpp
  src/overlap.cpp
  src/momentum.cpp
  # ... 共 10 个按指标域划分的编译单元
)
target_link_libraries(pytafast_ext PRIVATE ta-lib-static GSL)

if(NOT CMAKE_CROSSCOMPILING)
  nanobind_add_stub(
    pytafast_ext_stub
    MODULE pytafast_ext
    OUTPUT pytafast_ext.pyi
    MARKER_FILE py.typed
    PYTHON_PATH $<TARGET_FILE_DIR:pytafast_ext>
    DEPENDS pytafast_ext
  )
endif()
```

有三个编译选项与数值库息息相关：

- **`FREE_THREADED`**：在常规有 GIL 的 Python 3.11–3.15 下该参数自动静默忽略；在 3.13t+ 自由线程解释器下会定义 `NB_FREE_THREADED` 并启用无 GIL 模块标记，避免扩展加载时把整个进程强行回退到全局 GIL。
- **`NOMINSIZE` + `LTO`**：`nanobind` 默认偏向 `-Os` 压缩二进制体积。`pytafast` 静态链接了整套 TA-Lib C 算法，开启 `NOMINSIZE` 恢复 `-O3` 向量化优化并配合 `LTO` 跨编译单元内联，实测最终 `pytafast_ext.cpython-312-darwin.so` 为 2,387.8 KB，体积仍在可控范围内。
- **`nanobind_add_stub` + `MARKER_FILE py.typed`**：构建期直接产出 352 行（58.8 KB）的 `pytafast_ext.pyi`，配合测试中的文件比对断言，确保 C++ 签名变更不会与仓库存根漂移。

### 1.2 3.x 热路径优化对数值库的真正启示

`nanobind 3.0.0` 在 C++ 侧操作 Python 对象方面做了几项大幅提速：根据官方 Changelog 基准，字面量属性/字典键自动驻留让 `obj.attr("name")` 由 30 ns 降至 9 ns，移除大量冗余 `Py_INCREF`/`Py_DECREF` 让包装调用提速约 1.3x–1.4x，`nb::make_iterator` 改用无异常终止将 4 元素循环由 5,167 ns 降至 125 ns，同时新增了 `nb::list_builder`/`nb::tuple_builder` 用于预知长度的序列构造。

放到数值扩展里看，这些改进属于“锦上添花”，绝不意味着应该在 C++ 里循环拼装 `nb::list`。只要数据是同构浮点数或整数序列，走 `nb::ndarray` 连续内存传递依然比任何 Python 对象序列快出数量级。`pytafast` 仅在多输出指标返回 2–3 个数组时构造 `nb::tuple`，其余数据全部留在裸指针与 `gsl::span` 中。

---

## 2. 零拷贝 `nb::ndarray` 与 `nb::capsule` 异常安全交接

把 150 多个 TA-Lib 函数暴露给 Python 时，真正的风险集中在 FFI 边界上的两件事：**跨框架数组输入的拷贝开销**，以及 **C++ 堆内存向 Python 转移所有权时的异常安全**。

整个调用链路的数据流向如下：

```text
NumPy / PyTorch / JAX / pandas.Series
  --> Python _prepare_input() [单次判定: ndarray 零拷贝快路径 | Series 提取 index]
  --> C++ DoubleArrayIN (nb::device::cpu, const double, nb::c_contig, nb::ndim<1>)
  --> alloc_output(): unique_ptr<double[]> -> 填 NaN 前缀 -> release() -> nb::capsule
  --> { nb::gil_scoped_release; TA_Func(...); }
  --> DoubleArrayOUT / nb::typed<nb::tuple, ...>
  --> Python _wrap_output() [ndarray 直出 | Series 还原 index 与 name]
```

### 2.1 用 `nb::device::cpu` 统一接管多框架连续数组

`src/common.h` 定义了一组紧凑的类型别名：

```cpp
// src/common.h
using DoubleArrayIN =
    nb::ndarray<nb::device::cpu, const double, nb::c_contig, nb::ndim<1>>;
using DoubleArrayOUT = nb::ndarray<nb::numpy, double, nb::ndim<1>>;
using IntArrayOUT = nb::ndarray<nb::numpy, int, nb::ndim<1>>;
using DoubleArray2OUT = nb::typed<nb::tuple, DoubleArrayOUT, DoubleArrayOUT>;
using DoubleArray3OUT =
    nb::typed<nb::tuple, DoubleArrayOUT, DoubleArrayOUT, DoubleArrayOUT>;
```

这里有两处容易被忽略的设计细节：

1. **输入写 `nb::device::cpu` 而不是 `nb::numpy`**：`nanobind` 的 `ndarray` 类型转换器底层同时支持 Python Buffer Protocol 与 DLPack。输入端限定 `nb::device::cpu` + `const double` + `nb::c_contig` + `nb::ndim<1>`，意味着 NumPy 数组、CPU 上的 PyTorch Tensor 和 JAX Array 都能零拷贝直达 `inReal.data()`，无需在 C++ 侧绑定任何特定框架头文件。输出端则明确写成 `nb::numpy`，让 Python 调用方稳定获得 `numpy.ndarray`。
2. **用 `nb::typed<nb::tuple, ...>` 给 `stubgen` 精确返回类型**：如果直接返回裸 `nb::tuple`，`nanobind_add_stub` 只能生成 `-> tuple`，`ty` / Pyright 无法推断 `MACD` 或 `BBANDS` 解包后的每个元素类型。换成 `DoubleArray3OUT` 后，自动生成的 `.pyi` 直接给出 `tuple[ndarray[...], ndarray[...], ndarray[...]]`。

### 2.2 `unique_ptr -> release() -> nb::capsule` 的所有权防线

输出数组在 C++ 堆上分配，最终由 NumPy 对象的析构回调释放。`alloc_output` 将这一过程收口在十余行代码内：

```cpp
// src/common.h
struct AllocResult {
  gsl::not_null<double *> data;
  nb::capsule owner;
};

inline AllocResult alloc_output(size_t size, int lookback) {
  std::unique_ptr<double[]> data(new double[size]);

  if (lookback > 0 && size > 0) {
    std::fill(data.get(),
              data.get() + std::min(static_cast<size_t>(lookback), size), NaN);
  }

  double *raw_ptr = data.release();
  nb::capsule owner(
      raw_ptr, [](void *p) noexcept { delete[] static_cast<double *>(p); });

  return {gsl::make_not_null(raw_ptr), std::move(owner)};
}
```

顺序不能颠倒：填充 NaN 前缀期间由 `std::unique_ptr` 持有，一旦前置逻辑抛异常不会泄漏内存；只有进入 `nb::capsule` 构造时才调用 `release()` 交接所有权，析构器标记 `noexcept` 并匹配 `delete[]`。

`apply_ta_func`（及其 2 输出、3 输出变体）把 `lookback < 0` 检查、分配、GIL 释放和返回码检查收拢为单一模板：

```cpp
// src/common.h
template <typename Func>
DoubleArrayOUT apply_ta_func(size_t size, int lookback, const char *name,
                             Func &&compute_func) {
  if (lookback < 0) {
    throw std::invalid_argument(std::string(name) +
                                ": Invalid parameter (lookback < 0)");
  }
  auto [outData, owner] = alloc_output(size, lookback);
  if (size > static_cast<size_t>(lookback)) {
    int outBegIdx = 0, outNBElement = 0;
    TA_RetCode retCode;
    {
      nb::gil_scoped_release release;
      retCode =
          compute_func(&outBegIdx, &outNBElement, outData.get() + lookback);
    }
    check_ta_retcode(retCode, name);
  }
  return DoubleArrayOUT(outData.get(), {size}, std::move(owner));
}
```

### 2.3 手写 C++ 指标踩过的两个边界坑

并不是所有指标都来自 TA-Lib。`src/overlap.cpp` 中手写了 `zigzag`、`alma`、`evwma`、`zlema` 四个扩展算法，因为没有经过 `apply_ta_func`，初版暴露出两类典型 C++ 边界隐患：

1. **无符号下溢越界**：`alma`/`evwma`/`zlema` 直接计算 `int lookback = optInTimePeriod - 1;` 并做 `static_cast<size_t>(optInTimePeriod - 1)`，却未拦截 `optInTimePeriod <= 0`（`alma` 还缺 `optInSigma <= 0` 检查）。传入 `timeperiod=0` 或负数时，转成 `size_t` 会下溢为极大值或触发 `std::vector` 异常分配。
2. **判空早于等长校验**：`zigzag` 与 `evwma` 原本把判空条件（如 `inHigh.size() == 0 || inLow.size() == 0`）写在 `check_lengths(...)` 前面，导致传入一个空数组配一个非空数组时静默返回空数组，而非抛出 `ValueError`。

修复方式直接且零成本：所有手写多输入函数统一**先校验参数范围、再检查数组等长、最后判空返回**：

```cpp
// src/overlap.cpp
DoubleArrayOUT evwma(DoubleArrayIN inReal, DoubleArrayIN inVolume,
                     int optInTimePeriod = 30) {
  if (optInTimePeriod <= 0) {
    throw std::invalid_argument("EVWMA: optInTimePeriod must be > 0");
  }
  check_lengths("EVWMA", inReal.shape(0), {inVolume.shape(0)});
  if (inReal.size() == 0) {
    return DoubleArrayOUT(nullptr, {0}, nb::handle());
  }
  // ...
}
```

---

## 3. GIL 释放与 Free-Threaded Python 的真实边界

### 3.1 为什么用局部 `nb::gil_scoped_release` 而非整函数 `nb::call_guard`

在 `nanobind` 中释放 GIL 有两种写法：绑定时挂 `nb::call_guard<nb::gil_scoped_release>()`，或在函数体内用花括号限定 `nb::gil_scoped_release` 作用域。

对数值扩展来说，**整函数 `call_guard` 是高危陷阱**。回头看上一节的 `apply_ta_func`：函数开头要构造 `nb::capsule`（调用 `PyCapsule_New`），结尾要构造 `DoubleArrayOUT` 甚至 `nb::make_tuple`（全部依赖 Python C API）。如果用 `call_guard` 把整个函数包进无 GIL 区，就会直接撞上 Python C API 崩溃。把 `nb::gil_scoped_release` 严格收窄到只包裹 `TA_Func(...)` 纯 C 计算块，既保证了 100% C API 安全，也让异常抛出时的析构路径极其清晰。

### 3.2 TA-Lib 全局状态与 `FREE_THREADED` 退出防线

根据 TA-Lib 官方线程规范（`rT10` / `rT11`），C 版 TA-Lib 将不稳定周期与 K 线形态参数保存在进程级全局状态中；只要运行期间不并发调用 `TA_SetUnstablePeriod`、`TA_SetCandleSettings` 或 `TA_Shutdown`，任意数量线程并发调用计算函数都是线程安全的。

在开启 `FREE_THREADED` 后，`src/pytafast_ext.cpp` 仍有一个隐蔽风险：初版的 `initialize()` 用了 `std::call_once`，但 `shutdown()` 裸调了 `TA_Shutdown()`。若多线程或在 `atexit` 回调前后发生重复调用，缺少幂等保护。补上 `std::atomic<bool>` 原子交换后，初始化与退出流程才真正安全完整：

```cpp
// src/pytafast_ext.cpp
static std::once_flag ta_init_flag;
static std::atomic<bool> ta_initialized{false};

void initialize() {
  std::call_once(ta_init_flag, []() {
    TA_RetCode retcode = TA_Initialize();
    check_ta_retcode(retcode, "TA_Initialize");
    ta_initialized.store(true, std::memory_order_release);
  });
}

void shutdown() {
  if (ta_initialized.exchange(false, std::memory_order_acq_rel)) {
    TA_RetCode retcode = TA_Shutdown();
    check_ta_retcode(retcode, "TA_Shutdown");
  }
}
```

### 3.3 实测基准：单线程持平与 4 线程并发收益

我们在 Apple M1 Pro（10 核 arm64）、Python 3.12.8、NumPy 2.5.5 下，使用仓库自带的 `tests/test_benchmark.py`（样本为随机生成的 `N = 5,000` `float64` 连续数组）直接对比 `pytafast 0.6.2` 与官方 Cython 版 `TA-Lib 0.8.4`：

![Apple M1 Pro 上 pytafast 0.6.2 与官方 TA-Lib 0.8.4 单线程及 4 线程并发基准对比](/images/blog/nanobind3_fig1_pytafast_benchmark.png)

完整中位耗时（Median）与吞吐量（OPS）明细如下：

| 基准项 | 场景 | `pytafast 0.6.2` (`nanobind 3.2.0`) | `TA-Lib 0.8.4` (Cython) | 相对对比（中位耗时） |
| :--- | :--- | ---: | ---: | :--- |
| `SMA(30)` | 单线程，`N = 5,000` | **10.50 µs**（92.95 Kops/s） | 10.67 µs（91.82 Kops/s） | `pytafast` 快 **1.02x**（基本持平） |
| `RSI(14)` | 单线程，`N = 5,000` | 18.75 µs（52.42 Kops/s） | **18.50 µs**（52.76 Kops/s） | 基本持平（0.99x） |
| `MACD` | 单线程，3 输出 | 11.42 µs（85.28 Kops/s） | **11.38 µs**（87.72 Kops/s） | 基本持平（1.00x） |
| `ATR(14)` | 单线程，3 输入 | 7.92 µs（122.91 Kops/s） | **7.58 µs**（130.73 Kops/s） | 慢约 0.34 µs（0.96x） |
| `CDLENGULFING` | 单线程，4 输入 | 7.92 µs（124.62 Kops/s） | **6.63 µs**（147.02 Kops/s） | 慢约 1.29 µs（0.84x） |
| `Concurrency_SMA` | 4 线程 × 100 任务 | **1.79 ms**（523.5 ops/s） | 2.88 ms（340.5 ops/s） | `pytafast` 快 **1.61x** |
| `Concurrency_RSI` | 4 线程 × 100 任务 | **2.07 ms**（440.2 ops/s） | 2.84 ms（343.3 ops/s） | `pytafast` 快 **1.37x** |
| `Concurrency_MACD` | 4 线程 × 100 任务 | **2.31 ms**（369.6 ops/s） | 3.42 ms（292.7 ops/s） | `pytafast` 快 **1.49x** |

这组数据反映出一个很直接的工程事实：

- **微秒级单线程调用里，底层跑的是同一份 TA-Lib C 代码**。单输入指标上，`nanobind 3.2` + 薄 Python 包装与手写 Cython 几乎零差距；到了 3–4 输入的 `ATR` 与 `CDLENGULFING`，每次调用需要多做几轮 Python 参数归一化、C++ 等长校验与 GIL 释放/重获切换，带来约 0.3–1.3 µs 的固定开销。
- **进入并发或异步批处理后，格局立刻反转**。在 4 线程 `ThreadPoolExecutor` 压测下，`pytafast` 凭借全函数释放 GIL，批处理中位耗时稳定领先 **1.37x–1.61x**（吞吐提升 26%–54%）。对于需要同时计算上百只标的或多因子矩阵的量化流水线，这才是改用 `nanobind` 的真正收益。

---

## 4. Python 适配层的克制设计：单次热路径、单一算法源与反过度抽象

C++ 层写完后，Python 包装层最容易滑向两个极端：要么把上千行代码全塞进 `__init__.py`，要么为了“解耦”造出一堆只有单一实现的 Protocol 和 Manager 类。参考苹果现代 API 设计准则（先用具体类型、优先值语义、克制类层级），我们在重构 `pytafast` 时只做了三项高杠杆收敛。

### 4.1 零导入 `pandas` 探测与 `_prepare_input` 单次判断

`pytafast` 承诺仅传 NumPy 数组时不触发 `import pandas`（由子进程单测 `test_lazy_import_skips_plotly_and_pandas` 严格把关）。重构前，每个指标包装器都要先调用 `_is_pandas_series(x)`，再调用 `_ensure_array(x)`，而 `_ensure_array` 内部又执行了一遍 `_is_pandas_series`，平白翻倍了分发判断。

合并为 `src/pytafast/_core.py` 的 `_prepare_input` 后，热路径压成单次分支：

```python
# src/pytafast/_core.py
def _prepare_input(x: _Any) -> tuple[np.ndarray, _Any]:
    """Single-pass input normalization returning (contiguous float64 ndarray, pandas Index | None)."""
    if type(x) is np.ndarray:
        if x.dtype == np.float64 and x.flags["C_CONTIGUOUS"]:
            return x, None
        return np.ascontiguousarray(x, dtype=np.float64), None

    pd_mod = _get_pandas()
    if pd_mod is not None and isinstance(x, pd_mod.Series):
        idx = x.index
        raw = x.to_numpy()
        if (
            isinstance(raw, np.ndarray)
            and raw.dtype == np.float64
            and raw.flags["C_CONTIGUOUS"]
        ):
            return raw, idx
        return np.ascontiguousarray(raw, dtype=np.float64), idx

    if isinstance(x, np.ndarray) and x.dtype == np.float64 and x.flags["C_CONTIGUOUS"]:
        return x, None
    return np.ascontiguousarray(x, dtype=np.float64), None
```

对最常见的 C 连续 `float64` `np.ndarray`，`type(x) is np.ndarray` 精确命中后直接返回 `(x, None)`，连 `sys.modules` 字典查询都不触发。

### 4.2 单一算法源：终结纯 Python 指标的 NaN 语义漂移

除了 C++ 指标，库里还包含 13 个迁移自 R 语言 `TTR`/`quantmod` 生态的纯 Python 复合指标（`KST`、`SMI`、`HMA`、`VHF`、`EMV`、`DPO` 等）。初版实现给 `pd.Series` 和 `np.ndarray` 各自写了独立分支：Pandas 分支用 `.dropna()` + `.reindex()`，NumPy 分支则假设所有 NaN 都在头部并硬写尾部切片 `res[len(x) - len(s2):] = s2`。一旦数组中间出现缺失值，NumPy 路径就会静默错位。

重构将其全部移入 `src/pytafast/_custom.py`，底层统一复用 `_core.py` 的 `_apply_on_valid`：用布尔掩码 `valid = ~np.isnan(arr)` 提取有效点送入 C++ 函数，再原位回填到等长输出缓冲区（同时兼容单输出与多输出元组，以及空数组/全 NaN 边界）。所有复合指标从此只保留一份 NumPy 算法，出口按 `_wrap_output` 决定是否还原为 `pd.Series`。

### 4.3 精准三分，不搞碎片化拆分

原版 `src/pytafast/__init__.py` 膨胀至 1,431 行，在代码知识图谱（`codegraph`）中吸附了 391 个符号节点，外围挂着 10 个仅 2 节点的工厂函数卫星。我们克制地只拆出两个内部模块（`_core.py` 与 `_custom.py`），把仅 25 行的虚拟异步子模块 `pytafast.aio`（基于 `types.ModuleType` + `asyncio.to_thread`）直接收进 `_core.py`，没有为它单独建文件；绘图子系统也用 `@dataclass(frozen=True, slots=True)` 不可变 `ThemePalette` 替代脆弱的 `id(trace)` 字典，而非新建 `Protocol` 或 `ThemeManager`。

重构前后的静态代码图谱指标变化直观反映了克制拆分的收益：

| 架构指标（`codegraph` 扫描） | 重构前 | 重构后 | 变化 |
| :--- | ---: | ---: | :--- |
| `src/pytafast/__init__.py` 代码行数 | 1,431 行 | 826 行 | **-42.3%** |
| `__init__.py` 符号节点度数 | 86 | 65 | **-24.4%** |
| 逻辑组件数量（生产视图） | 25 个 | 15 个 | 消除 10 个碎片组件与脚本孤岛 |
| 核心输入枢纽社区内聚度 | 0.05 | 0.09 | **+80%** |
| 文件级循环导入 | 0 | 0 | 保持零环 |
| 回归测试通过数 | 838 passed | 849 passed | 新增 C++ 边界与中间 NaN 一致性测试 |

---

## 5. 工程落地的 Trade-offs 与检查清单

把 `nanobind 3.x` 用在自己的数值计算项目前，可以按下面 5 条边界核对取舍：

1. **先跑通 Linked Mode，再评估 Split Mode**：单扩展或低频发版的科学计算库，Linked Mode 配合 `cibuildwheel` 更省心，且无额外 PyPI 运行时依赖；只有当项目包含多个 `.so` 且 wheel 矩阵严重拖慢 CI 时，Split Mode 的收益才大于依赖管理成本。
2. **输入放宽到 `nb::device::cpu`，输出收紧到目标生态**：不要把输入写死成 `nb::numpy`，白白放弃通过 DLPack 零拷贝对接 PyTorch 与 JAX 的能力。
3. **GIL 释放只包纯计算，不包 Python 对象构造**：拒绝给含 `nb::capsule`、`nb::make_tuple` 或 `nb::cast` 的函数盲目挂整函数 `nb::call_guard<nb::gil_scoped_release>()`。
4. **开启 `FREE_THREADED` 必须审计所有 C 全局状态**：不仅看计算函数本身，还要核查库级初始化/反初始化（如 `TA_Shutdown`）以及 Python 侧模块级可变缓存。
5. **用实测数据决定是否下沉 C++**：对于 5–10 µs 级别的函数，不要想当然在 Python 层开线程池并发（线程调度开销很容易反超计算本身）；只有在基准测试明确指向计算瓶颈时，再把热点循环整体下沉到单次释放 GIL 的 C++ 函数里。

---

## FAQ

### nanobind 3.x 的 Split Mode (`BACKEND_MODULE`) 适合所有数值扩展吗？

不一定。Split Mode 用 Python 3.10 稳定 ABI 前端配合独立的 `nanobind-backend` 轮子，大幅压缩多版本 wheel 构建矩阵，但它引入了额外的运行时包依赖；结合 `FREE_THREADED` 时需要 Python 3.15+ 的试验性 `abi3t`。对于 `pytafast` 这类单扩展、面向 Python 3.11–3.15 且追求零额外运行时依赖的库，Linked Mode 配合 `FREE_THREADED`、`LTO` 与 `NOMINSIZE` 是更直接的默认选择。

### 为什么不能直接给 nanobind 的 ndarray 绑定函数加 `nb::call_guard<nb::gil_scoped_release>()`？

`nb::call_guard` 会在进入函数体前释放 GIL、退出函数体后重新获取。若函数体内调用了 `nb::capsule` 构造、`nb::make_tuple` 或任何 Python C API，无 GIL 状态下会直接触发崩溃或未定义行为。正确做法是在 C++ 模板内仅对纯 C/C++ 计算块局部使用 `nb::gil_scoped_release`。

### pytafast 与官方 Cython 版 TA-Lib 相比，单线程和多线程性能差距有多大？

在 Apple M1 Pro、Python 3.12.8、`N = 5,000` `float64` 数组实测下，单线程 `SMA(30)`、`RSI(14)`、`MACD` 中位耗时分别为 10.50 µs、18.75 µs、11.42 µs，与官方 `TA-Lib 0.8.4` 基本持平（0.99x–1.02x）；4 线程并发执行 100 次计算时，`pytafast` 的 SMA/RSI/MACD 中位批处理耗时为 1.79 ms、2.07 ms、2.31 ms，比官方 TA-Lib 快 1.37x–1.61x。

### 启用 `FREE_THREADED` 后，TA-Lib 的 C 库在多线程下安全吗？

根据 TA-Lib 官方线程规范（`rT10`/`rT11`），只要进程内没有并发修改全局设置（`TA_SetUnstablePeriod`、`TA_SetCandleSettings` 或 `TA_Shutdown`），多线程同时调用指标函数是安全的。`pytafast` 通过 `std::once_flag` 保证单次 `TA_Initialize`，并用 `std::atomic<bool>` 保护 `TA_Shutdown` 的幂等退出。
