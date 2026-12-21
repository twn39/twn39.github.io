# 现代极简字母 LOGO 编程化设计工作流、通用规范与交付手册

> 本文档提炼自 `bitsbyteslab`（`bitsbyteslab.com`）品牌重塑与原生 Swift（CoreGraphics / CoreText / ImageIO / CGPDFContext）资产生成全流程，可作为独立开发品牌、技术实验室及软件产品的通用视觉识别（Brand Identity）设计与工程交付 SOP。

---

## 1. 核心理念：代码即单一事实源（Code as Single Source of Truth）

传统设计交付常在 Figma、Illustrator、社交切图与前端组件之间产生版本漂移。编程化绘图工作流用可版本控制的原生代码统一管理几何常数、光学版本、色彩空间与多媒介输出：

- **几何同源**：PNG 高清图、纯矢量 SVG、前端内联 `<svg>` 与印刷级 CMYK 矢量 PDF 全部源自同一套 `64×64` 归一化数学坐标。
- **单色先行（Monochrome First）**：标志必须先在纯黑/纯白单色、16px 微缩与实体盲压凹下保持高辨识度，再叠加品牌强调色。
- **小批量迭代 + 视觉闭环 QA**：每完成一个阶段即实际渲染图像并逐像素审视，再推进下一批交付物。

---

## 2. 标准六阶段工作流程（End-to-End Workflow）

### Phase 1｜品牌策略与命名审计（Strategy & Naming Alignment）
在落笔绘制前，先清查所有品牌触点并收敛分裂：
1. **统一命名与域名**：消除域名、网站标题、社交账号、OG 分享卡与法律条款之间的拼写或后缀差异（如统一展示名、正式名与域名拼写）。
2. **明确品牌架构**：确定母品牌与旗下多产品/开源库的关系（推荐独立开发采用 **Endorsed 背书型架构**——子产品保留独立图标与个性，仅在着陆页/文档/卡片角标使用母品牌单色标背书）。
3. **收敛视觉 DNA**：提取站点的核心色彩（底色、文字色、唯一强调色）、字体风格与界面语言（如蓝图 1px 网格），避免凭空引入无关装饰或廉价渐变。

### Phase 2｜几何原型与「唯一结构记忆点」压测（Ownable Geometry）
对标顶级设计工作室（Pentagram、COLLINS、Vizura）及商标显著性原则（如 EUIPO Article 7(1)(b)）：
1. **避免平庸拼合**：纯基础几何拼出的字母在脱离颜色后极易“撞脸”，必须提炼**唯一结构签名（Ownable Code）**——例如融合双形底座 + 独立活跃位元、精准 45° 工程倒角或微浮偏移，且克制在**一处**核心特征，绝不堆砌碎屑。
2. **四维同屏横向对比**：为 3–4 个候选方案生成同屏压测展板，必须同时检验：
   - App Icon 容器表现（深/浅双色）
   - **纯黑白单色显著性**（黑底纯白 + 白底纯黑）
   - 水平组合 Lockup 协调度
   - 40px 圆形社媒裁切 & 24px / 16px Favicon 衰减表现
3. **锁定唯一母版几何**：确认最终胜出方案后再进入多媒介派生，禁止边改几何边铺量。

### Phase 3｜光学微调与双版本补偿（Optical Precision）
数学居中不等于视觉居中，高分辨率比例也不适合 16px 图标：
1. **质量偏置光学居中**：字母（尤其是左重右轻或左下融合的 `B`）按几何外框居中会显得偏左/偏下，需按视觉重心做微小偏移（例如 `bitsbyteslab` 方案 D 在 64×64 网格中校准 `+0.8 X, -0.5 Y`）。
2. **双光学版本（Optical Sizing）**：
   - **标准版（`≥32px`）**：用于 App 图标、横幅、锁版组合、展示板与印刷。
   - **微缩光学版（`≤24px` / Favicon / 导航栏）**：适度放大占空比并拓宽负空间通道（如由 `3.6×3.4` 拓宽至 `4.4×4.0`），确保 1x 屏幕标签页不糊化。
3. **零冗余矢量路径**：导出 SVG 时，半圆弧必须输出为单段 180° 圆弧指令（`A r r 0 0 1 ...`），杜绝零长度 `V`/`H` 直线导致的重合锚点。

### Phase 4｜跨媒介色彩与印前工程化（Color & Prepress Engineering）
屏幕 sRGB 与印刷 CMYK 色域存在物理鸿沟，需建立显性色彩映射：
- **屏幕态**：分别定义深/浅模式下的强调色与底色，不靠简单反相。
- **印刷态**：使用原生 `CGColorSpace.genericCMYK` 与 `CGPDFContext` 输出纯矢量 PDF；指定 Pantone 专色参考、受控富黑（总墨量 `< 300%`）与单版纯黑（`100% K`）。

