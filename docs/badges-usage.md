# 项目与品牌徽章使用文档（`bitsbyteslab`）

本文档说明托管在 `https://bitsbyteslab.com/badges/` 的所有品牌与项目 SVG 徽章清单、在 **GitHub** 与 **Hugging Face** README 中的暗/亮自适应接入代码，以及新增项目徽章的生成与发布流程。

---

## 1. 徽章资产总览

所有徽章由 [scripts/generate-badges.swift](../scripts/generate-badges.swift) 统一生成至 `public/badges/`，构建后发布在 `https://bitsbyteslab.com/badges/<name>.svg`。

### 1.1 `bitsbyteslab` 品牌与主页徽章

| 徽章类型 | 暗色版（Dark） | 浅色版（Light） | 尺寸 | 推荐跳转链接 | 适用位置 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 紧凑品牌徽章 | `brand-dark.svg` | `brand-light.svg` | `116×28` | `https://bitsbyteslab.com` | 顶部徽章行、文档页眉 |
| 归属背书徽章 | `by-dark.svg` | `by-light.svg` | `190×28` | `https://bitsbyteslab.com` | 开源/闭源子项目 README 顶部 |
| 主页直达徽章 | `homepage-dark.svg` | `homepage-light.svg` | `243×28` | `https://bitsbyteslab.com` | GitHub / HF 主页与项目顶部 |
| 宽版品牌卡片 | `card-dark.svg` | `card-light.svg` | `448×68` | `https://bitsbyteslab.com` | README 顶部/底部独立展示位 |

### 1.2 产品下载徽章（App Store）

| 产品 | 徽章类型 | 暗色版（Dark） | 浅色版（Light） | 尺寸 | 推荐跳转链接 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| PhotoCleaner | 行内下载徽章 | `photocleaner-dark.svg` | `photocleaner-light.svg` | `256×28` | `https://apps.apple.com/app/id6849510458` |
| PhotoCleaner | 宽版下载卡片 | `photocleaner-card-dark.svg` | `photocleaner-card-light.svg` | `448×68` | `https://apps.apple.com/app/id6849510458` |
| Espresso | 行内下载徽章 | `espresso-dark.svg` | `espresso-light.svg` | `229×28` | `https://apps.apple.com/app/id6802915035` |
| Espresso | 宽版下载卡片 | `espresso-card-dark.svg` | `espresso-card-light.svg` | `448×68` | `https://apps.apple.com/app/id6802915035` |

---

## 2. GitHub README 接入代码

GitHub 的暗/亮模式由站点设置控制，推荐使用原生 `<picture>` + `prefers-color-scheme` 写法，使徽章随读者当前的 GitHub 主题自动切换。

### 2.1 PhotoCleaner 项目顶部（App Store 下载 + 品牌背书）

```html
<p>
  <a href="https://apps.apple.com/app/id6849510458">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/photocleaner-dark.svg" />
      <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/photocleaner-light.svg" />
      <img alt="Download PhotoCleaner for iOS on the App Store" src="https://bitsbyteslab.com/badges/photocleaner-dark.svg" height="28" />
    </picture>
  </a>
  <a href="https://bitsbyteslab.com">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/by-dark.svg" />
      <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/by-light.svg" />
      <img alt="Built by bitsbyteslab" src="https://bitsbyteslab.com/badges/by-dark.svg" height="28" />
    </picture>
  </a>
</p>
```

### 2.2 PhotoCleaner 宽版卡片（文末或独立展示位）

```html
<a href="https://apps.apple.com/app/id6849510458">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/photocleaner-card-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/photocleaner-card-light.svg" />
    <img alt="Download PhotoCleaner for iOS on the App Store — by bitsbyteslab" src="https://bitsbyteslab.com/badges/photocleaner-card-dark.svg" width="448" />
  </picture>
</a>
```

### 2.3 Espresso 项目顶部与宽版卡片（App Store 下载 + 品牌背书）

```html
<!-- 行内组合 -->
<p>
  <a href="https://apps.apple.com/app/id6802915035">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/espresso-dark.svg" />
      <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/espresso-light.svg" />
      <img alt="Download Espresso for iOS on the App Store" src="https://bitsbyteslab.com/badges/espresso-dark.svg" height="28" />
    </picture>
  </a>
  <a href="https://bitsbyteslab.com">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/by-dark.svg" />
      <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/by-light.svg" />
      <img alt="Built by bitsbyteslab" src="https://bitsbyteslab.com/badges/by-dark.svg" height="28" />
    </picture>
  </a>
</p>

<!-- 宽版卡片 -->
<a href="https://apps.apple.com/app/id6802915035">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/espresso-card-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/espresso-card-light.svg" />
    <img alt="Download Espresso for iOS on the App Store — by bitsbyteslab" src="https://bitsbyteslab.com/badges/espresso-card-dark.svg" width="448" />
  </picture>
</a>
```

### 2.4 通用开源仓库顶部（`bitsbyteslab` 主页 + 品牌归属）

```html
<p>
  <a href="https://bitsbyteslab.com">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/homepage-dark.svg" />
      <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/homepage-light.svg" />
      <img alt="bitsbyteslab.com Homepage" src="https://bitsbyteslab.com/badges/homepage-dark.svg" height="28" />
    </picture>
  </a>
  <a href="https://bitsbyteslab.com">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/by-dark.svg" />
      <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/by-light.svg" />
      <img alt="Built by bitsbyteslab" src="https://bitsbyteslab.com/badges/by-dark.svg" height="28" />
    </picture>
  </a>
</p>
```

### 2.5 `bitsbyteslab` 宽版品牌卡片（个人 Profile / 仓库页脚）

