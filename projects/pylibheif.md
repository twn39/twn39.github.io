# pylibheif (twn39/pylibheif)

> 基于 nanobind 构建的高性能 libheif (HEIC / AVIF / JPEG2000) Python 零拷贝绑定

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects/pylibheif.md)
- Canonical URL: https://bitsbyteslab.com/projects/pylibheif/
- Repository: https://github.com/twn39/pylibheif
- Full Docs: https://bitsbyteslab.com/pylibheif/
- Version: v1.23.1 | License: LGPL-3.0 | Stars: 1 | Forks: 0
- Runtime Platform: Python 3.11+ · macOS / Linux / Windows
- 环境要求: Python ≥ 3.11 · NumPy ≥ 1.26（可选 Pillow 集成：pip install "pylibheif[pillow]"）

---

## 快速安装 · Quick Install

- `uv add pylibheif`
- `pip install pylibheif`
- `git clone --recursive https://github.com/twn39/pylibheif.git`

## 技术规格 · Technical Spec

- **绑定与底层编解码**: nanobind + libheif (libde265 / x265 / DAV1D / AOM / OpenJPEG)
- **生态与工具链**: NumPy · Pillow Plugin · asyncio Wrappers · heif / heic CLI

## 项目介绍

`pylibheif` 是面向现代高动态图像容器（HEIC / AVIF / JPEG2000）打造的 C++/Python 绑定库，基于 **nanobind** 封装 `libheif`（底层集成 `libde265`、`x265`、`DAV1D`、`AOM` 与 `OpenJPEG`）。

它的设计重点在于消除 Python 图像处理流水线中的多余内存拷贝与 GIL 阻塞：

- **双向零拷贝内存模型**：解码后的像素平面可通过 Python Buffer Protocol 直接暴露为 NumPy 数组；编码导出支持 `write_to_memoryview()`，直接返回与 `HeifContext` 生命周期解耦的只读 `memoryview`，避免额外 `memcpy` 与峰值内存翻倍。
- **跨编解码器速度预设与并发**：提供统一的 `ultrafast` / `fast` / `balanced` / `quality` 预设，AV1 编码自动启用 `auto-tiles` 多线程，并支持 cgroups CPU 配额自适应与 `asyncio` 异步封装。
- **端到端 HDR 与元数据**：完整读写 EXIF / XMP / ICC 及 HDR 物理元数据（CLLI、MDCV、AMVE），内置多核 C++ SIMD 的 ISO 21496-1 / Apple / Ultra HDR Gain Map 融合管线。

## 基本使用方法

### 1. 读取 HEIC / AVIF 并零拷贝获取 NumPy 数组

使用 `HeifContext` 上下文管理器可自动回收底层 C++ 资源：

```python
import pylibheif

with pylibheif.HeifContext() as ctx:
    ctx.read_from_file("image.heic")
    handle = ctx.get_primary_image_handle()
    print(f"Size: {handle.width}x{handle.height}, alpha: {handle.has_alpha}")

    img = handle.decode(
        pylibheif.HeifColorspace.RGB,
        pylibheif.HeifChroma.InterleavedRGB,
    )
    # 零拷贝获取 (height, width, 3) 像素平面
    arr = img.get_plane(pylibheif.HeifChannel.Interleaved, False)
```

### 2. 零拷贝编码并导出为 `memoryview`

适合 Web API、对象存储或哈希计算等流式后端场景，编码完成后即使关闭上下文，`mv` 依然安全有效：

```python
import hashlib
import pylibheif

width, height = 1920, 1080
img = pylibheif.HeifImage(
    width,
    height,
    pylibheif.HeifColorspace.RGB,
    pylibheif.HeifChroma.InterleavedRGB,
)
img.add_plane(pylibheif.HeifChannel.Interleaved, width, height, 8)
plane = img.get_plane(pylibheif.HeifChannel.Interleaved, True)
plane[:] = rgb_array  # shape: (height, width, 3), uint8

with pylibheif.HeifContext() as ctx:
    encoder = pylibheif.HeifEncoder(
        pylibheif.HeifCompressionFormat.AV1,
        preset="fast",
    )
    encoder.set_lossy_quality(85)
    encoder.encode_image(ctx, img)
    mv = ctx.write_to_memoryview()

sha256 = hashlib.sha256(mv).hexdigest()
```

### 3. Pillow 插件与 CLI 批量转码

若只需接入现有 Pillow 流程或命令行批量处理，无需操作底层容器对象：

```python
from PIL import Image
import pylibheif

pylibheif.register_pillow_opener()
im = Image.open("photo.heic")
im.save("output.avif", preset="fast", quality=80)
```

```bash
# 单文件转码与多进程目录递归批处理
heif convert input.heic output.avif --preset fast --quality 75
heif convert ./photos/ -o ./converted/ --format avif --jobs 4 -r --skip-existing
```

## 常见问题 · FAQ

### pylibheif 和直接调用系统 libheif 或其他绑定相比有什么优势？

pylibheif 基于 nanobind 构建，提供零拷贝 Python Buffer Protocol / NumPy 平面共享、生命周期解耦的只读 memoryview 编码导出（write_to_memoryview）、超 300k OPS 的流式 I/O 以及原生 ISO 21496-1 HDR Gain Map C++ SIMD 重建。

### 必须学习底层 HeifContext API 才能使用吗？

不需要。调用 pylibheif.register_pillow_opener() 即可将 pylibheif 注册为 Pillow 的默认 HEIC / AVIF 编解码插件，也可以直接使用内置的 heif 命令行工具进行单文件或目录多进程批量转换。

## Links

- GitHub: https://github.com/twn39/pylibheif
- Issues: https://github.com/twn39/pylibheif/issues
- Releases: https://github.com/twn39/pylibheif/releases
- Full Docs: https://bitsbyteslab.com/pylibheif/
