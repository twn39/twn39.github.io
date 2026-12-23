---
title: "Building High-Performance Numerical Extensions with nanobind 3.x: Zero-Copy ndarray, Free-Threading, and Pragmatic Architecture in pytafast"
description: "Lessons from wrapping 150+ TA-Lib indicators in pytafast v0.6.2 with nanobind 3.2.0: evaluating Split Mode vs. Linked Mode, zero-copy nb::ndarray and nb::capsule ownership, free-threaded GIL boundaries, and restrained Python layering."
lang: "en"
translationSlug: "nanobind-3-pytafast-architecture"
pubDate: 2026-12-23
project: "pytafast"
tags: ["nanobind", "C++17", "Python", "TA-Lib", "Free-Threading", "Zero-Copy"]
readingTime: 12
coverImage: "/images/blog/nanobind3_fig1_pytafast_benchmark.png"
coverAlt: "Single-thread microsecond latency and 4-thread concurrency benchmark comparing pytafast 0.6.2 (nanobind 3.2.0) and official TA-Lib 0.8.4 (Cython) on Apple M1 Pro"
coverSpec: "FIG 01 · NANOBIND 3.2.0 VS CYTHON · PYTAFAST 0.6.2 · APPLE M1 PRO · N = 5,000"
featured: true
faqs:
  - q: "Is nanobind 3.x Split Mode (BACKEND_MODULE) the right default for every numerical extension?"
    a: "No. Split Mode pairs a Python 3.10 stable-ABI frontend with a separate nanobind-backend wheel to shrink multi-version build matrices, but it adds a runtime package dependency and requires provisional abi3t on Python 3.15+ when combined with FREE_THREADED. For a single-extension library like pytafast targeting zero extra runtime dependencies across Python 3.11–3.15, Linked Mode with FREE_THREADED, LTO, and NOMINSIZE is the more direct default."
  - q: "Why should you avoid nb::call_guard<nb::gil_scoped_release>() on nanobind ndarray wrapper functions?"
    a: "nb::call_guard releases the GIL before entering the function body and reacquires it on exit. If the body constructs an nb::capsule, builds an nb::tuple, or calls any Python C API, executing without the GIL causes crashes or undefined behavior. Scope nb::gil_scoped_release strictly around the pure C/C++ compute block instead."
  - q: "How does pytafast compare to official Cython TA-Lib in single-thread and multi-thread benchmarks?"
    a: "On Apple M1 Pro with Python 3.12.8 and N = 5,000 float64 arrays, single-thread medians for SMA(30), RSI(14), and MACD are 10.50 µs, 18.75 µs, and 11.42 µs—effectively on par with official TA-Lib 0.8.4 (0.99x–1.02x). Under 4-thread concurrency (100 tasks), pytafast finishes SMA, RSI, and MACD batches in 1.79 ms, 2.07 ms, and 2.31 ms, running 1.37x–1.61x faster than TA-Lib."
  - q: "Is the TA-Lib C library thread-safe when FREE_THREADED is enabled?"
    a: "Per TA-Lib's threading specification (rT10/rT11), concurrent indicator calls across threads are safe as long as no process-wide setting is mutated concurrently (TA_SetUnstablePeriod, TA_SetCandleSettings, or TA_Shutdown). pytafast guards single initialization with std::once_flag and makes TA_Shutdown idempotent with std::atomic<bool>."
---

> **Environment**: Apple M1 Pro (10-core arm64), macOS 26.6.2, Python 3.12.8 (built for 3.11–3.15), `nanobind 3.2.0`, `scikit-build-core >= 1.1.2`, `NumPy 2.5.5`, `Pandas 3.1.2`, `TA-Lib 0.8.4`, `pytafast 0.6.2`  
> **Core Question**: When wrapping 150+ C numerical functions with `nanobind 3.x`, how do you deliver zero-copy tensor interop, free-threaded concurrency safety, automatic `.pyi` stubs, and a clean Python adapter layer without drifting into over-abstraction?

## TL;DR: Key Takeaways

