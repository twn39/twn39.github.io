---
projectSlug: yt-dlp-qt-gui
lang: en
updatedDate: 2026-12-30
faqs:
  - q: Are FFmpeg and Deno required?
    a: FFmpeg is required in PATH whenever separated high-resolution video and audio tracks need to be muxed into MP4. Deno (or another supported JS runtime) is strongly recommended for YouTube format extraction.
  - q: Why use PySide6-Essentials instead of Electron or full Qt?
    a: Relying strictly on PySide6-Essentials avoids shipping Qt WebEngine and hundreds of megabytes of browser runtime bloat, producing slim PyInstaller native bundles with smooth 60fps UI responsiveness.
---

## Overview

`yt-dlp-qt-gui` is a lightweight cross-platform desktop downloader built on **PySide6-Essentials** and **yt-dlp**. It brings `yt-dlp`'s 1,000+ site coverage into a clean, responsive native GUI without requiring memorized CLI flags.

Key engineering highlights:

- **Non-blocking concurrent scheduler + SQLite persistence**: Dedicated background worker threads keep the Qt UI responsive at 60fps while managing parallel download slots, pause/resume, auto-retries, and SQLite task history.
- **Format inspection & network controls**: Inspect available streams before downloading or pick presets (Best, 4K, 1080p, 720p, Audio-only) with automatic FFmpeg MP4 muxing; includes per-task rate limits, HTTP/SOCKS proxies, browser cookies, and `curl_cffi` TLS impersonation.
- **Minimal native packaging**: Ships a curated `build.py` PyInstaller pipeline for macOS `.app`, Windows `.exe`, and Linux bundles without WebEngine overhead.

## Basic Usage

### 1. Sync & Launch from Source

Ensure **Python 3.11–3.14**, **uv**, and **FFmpeg** are installed in `PATH` (**Deno** recommended for YouTube):

```bash
git clone https://github.com/twn39/yt-dlp-qt-gui.git
cd yt-dlp-qt-gui

# Sync runtime & dev dependencies
uv sync

# Launch the desktop GUI
uv run yt-dlp-qt-gui
```

### 2. Everyday Download Workflow

1. **Add URL**: Paste or drag-and-drop a video URL from any `yt-dlp`-supported site (YouTube, Bilibili, Vimeo, X/Twitter, etc.).
2. **Pick quality or preset**: Probe exact audio/video streams or select `Best`, `4K`, `1080p`, or `Audio-only` presets.
3. **Configure network options (optional)**: Set HTTP/SOCKS proxy, per-task bandwidth caps, local browser cookies, or `curl_cffi` TLS impersonation in settings.
4. **Queue & troubleshoot**: Tasks execute concurrently and mux via FFmpeg; right-click any failed task and choose **View Detailed Log** to inspect the raw `yt-dlp` trace.

### 3. Build a Standalone Desktop Bundle

```bash
# Build a slim platform bundle into dist/
uv run python build.py

# macOS: build and install straight into /Applications
uv run python build.py --install
```