### Phase 5｜多媒介派生与真实样机验证（Multi-Medium Rollout & Mockups）
切忌把同一张方图硬套所有平台，按媒介物理特性分别派生并合成真实场景样机检验：
- **Web & Apple 生态**：自适应/光学 Favicon、全出血 Apple Touch Icon、PWA 图标与 `site.webmanifest`、Open Graph 1200×630 分享卡。
- **社交媒体**：X（Twitter）圆形头像 + 防左下角头像遮挡横幅、小红书圆形头像 + 3:4 瀑布流高对比封面。
- **文档与实体**：A4 印刷规范矢量 PDF（附 1:1 实寸比例验证）、单工艺包装盒（哑光烫银/盲压凹）与 3mm 出血模切贴纸。

### Phase 6｜Visual QA 与全站代码闭环（Visual QA & Integration）
1. **逐图放大复检**：对每一张生成的 PNG 与高倍渲染的 PDF 单页做人工/视觉检查，排查溢出、阴影透传、基线错位与不居中问题。
2. **代码集成与遗留扫描**：同步替换前端 Logo 组件、`<head>` 图标矩阵、元数据、Schema.org、RSS、`llms.txt`，全局检索确认旧品牌名与旧域名零残留，并通过构建与类型检查。

---

## 3. 通用设计规范与参数标准

### 3.1 网格与几何规范
| 项目 | 通用标准 | `bitsbyteslab` 参考实现 |
| --- | --- | --- |
| 基准画布 | `64 × 64` 归一化瑞士网格 | `MonogramGeometry.gridSize = 64.0` |
| 安全留白（Clearspace） | 四周保留 `1x`（主干宽度）净空 | `1x = 9.2` 单位，严禁裁切入净空区 |
| 容器外框 | Apple 连续曲率超椭圆（Squircle，圆角比 `~22.5%`） | 三次贝塞尔平滑曲线，内描边 `0.45%` 宽度 |
| 最小数字尺寸 | Icon `16px` / 水平 Lockup 高度 `20px` | `≤28px` 自动切换 `micro` 光学几何 |
| 最小物理尺寸 | 实体印刷/烫印高度 `≥ 8.0 mm` | 8mm 时 L 形阴文通道 `0.43 mm > 0.4 mm` 工艺下限 |

### 3.2 数字与社交媒体画布规范
| 媒介 / 用途 | 标准尺寸 | 核心避坑规范 |
| --- | --- | --- |
| **Favicon** | `64×64` 矢量 SVG | 采用微缩光学版（加宽负空间），杜绝细线 |
| **Apple Touch Icon** | `180×180` PNG | **必须全出血直角方图**（禁止自带透明圆角，由 iOS 自动裁切 Squircle，防黑边） |
| **PWA Manifest Icons** | `192×192` / `512×512` PNG | 配套 `site.webmanifest` 与深浅双态 `<meta name="theme-color">` |
| **Open Graph 分享卡** | `1200×630` PNG | 含品牌 Lockup、核心定位、规范域名；禁止残留测试或旧域名 |
| **通用圆形社媒头像（X / 小红书）** | `800×800` PNG（1:1 全出血） | **去掉任何圆角外描边**；主体外接对角占圆半径 **`72%–78%`**，须经 40px 与 26px 缩略检验 |
| **X (Twitter) 横幅** | `1500×500` PNG（3:1） | 核心文字与 Lockup 严格避开左下角头像圆遮挡区（建议主内容区左起 `x ≥ 420`） |
| **小红书封面模板** | `1080×1440` PNG（3:4） | 底部预留 `~180–220px` 避让标题与互动栏；中下部须有平衡信息锚点避免上重下轻 |

### 3.3 印刷、PDF 与实体包装红线
| 维度 | 强制规范 | 原因 |
| --- | --- | --- |
| **色彩映射** | 同时给出 `sRGB HEX`、`Pantone Coated`、`ISO Coated v2 CMYK` | 防止高饱和蓝/绿直接转四色后发灰偏紫 |
| **总墨量上限** | CMYK 四色叠印总量 **`≤ 300%`**（推荐富黑 `≤ 290%`） | 符合 ISO Coated v2 标准，防止油墨难干蹭脏 |
| **正文用黑** | 所有小号正文与细线**严禁使用四色富黑**，必须用纯 **`100% K`** | 防止胶印机 0.1mm 套印偏差导致小字出彩边发虚 |
| **特种工艺** | 烫金/烫银、盲压凹、局部 UV、刀模线（`CutContour`）独立专色版 + **Overprint（叠印）** | 规避套印露白晕；包装优先单色单工艺以消除双色套印错位 |
| **出血与裁切** | 包装/名片四周出血 **`3.0 mm`**，文字距成品边 **`≥ 2.0 mm`** | 保证模切公差内不切字、不露白边 |