Built on `nanobind 3.2.0` and C++17, `pytafast` statically links TA-Lib into a single 2,387.8 KB extension accompanied by a generated 352-line `pytafast_ext.pyi` stub. On `N = 5,000` `float64` arrays, single-thread single-input latency matches official Cython `TA-Lib 0.8.4` (`SMA(30)`: 10.50 µs vs. 10.67 µs), while 4-thread concurrent batches run **1.37x–1.61x faster** via scoped `nb::gil_scoped_release`. The architectural decisions that carry the most weight are keeping Linked Mode (`FREE_THREADED LTO NOMINSIZE`) for a single extension, transferring output buffers safely through `unique_ptr -> nb::capsule`, scoping GIL release strictly to C compute blocks with an atomic `TA_Shutdown` guard, and collapsing Python dispatch into a single-pass `_prepare_input` path backed by one NumPy implementation per composite indicator.

---

## 1. What Changed in nanobind 3.x: Split Mode, Free-Threading, and Build Choices

The headline feature of `nanobind` 3.x (3.0–3.2) is **Split Mode**, and it is also the feature most frequently adopted without checking the trade-offs. For a numerical extension, the build mode governs runtime dependencies, minimum Python ABI, and wheel matrix complexity.

### 1.1 Linked Mode vs. `STABLE_ABI` vs. Split Mode

`nanobind 3.0.0` introduced Split Mode to solve two real limitations of Python's Limited API: linked `STABLE_ABI` builds require Python 3.12+ and lock out CPython internal fast paths needed by nanobind's function dispatcher. Split Mode divides an extension into a thin frontend compiled against the Python 3.10 stable ABI (one wheel per platform) and a version-specific runtime backend (`nanobind-backend` on PyPI) holding the performance-sensitive dispatcher and type registry.

| Build Mode | CMake Flags | ABI / Python Floor | Extra Runtime Dependency | Best Fit |
| :--- | :--- | :--- | :--- | :--- |
| **Linked Mode (Static)** | `NB_STATIC` (default), `FREE_THREADED LTO` | One wheel per Python minor version | None (self-contained `.so`) | 1–2 extensions, zero extra runtime dependencies, peak dispatch speed |
| **Linked + `STABLE_ABI`** | `STABLE_ABI` | Python 3.12+ (ignored on free-threaded builds) | None | 3.12+ libraries tolerant of limited-API dispatch overhead |
| **Split Mode** | `BACKEND_MODULE nanobind_backend` | Python 3.10+ stable ABI frontend | `nanobind-backend` wheel | Multi-extension packages with large CI wheel matrices |
| **Split Mode + `FREE_THREADED`** | `BACKEND_MODULE ... FREE_THREADED` | Provisional `abi3t` on Python 3.15+ (PEP 803) | Matching backend | Early adopters targeting 3.15t+ stable ABI |

`pytafast` sits cleanly in the first row. The package ships a single C++ extension (`pytafast_ext`), supports Python 3.11–3.15 including 3.13t+ free-threaded interpreters, and avoids pulling an external backend package at install time. Its `CMakeLists.txt` stays on Linked Mode with `FREE_THREADED`, `LTO`, `NOMINSIZE`, and automated stub generation:

```cmake
# CMakeLists.txt
nanobind_add_module(pytafast_ext
  FREE_THREADED
  LTO
  NOMINSIZE
  src/pytafast_ext.cpp
  src/overlap.cpp
  src/momentum.cpp
  # ... 10 domain-grouped translation units total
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

Three build flags matter directly for numerical libraries:

- **`FREE_THREADED`**: Ignored automatically on standard GIL-enabled Python builds; on Python 3.13t+ free-threaded builds it defines `NB_FREE_THREADED` and opts the module into GIL-less execution so importing `pytafast` does not force the entire interpreter back onto the global lock.
- **`NOMINSIZE` + `LTO`**: `nanobind` defaults to size-oriented optimization (`-Os`). Because `pytafast` statically links all of TA-Lib, `NOMINSIZE` restores full vectorization (`-O3`) while `LTO` enables cross-unit inlining. The resulting `pytafast_ext.cpython-312-darwin.so` is 2,387.8 KB.
- **`nanobind_add_stub` + `MARKER_FILE py.typed`**: Generates the 352-line (58.8 KB) `pytafast_ext.pyi` directly during compilation, and a test asserts parity between the installed stub and the repository copy so C++ signature updates never silently drift.

### 1.2 Where 3.x Wrapper Micro-Optimizations Do—and Don't—Apply

`nanobind 3.0.0` delivered major wins for C++-to-Python object manipulation: in upstream benchmarks, interned string keys drop `obj.attr("name")` from 30 ns to 9 ns, trimmed `Py_INCREF`/`Py_DECREF` calls speed up wrapper calls by 1.3x–1.4x, exception-free `nb::make_iterator` cuts a 4-element loop from 5,167 ns to 125 ns, and `nb::list_builder`/`nb::tuple_builder` accelerate fixed-size sequence construction.

For array-oriented workloads, those gains are secondary. Whenever data is a homogeneous numeric buffer, crossing the boundary via `nb::ndarray` outperforms any Python sequence builder by orders of magnitude. `pytafast` restricts Python container construction to 2- and 3-element `nb::tuple` returns for multi-output indicators like `MACD` and `BBANDS`, keeping every numerical element inside raw contiguous buffers and `gsl::span`.

---

## 2. Zero-Copy `nb::ndarray` and Exception-Safe `nb::capsule` Ownership

Wrapping 150+ TA-Lib functions rarely fails on math. The failure modes live at the FFI boundary: accidental input copies across array libraries, and heap leaks or out-of-bounds writes when C++ buffers cross into Python.

```text
NumPy / PyTorch / JAX / pandas.Series
  --> Python _prepare_input() [single check: ndarray zero-copy | Series index capture]
  --> C++ DoubleArrayIN (nb::device::cpu, const double, nb::c_contig, nb::ndim<1>)
  --> alloc_output(): unique_ptr<double[]> -> NaN lookback fill -> release() -> nb::capsule
  --> { nb::gil_scoped_release; TA_Func(...); }
  --> DoubleArrayOUT / nb::typed<nb::tuple, ...>
  --> Python _wrap_output() [ndarray passthrough | Series index & name restore]
