---
projectSlug: pylibheif
lang: en
updatedDate: 2026-12-30
faqs:
  - q: What differentiates pylibheif from other Python HEIF bindings?
    a: Built on nanobind, pylibheif offers zero-copy Python Buffer Protocol / NumPy plane sharing, lifetime-decoupled read-only memoryview export (write_to_memoryview), >300k OPS streaming I/O, and multi-threaded C++ SIMD ISO 21496-1 HDR Gain Map reconstruction.
  - q: Do I need to learn the low-level HeifContext API to get started?
    a: No. Calling pylibheif.register_pillow_opener() enables standard Pillow Image.open() / im.save() workflows for HEIC and AVIF, and the bundled heif CLI handles single-file and multi-process batch conversion out of the box.
---

## Overview

`pylibheif` provides high-performance **nanobind** Python bindings for `libheif` (backed by `libde265`, `x265`, `DAV1D`, `AOM`, and `OpenJPEG`), targeting modern HEIC, AVIF, and JPEG2000 containers.

Its architecture eliminates redundant buffer copies and GIL contention across Python imaging pipelines:

- **Bidirectional zero-copy memory**: Decoded pixel planes expose directly as NumPy arrays through the Python Buffer Protocol. Encoded binaries can be exported via `write_to_memoryview()`, returning a read-only `memoryview` whose lifetime is decoupled from `HeifContext`—avoiding intermediate `memcpy` and peak-memory doubling.
- **Unified speed presets & concurrency**: Cross-codec presets (`ultrafast`, `fast`, `balanced`, `quality`), automatic AV1 tile multithreading (`auto-tiles`), cgroups-aware thread sizing, and dedicated `asyncio` wrappers.
- **Full metadata & HDR pipeline**: Reads and writes EXIF, XMP, ICC, and physical-unit HDR metadata (CLLI, MDCV, AMVE), alongside a multi-threaded C++ SIMD kernel for ISO 21496-1 / Apple / Ultra HDR Gain Map fusion.

## Basic Usage

### 1. Read HEIC / AVIF into a Zero-Copy NumPy Array

Using `HeifContext` as a context manager ensures deterministic RAII cleanup of native resources:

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
    # Zero-copy view of the (height, width, 3) pixel plane
    arr = img.get_plane(pylibheif.HeifChannel.Interleaved, False)
```

### 2. Zero-Copy Encode & Export via `memoryview`

Ideal for web services, object-storage uploads, and streaming checksums—`mv` remains valid after the context exits:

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

### 3. Pillow Plugin & Batch CLI

Drop into existing Pillow pipelines or run multi-process directory transcoding without touching container handles:

```python
from PIL import Image
import pylibheif

pylibheif.register_pillow_opener()
im = Image.open("photo.heic")
im.save("output.avif", preset="fast", quality=80)
```

```bash
# Single-file conversion & recursive multi-process batch sync
heif convert input.heic output.avif --preset fast --quality 75
heif convert ./photos/ -o ./converted/ --format avif --jobs 4 -r --skip-existing
```