```html
<a href="https://bitsbyteslab.com">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://bitsbyteslab.com/badges/card-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="https://bitsbyteslab.com/badges/card-light.svg" />
    <img alt="bitsbyteslab — bitsbyteslab.com · Indie Dev & Open Source" src="https://bitsbyteslab.com/badges/card-dark.svg" width="448" />
  </picture>
</a>
```

---

## 3. Hugging Face 项目页接入代码

Hugging Face Model / Dataset / Space Card 支持对外链托管图片使用 Tailwind 的 `dark:` 工具类进行原生深/浅色切换。

### 3.1 行内组合（推荐 · 自动跟随 HF 深/浅色主题）

```html
<p>
  <a href="https://apps.apple.com/app/id6849510458">
    <img class="hidden dark:inline-block" src="https://bitsbyteslab.com/badges/photocleaner-dark.svg" alt="Download PhotoCleaner for iOS on the App Store" height="28" />
    <img class="inline-block dark:hidden" src="https://bitsbyteslab.com/badges/photocleaner-light.svg" alt="Download PhotoCleaner for iOS on the App Store" height="28" />
  </a>
  <a href="https://bitsbyteslab.com">
    <img class="hidden dark:inline-block" src="https://bitsbyteslab.com/badges/by-dark.svg" alt="Built by bitsbyteslab" height="28" />
    <img class="inline-block dark:hidden" src="https://bitsbyteslab.com/badges/by-light.svg" alt="Built by bitsbyteslab" height="28" />
  </a>
</p>
```

### 3.2 宽版卡片（自动跟随 HF 深/浅色主题）

```html
<a href="https://apps.apple.com/app/id6849510458">
  <img class="hidden dark:block" src="https://bitsbyteslab.com/badges/photocleaner-card-dark.svg" alt="Download PhotoCleaner for iOS on the App Store — by bitsbyteslab" width="448" />
  <img class="block dark:hidden" src="https://bitsbyteslab.com/badges/photocleaner-card-light.svg" alt="Download PhotoCleaner for iOS on the App Store — by bitsbyteslab" width="448" />
</a>
```

### 3.3 纯 Markdown 兜底写法（不支持 HTML class 时）

```markdown
[![Download PhotoCleaner for iOS on the App Store](https://bitsbyteslab.com/badges/photocleaner-dark.svg)](https://apps.apple.com/app/id6849510458)
[![Built by bitsbyteslab](https://bitsbyteslab.com/badges/by-dark.svg)](https://bitsbyteslab.com)
```

---

## 4. 设计与工程约束

1. **克制与 SEO 导向**：
   - 保持低噪音的工程蓝图风格，不在徽章内叠加 QR 码或促销标语，避免在开发者社区引发营销反感。
   - 始终为 `<img>` 填写准确的英文 `alt` 描述（如 `Download PhotoCleaner for iOS on the App Store`），并搭配 `built by bitsbyteslab` 指向 `https://bitsbyteslab.com`，自然沉淀品牌与产品外链权重。
2. **跨操作系统零漂移**：
   - 所有徽章文字均在生成阶段通过 Swift CoreText（`CTFontCreatePathForGlyph`）转为纯矢量 `<path>`，不依赖目标设备的系统字体，在 macOS / Windows / Linux 下的宽度、基线和按钮居中完全一致。
   - 保留 SVG `<title>` 与 `role="img"` / `aria-label` 确保无障碍与机器可读性，且不含 `<script>`、`<foreignObject>` 或外链 `@import`，完全兼容 GitHub 与 Hugging Face 的 SVG 净化器。
3. **GitHub Camo 缓存刷新**：
   - GitHub 会通过 `camo.githubusercontent.com` 代理并长期缓存外链图片。如果更新了同名 SVG 视觉但页面未刷新，可在 README 的 `srcset`/`src` URL 末尾追加轻量版本号（例如 `?v=2`）强制刷新。
4. **App Store 商标合规**：
   - 自定义蓝图风格徽章不使用或改绘 Apple 官方标志及官方 App Store 徽章图案；若需在页面中使用 Apple 官方“Download on the App Store”徽章，应直接使用 [Apple Marketing Resources](https://developer.apple.com/app-store/marketing/guidelines/) 提供的原始文件，不做改色或修改边框。

---

## 5. 新增或更新项目徽章流程

所有徽章以代码作为唯一真相源（Single Source of Truth），维护入口为 [scripts/generate-badges.swift](../scripts/generate-badges.swift)。

1. **添加生成函数**：
   - 复用 `BadgeTheme`、`outlineRun` / `outlineRuns`、`measureRun`、`arrowPath` 保持与现有 `bitsbyteslab` 系列一致的高度（行内 `28px`、宽卡 `448×68`）、圆角（行内 `rx=6`、宽卡 `rx=10`）和边框对比度。
   - 为应用图标补充主题感知的 `0.7px` 内描边（暗色 `#FFFFFF` 20% / 亮色 `#0F172A` 9%），避免小尺寸图标边缘发虚。
   - 在 `main()` 中同时输出 `<slug>-dark.svg`、`<slug>-light.svg`（及按需 `<slug>-card-{dark,light}.svg`）到 `public/badges/`。
2. **重新生成并视觉验收**：
   ```bash
   swift scripts/generate-badges.swift
   ```
   在 `#0D1117`（GitHub 暗色）与 `#FFFFFF`（GitHub 浅色）背景下以 `2×` 缩放检查文字对齐、按钮居中与边缘清晰度。
3. **构建校验与发布上线**：
   ```bash
   pnpm exec astro build && pnpm exec tsc --noEmit
   pnpm run deploy:local
   ```
   发布完成后，新徽章会立即通过 `https://bitsbyteslab.com/badges/<slug>-{dark,light}.svg` 对外提供访问。