### 3.4 编程绘图（Swift CoreGraphics）工程避坑清单
1. **防止外投影透传**：绘制带投影的图标卡片时，必须先单独绘制背板投影并 `restoreGState()`，再绘制前景图标；否则阴影会继承并污染内部扁平图形。
2. **严禁硬编码文字居中/右对齐偏移**：凡需居中或右对齐的文字，一律通过 `CTLineGetTypographicBounds` 实时测宽计算坐标，避免跨字重/字距变化引发溢出外框。
3. **Lockup 必须使用紧密裁切图形**：水平组合标志禁止直接套用 `64×64` 带留白画布，应通过 `drawTightMonogram` 裁切到图形真实外框，与字标 `cap-height` / 基线严格对齐。
4. **核心几何集中维护**：最终交付后建议将共享几何参数收口或保持同步清单，修改任何半径/偏移时同步全链路重生成。

---

## 4. 标准交付物矩阵（Deliverables）

完整品牌系统交付应覆盖 **源码、母版、线上生产、社媒、印前矢量与样机验收** 六个层级：

```text
scripts/
├── generate-logo.swift          # 主标志、展示板、Web/Apple 图标矩阵与 OG 卡生成器
├── generate-social-kit.swift    # X 与小红书专用头像、横幅与 3:4 封面生成器
├── generate-print-pdf.swift     # 原生 CMYK / 100% K 纯矢量 PDF 与 A4 印前规范生成器
└── generate-mockups.swift       # 多媒介真实资产合成样机展板生成器

assets/
├── logo/
│   ├── logo-showcase.png        # 2400×1520 六联品牌规范展示板
│   ├── logo-icon-dark-1024.png  # 深色主图标 1024px 母版
│   ├── logo-icon-light-1024.png # 浅色主图标 1024px 母版
│   ├── logo-mark-dark-1024.png  # 透明背景深色图形母版
│   ├── logo-mark-light-1024.png # 透明背景浅色图形母版
│   ├── logo-icon-dark.svg       # 深色徽章纯矢量 SVG
│   ├── logo-icon-light.svg      # 浅色徽章纯矢量 SVG
│   ├── logo-mark.svg            # 单纯图形 SVG（currentColor 自适应）
│   ├── logo-lockup-dark.svg     # 深色水平组合 Lockup SVG
│   └── logo-lockup-light.svg    # 浅色水平组合 Lockup SVG
├── social/
│   ├── avatar-circle-800.png           # 800×800 通用圆形裁切安全区头像
│   ├── x-banner-1500x500.png           # 1500×500 X 主页防遮挡横幅
│   └── xiaohongshu-cover-1080x1440.png # 1080×1440 小红书 3:4 技术封面
├── print/
│   ├── bitsbyteslab-brand-print-spec.pdf     # A4 印刷规范与 1:1 实寸比例单页
│   ├── bitsbyteslab-logo-cmyk-vector.pdf     # CMYK 双色纯矢量母版 PDF
│   └── bitsbyteslab-logo-mono-100k-vector.pdf # 100% K 单版工艺纯矢量 PDF
└── mockups/
    └── multi-medium-showcase.png # 2400×1560 X / 小红书 / PDF / 包装名片四联样机

public/                          # 站点线上生产资产
├── favicon.svg                  # 微缩光学补偿版 Favicon
├── apple-touch-icon.png         # 180×180 全出血 iOS 主屏图标
├── icon-192.png / icon-512.png  # PWA 图标矩阵
├── site.webmanifest             # Web App Manifest
└── og-default.png               # 1200×630 Open Graph 社交分享卡
```

### 一键全量重生成命令
```bash
swift scripts/generate-logo.swift \
  && swift scripts/generate-social-kit.swift \
  && swift scripts/generate-print-pdf.swift \
  && swift scripts/generate-mockups.swift
```

---

## 5. 上线前 Visual QA 检查清单（Pre-Ship Checklist）

- [ ] **单色测试**：纯黑与纯白单色下图形结构仍具有一眼可辨的唯一记忆点。
- [ ] **光学重心**：在 Squircle 与圆形遮罩中视觉重心居中，无偏左/偏下坠感。
- [ ] **16px 清晰度**：浏览器标签页与 24px 导航栏中负空间通道清晰不粘连。
- [ ] **SVG 路径洁净**：无零长度线段、无多余 `<g>` 嵌套、半圆为单段 180° 弧。
- [ ] **Lockup 对齐**：图形与字标基线/Cap-height 协调，多行文字严守同一左轴。
- [ ] **社媒裁切安全**：圆形头像无外描边残弧，40px 列表可辨，X 横幅左下区零遮挡。
- [ ] **PDF 印前合规**：放大渲染检查无文字溢框，正文为纯 `100% K`，富黑总量 `< 300%`。
- [ ] **物理尺度可行**：8mm 实寸标尺基线对齐，阴文宽度满足 `≥ 0.4 mm` 烫印/压凹下限。
- [ ] **命名与域名零残留**：全仓检索旧品牌名与旧域名返回 0 命中（含 OG 图与 `<head>`）。
- [ ] **工程构建通过**：`pnpm exec astro build && pnpm exec tsc --noEmit` 零报错。
