# yt-dlp-qt-gui (twn39/yt-dlp-qt-gui)

> 基于 PySide6-Essentials 与 yt-dlp 内核构建的轻量级跨平台流媒体下载工具

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/projects/yt-dlp-qt-gui.md)
- Canonical URL: https://bitsbyteslab.com/projects/yt-dlp-qt-gui/
- Repository: https://github.com/twn39/yt-dlp-qt-gui
- Version: v0.7.1 | License: GPL-3.0 | Stars: 7 | Forks: 2
- Runtime Platform: Python 3.11–3.14 · PySide6 · macOS / Windows / Linux
- 环境要求: Python 3.11–3.14 · uv · FFmpeg（需在 PATH 中）；下载 YouTube 推荐安装 Deno

---

## 快速安装 · Quick Install

- `uv sync && uv run yt-dlp-qt-gui`
- `git clone https://github.com/twn39/yt-dlp-qt-gui.git`

## 技术规格 · Technical Spec

- **桌面界面与内核**: PySide6-Essentials (No WebEngine) + yt-dlp + curl_cffi TLS Impersonation
- **并发与持久化**: Non-Blocking Worker Threads · SQLite Task Persistence · Rate Limiting
- **跨平台打包**: PyInstaller Slim Bundles (macOS .app / Windows .exe / Linux)

## 项目介绍

`yt-dlp-qt-gui` 是基于 **PySide6-Essentials** 与 **yt-dlp** 内核打造的轻量级跨平台桌面流媒体下载工具，面向希望保留 `yt-dlp` 强大站点覆盖能力、同时又不想每次手敲长命令参数的用户。

核心工程设计：

- **非阻塞并发调度 + SQLite 持久化**：界面主线程与后台下载工作线程完全隔离，支持可配置并行槽位、一键全部开始/暂停、断点续传与失败自动重试，所有任务状态与日志均持久化至本地 SQLite。
- **精细流探测与网络控制**：下载前可探测可用画质与编码流，或直接选择 Best / 4K / 1080p / 720p / 仅音频预设并由 FFmpeg 自动混流；内置单任务限速、HTTP / SOCKS 代理、本地浏览器 Cookies 读取与 `curl_cffi` TLS 指纹模拟。
- **极简原生打包**：不含 WebEngine 臃肿组件，内置 `build.py` 打包脚本一键产出 macOS `.app`、Windows `.exe` 与 Linux 独立包。

## 基本使用方法

### 1. 源码同步与启动桌面界面

确保本机已安装 **Python 3.11–3.14**、**uv** 与 **FFmpeg**（下载 YouTube 建议同时安装 **Deno**）：

```bash
git clone https://github.com/twn39/yt-dlp-qt-gui.git
cd yt-dlp-qt-gui

# 同步运行与开发依赖
uv sync

# 启动桌面 GUI
uv run yt-dlp-qt-gui
```

### 2. 日常下载流程

1. **添加链接**：粘贴或拖放视频网址（支持 YouTube、Bilibili、Vimeo、X 等上千个 `yt-dlp` 站点）。
2. **选择画质或预设**：先点击解析查看音视频轨道，或直接选用 `Best` / `4K` / `1080p` / `Audio-only` 预设。
3. **可选网络策略**：在设置中按需配置 HTTP / SOCKS 代理、单任务限速、浏览器 Cookies 或 `curl_cffi` 指纹模拟。
4. **队列执行与排障**：任务加入并发队列自动下载并经由 FFmpeg 混流；若单个任务报错，右键选择 **View Detailed Log** 可直接查看完整 `yt-dlp` 输出。

### 3. 打包独立桌面应用

```bash
# 生成当前平台的精简独立包（输出至 dist/）
uv run python build.py

# macOS 打包并直接安装到 /Applications
uv run python build.py --install
```

## 常见问题 · FAQ

### FFmpeg 和 Deno 是必须安装的吗？

FFmpeg 为必需依赖（需在系统 PATH 中），用于将音画分离的高清流自动混流封装为 MP4；下载 YouTube 时强烈建议同时安装 Deno（或其他支持的 JS 运行时），否则部分格式可能无法解析。

### 为什么选择 PySide6-Essentials 而不是 Electron 或完整 Qt？

仅依赖 PySide6-Essentials 可彻底剔除 Qt WebEngine 等数百 MB 冗余运行时，配合 PyInstaller 白名单裁剪与单架构瘦身，在 macOS / Windows / Linux 上均能获得轻量启动体积与原生 60fps 桌面响应。

## Links

- GitHub: https://github.com/twn39/yt-dlp-qt-gui
- Issues: https://github.com/twn39/yt-dlp-qt-gui/issues
- Releases: https://github.com/twn39/yt-dlp-qt-gui/releases