```

### 2.1 Accepting Multi-Framework Buffers with `nb::device::cpu`

`src/common.h` defines the core I/O aliases concisely:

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

Two details pay dividends across the whole repository:

1. **Tag inputs as `nb::device::cpu`, not `nb::numpy`**: nanobind's `ndarray` caster speaks both the Python Buffer Protocol and DLPack. Constraining inputs to `nb::device::cpu` + `const double` + `nb::c_contig` + `nb::ndim<1>` lets NumPy arrays, CPU PyTorch tensors, and JAX arrays pass directly into `inReal.data()` with zero copies and zero framework-specific C++ headers. Outputs remain `nb::numpy` so callers get predictable `numpy.ndarray` objects.
2. **Use `nb::typed<nb::tuple, ...>` for multi-output stubs**: Returning an untyped `nb::tuple` forces `nanobind_add_stub` to emit bare `-> tuple`, breaking downstream type inference in `ty` and Pyright. Using `DoubleArray3OUT` emits exact element-wise tuple annotations automatically.

### 2.2 Exception-Safe Ownership Transfer via `unique_ptr -> nb::capsule`

Output buffers are allocated in C++ and reclaimed later by NumPy's garbage collector. `alloc_output` centralizes that handoff:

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

The order is strict: `std::unique_ptr` owns the buffer while lookback NaNs are written; `release()` runs only when handing the pointer to `nb::capsule` with a `noexcept` `delete[]` deleter. `apply_ta_func` (plus `_2out` and `_3out`) then collapses lookback validation, allocation, GIL release, and return-code mapping into one template:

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

### 2.3 Two Boundary Bugs Caught in Hand-Written C++ Indicators

Four indicators in `src/overlap.cpp` (`zigzag`, `alma`, `evwma`, `zlema`) are implemented directly in C++ rather than wrapping TA-Lib. Bypassing `apply_ta_func` exposed two subtle bugs during our audit:

1. **Unsigned underflow on invalid periods**: `alma`, `evwma`, and `zlema` computed `int lookback = optInTimePeriod - 1` and cast `optInTimePeriod - 1` to `size_t` without rejecting `optInTimePeriod <= 0` (or `optInSigma <= 0` in `alma`). Passing `0` or a negative period could underflow indices or trigger bogus `std::vector` allocations.
2. **Empty short-circuit before length validation**: `zigzag` and `evwma` returned an empty array whenever either input was empty (e.g., `inHigh.size() == 0 || inLow.size() == 0`) *before* calling `check_lengths`. Mixing one empty array with one non-empty array silently succeeded instead of raising `ValueError`.

Every hand-written C++ indicator now enforces a strict preamble order: **parameter bounds first, equal-length check second, empty fast-return third**:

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

## 3. GIL Release and Free-Threaded Python Boundaries

### 3.1 Scoped `nb::gil_scoped_release` vs. Function-Wide `nb::call_guard`

nanobind offers two ways to release the GIL: attaching `nb::call_guard<nb::gil_scoped_release>()` at `m.def(...)`, or placing `nb::gil_scoped_release` inside a local block.

For ndarray wrappers, **function-wide `call_guard` is unsafe**. `apply_ta_func` invokes Python C APIs both before computation (`nb::capsule` construction) and after computation (`DoubleArrayOUT` / `nb::make_tuple`). Wrapping the entire function in `call_guard` executes those Python C API calls without the GIL held. Scoping `nb::gil_scoped_release` strictly around the pure C `TA_Func(...)` invocation preserves full concurrency while keeping every Python object operation inside the GIL-held path.

### 3.2 TA-Lib Global State and Idempotent `FREE_THREADED` Shutdown

Under TA-Lib's threading specification (`rT10`/`rT11`), the C library stores unstable-period and candlestick settings in process-wide globals. Concurrent indicator calls across arbitrary threads are safe as long as no thread concurrently mutates global settings (`TA_SetUnstablePeriod`, `TA_SetCandleSettings`, or `TA_Shutdown`).

With `FREE_THREADED` enabled, `src/pytafast_ext.cpp` had an asymmetry: `initialize()` used `std::call_once`, while `shutdown()` invoked `TA_Shutdown()` unconditionally. Adding an atomic flag (`std::atomic<bool>`) makes shutdown safe and idempotent under repeated or concurrent teardown calls:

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

### 3.3 Benchmarks: Micro-Latency Parity and 4-Thread Concurrency Gains

Running `tests/test_benchmark.py` on an Apple M1 Pro (10-core arm64) with Python 3.12.8, NumPy 2.5.5, and `N = 5,000` contiguous `float64` arrays compares `pytafast 0.6.2` directly against official Cython `TA-Lib 0.8.4`:

![Benchmark comparing pytafast 0.6.2 and official TA-Lib 0.8.4 single-thread and 4-thread concurrency latency on Apple M1 Pro](/images/blog/nanobind3_fig1_pytafast_benchmark.png)

| Benchmark | Workload | `pytafast 0.6.2` (`nanobind 3.2.0`) | `TA-Lib 0.8.4` (Cython) | Median Comparison |
| :--- | :--- | ---: | ---: | :--- |
| `SMA(30)` | Single-thread, `N = 5,000` | **10.50 µs** (92.95 Kops/s) | 10.67 µs (91.82 Kops/s) | `pytafast` **1.02x** (parity) |
| `RSI(14)` | Single-thread, `N = 5,000` | 18.75 µs (52.42 Kops/s) | **18.50 µs** (52.76 Kops/s) | Parity (0.99x) |
| `MACD` | Single-thread, 3 outputs | 11.42 µs (85.28 Kops/s) | **11.38 µs** (87.72 Kops/s) | Parity (1.00x) |
| `ATR(14)` | Single-thread, 3 inputs | 7.92 µs (122.91 Kops/s) | **7.58 µs** (130.73 Kops/s) | +0.34 µs (0.96x) |
| `CDLENGULFING` | Single-thread, 4 inputs | 7.92 µs (124.62 Kops/s) | **6.63 µs** (147.02 Kops/s) | +1.29 µs (0.84x) |
| `Concurrency_SMA` | 4 threads × 100 tasks | **1.79 ms** (523.5 ops/s) | 2.88 ms (340.5 ops/s) | `pytafast` **1.61x faster** |
| `Concurrency_RSI` | 4 threads × 100 tasks | **2.07 ms** (440.2 ops/s) | 2.84 ms (343.3 ops/s) | `pytafast` **1.37x faster** |
| `Concurrency_MACD` | 4 threads × 100 tasks | **2.31 ms** (369.6 ops/s) | 3.42 ms (292.7 ops/s) | `pytafast` **1.49x faster** |

The numbers tell an honest engineering story:

- **Single-thread microsecond calls execute the exact same TA-Lib C kernel**. On 1-input functions (`SMA`, `RSI`, `MACD`), `nanobind 3.2` plus a thin Python wrapper matches Cython within measurement noise. On 3- and 4-input functions (`ATR`, `CDLENGULFING`), extra Python-side input normalization, C++ length checks, and GIL toggle overhead add a visible 0.3–1.3 µs.
- **Multi-threaded workloads flip the picture decisively**. Under a 4-worker `ThreadPoolExecutor`, releasing the GIL on every C computation gives `pytafast` a **1.37x–1.61x** median speedup (+26% to +54% throughput). For batch factor pipelines or `asyncio.to_thread` workloads over hundreds of symbols, that concurrency scaling is where `nanobind` earns its keep.

---

## 4. Restrained Python Layering: Single-Pass Dispatch, Single Algorithm Source, No Over-Abstraction

Once the C++ extension is solid, Python adapter layers tend to fail in one of two opposite ways: dumping everything into a single 1,500-line `__init__.py`, or inventing ceremonial `Protocol` and `Manager` classes for abstractions that only have one implementation. Following modern concrete-first, value-semantics design guidance, we applied three high-leverage simplifications.

### 4.1 Zero-Import `pandas` Detection and Single-Pass `_prepare_input`

`pytafast` guarantees that NumPy-only callers never import `pandas` (enforced via subprocess test `test_lazy_import_skips_plotly_and_pandas`). Previously, every wrapper called `_is_pandas_series(x)` and then called `_ensure_array(x)`, which executed `_is_pandas_series(x)` a second time. Consolidating both steps into `_prepare_input` in `src/pytafast/_core.py` cuts that hot-path check in half:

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

When given a contiguous `float64` `np.ndarray`, `type(x) is np.ndarray` returns `(x, None)` immediately without even touching `sys.modules`.

### 4.2 One Algorithm Source to Eliminate Series vs. ndarray NaN Drift

Alongside the C++ bindings, `pytafast` ships 13 pure-Python composite indicators ported from R's `TTR`/`quantmod` (`KST`, `SMI`, `HMA`, `VHF`, `EMV`, `DPO`, etc.). Earlier code maintained separate `if is_series:` and `else:` implementations inside each function: the Pandas branch used `.dropna().reindex()`, while the NumPy branch assumed all NaNs sat at the leading edge and wrote tail slices like `res[len(x) - len(s2):] = s2`. Any interior NaN silently shifted NumPy outputs relative to Pandas.

Moving all 13 indicators into `src/pytafast/_custom.py` and sharing `_apply_on_valid` from `_core.py` eliminates that drift: valid entries are masked with `valid = ~np.isnan(arr)`, passed through the C++ kernel, and written back in place into a NaN-initialized buffer (handling single outputs, tuple outputs, empty arrays, and all-NaN inputs uniformly). Each indicator keeps one NumPy implementation and delegates Series reconstruction to `_wrap_output`.

### 4.3 Three Clean Modules, Not Fragmented Boilerplate

Originally, `src/pytafast/__init__.py` had grown to 1,431 lines and absorbed 391 symbol nodes in the project's static code graph, surrounded by ten 2-node factory satellites. Splitting out just `_core.py` (including the 25-line `pytafast.aio` virtual submodule builder via `types.ModuleType` + `asyncio.to_thread`) and `_custom.py` broke that bottleneck without fragmenting tiny helpers into their own files. In the plotting subpackage, replacing a fragile `id(trace)` dict with an immutable `@dataclass(frozen=True, slots=True)` `ThemePalette` and explicit `(trace, role)` pairs removed state-aliasing risk without adding a `ThemeManager` or a single-implementation `Protocol`.

| Static Code Graph Metric (`codegraph`) | Before | After | Delta |
| :--- | ---: | ---: | :--- |
| `src/pytafast/__init__.py` LOC | 1,431 | 826 | **-42.3%** |
| `__init__.py` symbol node degree | 86 | 65 | **-24.4%** |
| Production logical components | 25 | 15 | Removed 10 micro-satellites & script orphans |
| Core input-hub community cohesion | 0.05 | 0.09 | **+80%** |
| File-level circular imports | 0 | 0 | Clean DAG preserved |
| Regression test suite | 838 passed | 849 passed | Added C++ bounds & interior-NaN parity tests |

---

## 5. Practical Trade-Offs and Pre-Flight Checklist

When building a numerical Python extension on `nanobind 3.x`, five concrete rules prevent most production surprises:

1. **Default to Linked Mode until your wheel matrix actually hurts**: A single-extension library built with `cibuildwheel` stays simpler and dependency-free in Linked Mode. Reach for Split Mode when multiple extensions make per-version wheels genuinely expensive to build and distribute.
2. **Widen input types to `nb::device::cpu`, narrow outputs to your primary ecosystem**: Typing inputs as `nb::numpy` throws away free DLPack zero-copy interop with PyTorch and JAX.
3. **Never put `nb::capsule` or `nb::make_tuple` inside a GIL-released scope**: Prefer a narrow block-level `nb::gil_scoped_release` over function-wide `nb::call_guard` whenever Python wrapper objects are constructed inside the function.
4. **Audit every C global before enabling `FREE_THREADED`**: Check library initialization/teardown (`TA_Initialize`, `TA_Shutdown`) and Python module-level caches, not just the inner compute loops.
5. **Benchmark before adding concurrency or porting to C++**: For 5–10 µs calls, spawning Python thread-pool tasks inside a helper (such as scanning 61 candlestick patterns) can easily cost more than the computation itself. Measure first; if needed, move the entire batch loop into one GIL-released C++ entry point.

---

## FAQ

### Is nanobind 3.x Split Mode (`BACKEND_MODULE`) the right default for every numerical extension?

No. Split Mode pairs a Python 3.10 stable-ABI frontend with a separate `nanobind-backend` wheel to shrink multi-version build matrices, but it adds a runtime package dependency and requires provisional `abi3t` on Python 3.15+ when combined with `FREE_THREADED`. For a single-extension library like `pytafast` targeting zero extra runtime dependencies across Python 3.11–3.15, Linked Mode with `FREE_THREADED`, `LTO`, and `NOMINSIZE` is the more direct default.

### Why should you avoid `nb::call_guard<nb::gil_scoped_release>()` on nanobind ndarray wrapper functions?

`nb::call_guard` releases the GIL before entering the function body and reacquires it on exit. If the body constructs an `nb::capsule`, builds an `nb::tuple`, or calls any Python C API, executing without the GIL causes crashes or undefined behavior. Scope `nb::gil_scoped_release` strictly around the pure C/C++ compute block instead.

### How does pytafast compare to official Cython TA-Lib in single-thread and multi-thread benchmarks?

On Apple M1 Pro with Python 3.12.8 and `N = 5,000` `float64` arrays, single-thread medians for `SMA(30)`, `RSI(14)`, and `MACD` are 10.50 µs, 18.75 µs, and 11.42 µs—effectively on par with official `TA-Lib 0.8.4` (0.99x–1.02x). Under 4-thread concurrency (100 tasks), `pytafast` finishes SMA, RSI, and MACD batches in 1.79 ms, 2.07 ms, and 2.31 ms, running 1.37x–1.61x faster than TA-Lib.

### Is the TA-Lib C library thread-safe when `FREE_THREADED` is enabled?

Per TA-Lib's threading specification (`rT10`/`rT11`), concurrent indicator calls across threads are safe as long as no process-wide setting is mutated concurrently (`TA_SetUnstablePeriod`, `TA_SetCandleSettings`, or `TA_Shutdown`). `pytafast` guards single initialization with `std::once_flag` and makes `TA_Shutdown` idempotent with `std::atomic<bool>`.
