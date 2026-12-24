---
title: "端侧会议转写管线演进：Apple Silicon 上 MOSS-Transcribe 与 Nemotron-3 的选型、调优与说话人漂移根治"
description: "在 Apple M1 Pro 上基于 18 分钟真实双轨会议录音，对比 PyannoteCommunity1 与 Nemotron-3-Diarization、Fun-ASR-Nano 与 MOSS-Transcribe-Diarize-CoreML 的实测表现，复盘 Core ML 异构调度、Qwen3 尾段 prefill 优化及 AOSC 说话人漂移的根因与修复。"
lang: "zh"
translationSlug: "on-device-meeting-asr-diarization-coreml"
pubDate: 2026-12-24
tags: ["Core ML", "ASR", "Speaker Diarization", "Swift", "Apple Silicon", "Audio"]
readingTime: 13
featured: true
faqs:
  - q: "为什么 18 分钟会议在 60 秒分块跑 Nemotron-3 时会从 3 位说话人漂移成 4 位？"
    a: "NVIDIA Streaming Sortformer 每个推理块都依赖 right_context = 4 帧前瞻上下文，仅整段结束时才允许以 is_last_audio_chunk = true（rc = 0）清算尾帧。60 秒分块对应 750 帧（5 × 128 + 110），每块尾部都会触发一次无前瞻强制冲刷并切断 STFT 连续性，叠加长独白后挤占 AOSC 缓存，导致 S02 在第 14 分钟漂移出 S04。流式路径改用 pendingPCM 跨块续接尾帧，离线路径在分窗 ASR 后对完整音轨跑一次连续归属（4.16 s），即可稳定收敛为精准 3 人。"
  - q: "为什么 MOSS 的 Whisper-Medium 编码器在 macOS 上选 .cpuAndGPU，而在 iOS 上必须切回 .cpuAndNeuralEngine？"
    a: "实测在 Apple M1 Pro 上，enc_p1 与 enc_p2 跑在 ANE 上首次编译耗时 208.8 s 且单次 30 秒编码需 640 ms；切到 .cpuAndGPU（Metal）后加载骤降至 2.71 s，编码缩短至 494.3 ms（快 23%）。但依据 Apple DTS #801229，iOS 应用切后台或锁屏后提交 Metal 计算会直接触发系统终止，因此通过 #if os(macOS) 条件编译在 macOS 走 GPU、iOS 走 ANE。"
  - q: "Nemotron-3-Diarization 替代 PyannoteCommunity1 后，整场会议的转写总耗时能快多少？"
    a: "18 分钟会议的说话人分离本身从 9.42 s（60 秒分块）/ 11.07 s（整段）降至 3.97 s（271.1× 实时），单模块提速 2.37× 至 2.79×，且原生输出 10 ms 重叠语音并消除分块前的 7 簇过分裂。受阿姆达尔定律约束，端到端耗时大头仍在自回归 LLM 解码（约占 85% 以上），因此换掉分离引擎的核心收益是架构去冗余与说话人归属稳定性，而非整链路数倍提速。"
  - q: "Core ML 的 ANE 编译缓存为什么会在脚本测试时反复失效，如何避免误判冷启动时间？"
    a: "macOS E5RT 会按调用进程的可执行文件路径与 Bundle ID 隔离 ANE 编译缓存。使用 uv run 等临时虚拟环境工具时，每次命令都会生成不同路径的可执行文件，导致缓存全部未命中（复测出现 279.82 s 二次编译）。在固定可执行路径或应用 Bundle ID 下复测，moss_llm_qwen3 的 decode 加载可从 24.74 s 降至 0.47 s，lm_head 从 3.54 s 降至 0.23 s。"
---

> **实测环境**：Apple M1 Pro、macOS 26.6.2（25G83）、Xcode 27.2、Swift 6.4.2（严格并发模式）  
> **基准样本**：18 分钟真实会议双轨录音（`1077.49 s`，`16 kHz` PCM 存档，左轨为现场远场拾音含 3 位真实发言人、中英混说、多人叠声与 2 分钟长独白；右轨为纯静音对照）  
> **核心问题**：在 100% 离线、macOS 与 iOS 共享 Core 的约束下，如何选型并调优 VAD + ASR + Speaker Diarization 端侧模型，消除跨语种幻觉、复读死循环与长会议说话人漂移？

## 核心结论（TL;DR）

在 Apple M1 Pro 上基于 18 分钟真实会议录音做同口径对比后，我们将离线语音栈从 `PyannoteCommunity1 + Fun-ASR-Nano` 替换为 **`FireRedVAD + MOSS-Transcribe-Diarize-CoreML + Nemotron-3-Diarization-CoreML`**。说话人分离耗时从 **9.42 s 降至 3.97 s（271.1× 实时）**，并消除了旧分块路径的 7 簇过分裂。通过平台条件编译调度 Whisper-Medium 编码器（macOS `.cpuAndGPU`、iOS `.cpuAndNeuralEngine`）与 Qwen3 `< 64` 尾段 `prefill(64)` 合并，65 秒密集对话提速 **25%**。针对 Streaming Sortformer 非末尾分块 `rc = 0` 提前冲刷引发的 3→4 人漂移，引入流式 `pendingPCM` 前瞻续接与离线整轨连续归属（**4.16 s**）后，18 分钟全量转写稳定产出 **230 段对话、精准 3 位说话人、0 条复读死循环、0 处时间倒挂**（总耗时 **366.19 s**，RTF **0.340**）。

---

## 1. 端侧会议转写的硬约束与旧栈瓶颈

会议记录应用若要求完全离线运行，就不能直接套用云端 ASR 的流水线假设。我们在系统立项时划定了四条不可妥协的工程边界：

1. **零外发与无损留存**：音频采集直接落盘双轨 `.caf`（左轨本地麦克风、右轨系统会议音频），支持录中静默归档、会后离线高精度转写。
2. **双轨物理隔离**：线上参会人与现场会议室分属左右声道，说话人分离与归属按轨独立状态机推进，避免远端扬声器串音污染现场说话人槽位。
3. **跨平台单核共享**：核心推理与 DSP 代码收拢在 `nonisolated` 的 Swift Package（`MeetScribeCore`）中，服务 macOS 与 iOS 双端，需兼顾桌面端长时间后台计算与移动端 Jetsam 内存红线。
4. **可接受的本地体积与吞吐**：全套本地模型体积控制在 1.1 GB 左右，离线转写需稳定达到 `RTF < 0.35`（18 分钟会议约 6 分钟完成）。

初代离线管线采用 `FireRedVAD`（4.7 MB）+ `PyannoteCommunity1`（21 MB）+ `Fun-ASR-Nano`（900 MB）。跑通单测很容易，但把一段 18 分钟、3 位真实发言人的远场会议录音灌进去后，四类短板集中暴露：

- **分块声纹过分裂**：60 秒分块跑 `PyanNet + WeSpeaker + PLDA/VBx` 再经跨窗贪心匹配时，3 位真实发言人在后合并前被拆出 **7 个簇**（含短片段幽灵簇），且在 141 句真实文本中出现 **19 句归属错误**（与整段无分块上限的一致率仅 `86.5%`）。
- **跨语种幻觉与叠声吞字**：遇到远场弱信号或多人插话时，`Fun-ASR-Nano` 频繁输出与上下文无关的日语或粤语幻觉文本，英文专业缩写常被拆散误识为中文谐音，多人同时发言时只会保留其中一句。
- **贪心解码复读死循环**：长窗口中遇到停顿或背景底噪时，自回归解码器偶发连续重复同一短语直到触顶 `maxNewTokens`，生成数百字的垃圾段。
- **离线长音频无防丢与休眠保护**：整场转写结束前不写盘，且 macOS 未持有系统活动断言，1 至 2 小时的会议中途合屏或 App 退出即前功尽弃。

---

## 2. 说话人分离选型：PyannoteCommunity1 vs Nemotron-3-Diarization

旧版分离管线由 `PyanNet` 局部帧分类、`WeSpeaker`（ResNet34）256 维声纹提取、`PLDA/VBx` 局部聚类以及跨窗 `SpeakerClusterRegistry` 四段串联而成。任何一段在 60 秒边界上出现短发言或重叠语音，误差都会向下游放大。

候选替代方案是 [`Nemotron-3-Diarization-CoreML`](https://huggingface.co/bitsbyteslab/Nemotron-3-Diarization-CoreML)（`w8a16` 量化，OpenMDW-1.1 协议）。它基于 NVIDIA Streaming Sortformer，将声学前端（128-bin Slaney Log-Mel + 8× FeatureStacking）与单一 Transformer 骨干结合，利用 **AOSC（Arrival-Order Speaker Cache，264 帧）+ FIFO（40 帧）** 机制在全长流式推理中直接维护按出场顺序排列的全局说话人槽位，原生输出 10 ms 粒度的多说话人独立激活概率，不再需要额外的声纹提取器和 VBx 聚类器。

我们在同一台 Apple M1 Pro 上，用同一段 18 分钟双轨会议音频（`1077.49 s`）对三种路径做同口径 Swift 端到端实测：

| 评测维度 | `Pyannote` 60 s 分块 + Registry | `Pyannote` 整段单次（上限参考） | `Nemotron-3-Diarization`（`w8a16` ANE） |
| :--- | ---: | ---: | ---: |
| **18 分钟分离耗时** | `9.42 s`（`114.4×`） | `11.07 s`（`97.3×`） | **`3.97 s`（`271.1×`，快 `2.37×–2.79×`）** |
| **模型加载（首次 / 热加载）** | `0.09 s` / `0.09 s` | `0.09 s` / `0.09 s` | `19.82 s`（首次 ANE 编译）/ **`0.067 s`** |
| **单次 ANE 推理延迟** | — | — | `35.1 ms / 10.24 s chunk`（`106/106` 零拷贝） |
| **加载后 `phys_footprint` 增量** | `+16.3 MB` | `+16.3 MB` | **`+17.4 MB`** |
| **模型磁盘体积** | `21 MB` | `21 MB` | `104.2 MB`（`+83.2 MB`） |
| **真实 3 人收敛结果** | 合并前分裂为 **7 人**，后合并为 3 人 | 3 人（3 句漏判为 `NONE`） | **原生直接 3 人**（`N04–N08` 为 `0.00 s`，零 `NONE`） |
| **右声道 18 分钟静音轨误报** | `0.00 s` | `0.00 s` | **`0.00 s`（0.00%）** |
| **重叠语音（Overlap）检出** | 无（单人互斥输出） | 无（单人互斥输出） | **原生 10 ms 多人概率（检出 `23.6 s` 重叠）** |

在 10 ms 帧网格上进一步做对齐检验：`Nemotron-3` 与**整段无分块 `Pyannote`** 的有声帧说话人一致率达到 **`96.67%`**（57,137 / 59,107 帧，VAD IoU `89.5%`），141 句真实文本的归属一致率为 **`91.5%`**（129 / 141 句），直接修正了旧版 60 秒分块 `Pyannote` 产生的全部 19 处跨窗错归。在推理入口加入 `vDSP_maxmgv` 峰值门限（`peak > 1e-5`）做数字静音短路后，双轨录音中未使用的纯静音声道单块仅耗 `0.21 ms`，完全不占用 ANE。

这项选型也有清晰的 Trade-off，必须提前写明边界：

- **说话人上限**：`Nemotron-3` 单轨最多支持 **8 位说话人**；配合双轨物理隔离（现场 L 轨 + 线上 R 轨）可扩展到 **16 人**，足以覆盖绝大多数日常会议，但无法应对数十人同麦的大会场。
- **无显式跨会议声纹向量**：AOSC 缓存按当前会话的出场顺序动态编码，不像 WeSpeaker 那样产出固定的 256 维声纹 embedding。如果业务后续强依赖“下次开会自动认出固定成员”，就需要额外保留轻量级声纹提取器。

在架构净收益上，这一替换让我们直接删除了 `PyannoteDiarizer.swift`（541 行）与 `PyannoteVBxClusterer.swift`（730 行），并以一份 100% 驻留 ANE 的单模型取代了四段式统计管线。

---

## 3. ASR 选型：Fun-ASR-Nano vs MOSS-Transcribe-Diarize-CoreML

解决说话人分离后，整条管线的质量瓶颈和耗时大头（85% 以上）全部落在 ASR 引擎上。`Fun-ASR-Nano`（900 MB）虽然体积可控，但它是单通道纯文本 ASR，缺少段级时间戳和叠声拆句能力，且在远场中英混说场景下幻觉率偏高。

我们随后评估了 [`MOSS-Transcribe-Diarize-CoreML`](https://huggingface.co/BitesBytesLab/MOSS-Transcribe-Diarize-CoreML)（`989 MB`，Apache-2.0 协议）。它由两段式 Whisper-Medium 24 层音频编码器（`moss_whisper_enc_p1.mlmodelc`、`moss_whisper_enc_p2.mlmodelc`，固定输出 375 帧 × 1024 维特征）和 `Qwen3-0.6B` 多函数 ANE 解码器（`moss_llm_qwen3.mlmodelc` + 10-Split LUT8 `moss_lm_head.mlmodelc` + `embed_tokens_q8.safetensors`）组成。

MOSS 与传统 Whisper/Fun-ASR 最关键的机制差异在于**时间锚点 Prompt 与结构化联合输出**：

1. **5 秒数字时间锚点**：`MossPromptBuilder` 在音频 token 序列（`AUDIO_TOKEN_ID = 151671`，375 帧对应 30 秒）中每隔 `62` 个音频 token（约 5 秒）插入纯数字字符 token（`'0'..'9'` 映射至 Qwen3 token ID `15..24`），显式给 LLM 提供时间标尺。
2. **叠声友好的结构化输出**：解码器直接输出 `[start][Sxx]text[end]` 格式，同一时间区间内允许连续输出多位说话人的完整句子，再由 `MossOutputParser` 解析为带起止时间戳的 `MossUtterance`。需要明确的是，MOSS 的 `[Sxx]` 仅在单个 30 秒窗口内有效，跨窗后编号会重新分配；因此在生产管线中，MOSS 只承担高精度转写、段级时间戳与叠声拆句，跨窗全局说话人 ID 统一交由 `Nemotron-3` 归属。

在替换代码之前，我们在 18 分钟会议中挑出最具破坏力的 8 个窗口（总计 235 秒，覆盖远场弱音、密集插话、中英缩写混说与长时间停顿）做独立脚本 A/B 对照：

| 错误类型 | `Fun-ASR-Nano` 实测表现 | `MOSS-Transcribe-Diarize` 实测表现 |
| :--- | :--- | :--- |
| **弱音跨语种幻觉** | 多处凭空输出日语片假名/汉字地名与粤语口语词 | 幻觉清零，弱信号段保持静音或准确还原中文原话 |
| **远场同音词误识** | 常见把普通话短语误识为孤立英文词或无意义词组 | 结合上下文准确还原口语原意 |
| **英文技术缩写** | 频繁将 2–4 字母英文缩写拆散或谐音成中文 | 连续英文技术缩写与中英混说词汇稳定保留 |
| **多人叠声插话** | 仅输出主发言人单句，丢失插话内容 | 按 `[start][Sxx]...[end]` 拆分为两条独立重叠句子 |

决定接入后，必须在 Swift 侧零依赖复现 Whisper 80-Mel 前端（`sr = 16 kHz`、`n_fft = 400`、`hop = 160`、`n_mels = 80`、30 秒 = `3000` 帧、200 采样点反射填充、周期 Hann 窗、Slaney Mel 滤波组、`log10` 钳位 `[max - 8, max]` 与 `(x + 4) / 4` 归一化）。我们基于 `Accelerate` 的 `vDSP_mmul` 实现了 `WhisperLogMelExtractor`，并与 HuggingFace 官方 `WhisperFeatureExtractor` 在同一段波形上逐元素比对：

- Slaney Mel 滤波矩阵最大绝对误差：**`1.25e-16`**（双精度机器 epsilon 量级）
- 完整 80 × 3000 Log-Mel 特征张量最大绝对误差：**`6.11e-08`**（单精度浮点舍入上限）

前端数值对齐过关后，再把编码器与 Qwen3 解码器合入 Swift 管线，就能排除一切特征漂移干扰，专注解决 Core ML 运行期瓶颈。

---

## 4. Core ML 端侧深度调优：四个反直觉工程发现

把 Python 验证脚本直接翻译成 Swift 上线，踩到的最大性能坑往往不在算法本身，而在 Core ML 编译器、计算单元路由与操作系统生命周期规则。以下是本轮调优中经实测坐实的四个关键结论。

### 4.1 Whisper-Medium 编码器异构调度：macOS 选 GPU，iOS 切回 ANE

直觉上，Core ML 模型应该尽量塞进 ANE（`.cpuAndNeuralEngine` 或 `.all`）。但对 MOSS 的 24 层 Whisper-Medium 编码器（`enc_p1` + `enc_p2`）实测后，数据直接推翻了这个直觉：

| 组件 | 计算单元 | 首次加载（冷编译） | 热加载（缓存命中） | 单窗 30 s 推理耗时 |
| :--- | :--- | ---: | ---: | ---: |
| `moss_whisper_enc_p1 + p2` | `.cpuAndNeuralEngine` | `208.8 s` | — | `640.0 ms` |
| **`moss_whisper_enc_p1 + p2`** | **`.cpuAndGPU`（macOS）** | **`2.71 s`**（`1.17 s + 1.54 s`） | **免 ANE 编译** | **`494.3 ms`（快 23%）** |
| `moss_llm_qwen3`（`decode`） | `.cpuAndNeuralEngine` | `24.74 s`（整包 ~65 s） | **`0.47 s`**（快 52×） | ANE 驻留 |
| `moss_lm_head`（10-Split LUT8） | `.cpuAndNeuralEngine` | `3.54 s` | **`0.23 s`** | ANE 驻留 |

在 macOS 上把 Whisper 编码器切到 `.cpuAndGPU`（Metal）是双赢：首次启动彻底避开 3 分半钟的 ANE 编译卡顿，同时 30 秒音频编码还比 ANE 快 23%。但这里藏着一个移动端红线：根据 **Apple DTS #801229**，iOS 不允许应用在切入后台或锁屏后向 Metal GPU 提交计算任务（会直接触发系统异常终止；仅 M3 及以上 iPad 配合 `BGContinuedProcessingTask` 例外）。

因此最终实现没有做复杂的运行时探针，直接用平台条件编译定死异构路由：

```swift
// Packages/MeetScribeCore/Sources/MeetScribeCore/Transcription/MossTranscribeDiarizeEngine.swift
let cfg = MLModelConfiguration()
// macOS allows background Metal (2.7s load, 494ms/30s); iOS forbids background GPU (Apple DTS #801229).
#if os(macOS)
cfg.computeUnits = .cpuAndGPU
#else
cfg.computeUnits = .cpuAndNeuralEngine
#endif
let encP1 = try MLModel(contentsOf: p1URL, configuration: cfg)
```

### 4.2 E5RT 缓存按可执行路径隔离，警惕临时 venv 误判

早期用 Python `uv run` 做两次连续加载测试时，二次加载竟然耗时 **`279.82 s`**，险些让我们误以为 MOSS 的 ANE 缓存无法复用。排查后发现，`uv run` 每次调用都创建了路径不同的临时虚拟环境，而 macOS Core ML 的 E5RT 编译缓存按可执行文件路径与 Bundle ID 隔离，导致两次测试缓存 0% 命中。在同一固定路径下复测后，`moss_llm_qwen3[decode]` 从 `24.74 s` 降至 **`0.47 s`**，`moss_lm_head` 从 `3.54 s` 降至 **`0.23 s`**，整套权重热启动稳定在 **`< 1.5 s`**。

热启动虽快，新设备首次触发离线转写加载 `moss_llm_qwen3` 仍需一次性约 65 秒的 ANE 编译。我们在 `RecordingSessionStore` 中新增了 `retranscribeStatusText`，当 `hasCachedWeights == false` 时先向 macOS 菜单栏、归档详情页与 iOS 历史页展示“首次加载本地语音模型，正在优化神经网络引擎…”，进入窗口循环后切换为“正在离线转写（N%）…”，收尾阶段切换为“正在对齐全轨说话人…”，消除进度条长时间停在 0% 的假死观感。

### 4.3 Qwen3 ANE 解码器：尾段 `prefill(64)` 合并、官方预分词与防复读守卫

`moss_llm_qwen3.mlmodelc` 采用 `MultiFunction` 结构（`prefill` 步长固定 64，`decode` 步长固定 1，共享单份 `MLState` KV Cache，`MAX_SEQ = 1024`），并配合 10-Split LUT8 的 `moss_lm_head.mlmodelc`（注意其输入张量名为单数 `"hidden_state"`，区别于旧模型的 `"hidden_states"`）。我们在 `Qwen3ANEDecoder.swift` 上做了三项实打实的修正：

1. **尾段 `< 64` prompt 零填充合并 `prefill(64)`**：旧实现在 prompt 长度不是 64 整数倍时，会对余下的 `1..63` 个 token 退回单步 `decode(1)` 逐个推进 KV Cache。由于 MOSS 每个 30 秒窗都会拼入 375 帧音频特征、时间锚点与系统提示词，尾段余数经常接近 50 个 token。改为将最后不足 64 的片段零填充后通过 `currMask` 屏蔽无效位、一次走 `prefill(64)` 推进后，65 秒密集对话窗口的端到端转写耗时从 **`40.90 s` 降至 `30.64 s`（提速 25%）**，23 句输出逐字完全一致。
2. **补齐 Qwen3 官方预分词正则**：原先按空白符粗分会导致 `[S01]` 中的数字连成多位数 token，与模型训练分布偏离。换用 Qwen3 官方 `NSRegularExpression` 预分词规则后，数字逐位切分与 HuggingFace Tokenizer 严格对齐；同时在 `MossTranscribeDiarizeEngine.init` 中预缓存 `beforeEmbeddings`、`afterEmbeddings` 与 `0..9` 数字嵌入，避免每个 30 秒窗口重复反量化 SafeTensors INT8 权重表。
3. **贪心解码尾部复读截断（`truncateOnTrailingRepetition`）**：设置 `minRepeats = 4`、`maxNgramLength = 16`。自然口语中的 3 次重复（如“对对对”“好好好”）完整保留，一旦尾部出现连续 `≥ 4` 次的 1–16 token 循环，立即截断在首轮复读处，将复读死循环彻底清零（全量 18 分钟超 120 字异常段数为 **`0`**，单段最长 `73` 字）。

### 4.4 长会议工程防线：静音谷切窗、防休眠与原子落盘

把模型单窗跑快还不够，1 至 2 小时会议的离线任务必须扛住三类系统级干扰：

- **两层切窗对齐**：外层 `ChunkTranscriptionPipeline.retranscribeArchive` 默认窗长从 `60 s` 调整为 **`54 s`**（对齐内层 FireRedVAD `≤ 28 s` 静音谷拼窗的 `2 × 27 s` 节奏），并通过 `findSilenceCutFrame` 在目标点 `±25%` 区间内寻找 `≥ 300 ms` 的静音谷落刀，避免在词句中间截断。
- **macOS 防 App Nap / 空闲休眠 + 单窗 APFS 原子落盘**：不在工程里额外造一套 checkpoint 文件和断点状态机，而是直接利用 APFS 原子替换（`.atomic`），每完成一个 54 秒窗口就覆写一次 `transcript.jsonl`，外层加一对 `ProcessInfo.beginActivity` 防休眠断言：

```swift
// Packages/MeetScribeCore/Sources/MeetScribeCore/Transcription/DualTrackDiarizer.swift
#if os(macOS)
let sleepGuard = ProcessInfo.processInfo.beginActivity(
    options: [.userInitiated, .idleSystemSleepDisabled],
    reason: "MeetScribe offline archive transcription"
)
defer { ProcessInfo.processInfo.endActivity(sleepGuard) }
#endif
// ...
let raw = try await diarizer.process(
    audioURL: windowURL,
    mode: session.mode,
    includeDiarization: false
)
accumulated = DualTrackDiarizer.mergeChunkOverlap(
    existing: accumulated,
    incoming: shifted,
    overlapWindowSeconds: usedSilenceCut ? 1.5 : max(2.5, overlapSeconds)
)
try session.saveTranscriptSegments(accumulated)
```

- **双层内存护栏**：每个 MOSS 30 秒窗口推理包裹在 `nonisolated` 同步上下文的 `autoreleasepool` 内（严禁在 `autoreleasepool` 内调用 actor 隔离方法，遵守 Swift 6 规则），及时回收 Core ML 临时 ObjC 对象；同时 `LocalModelRuntimeCache` 在监听 `DispatchSourceMemoryPressure` 之外，于 iOS 端追加监听 `UIApplication.didEnterBackgroundNotification`，应用切后台立即卸载驻留权重，降低 Jetsam 查杀风险。

---

## 5. 根治人声漂移：Streaming Sortformer AOSC 边界失效分析与修复

完成 MOSS 与 Nemotron-3 集成后，我们对 18 分钟真实会议执行全量离线转写：230 段文本质量过关，零幻觉、零复读、零时间倒挂，但说话人统计却冒出了第 4 位发言人 `S04`（真实会场只有 3 人）。

### 5.1 最小对照实验锁定根因

在怀疑模型精度之前，我们先用同一份 18 分钟音频跑了一组控制变量实验，只改变喂入方式：

| 运行方式 | 分离耗时 | 活跃说话人统计 | 结论 |
| :--- | ---: | :--- | :--- |
| **整段连续 18 分钟单次推理** | `4.06 s` | **`S01=103.9 s`, `S02=177.6 s`, `S03=371.0 s`** | **精准 3 位** |
| **60 s 分块连续喂入（旧离线路径）** | `4.20 s` | `S01=112.4 s`, `S02=134.2 s`, `S03=364.6 s`, **`S04=44.1 s`** | **`S02` 分裂出 `S04`** |
| **修复后：流式 `pendingPCM` 60 s 分块** | `~4.1 s` | **`S01=106.1 s`, `S02=178.5 s`, `S03=373.9 s`** | **精准 3 位** |
| **修复后：离线整轨 `reattributeArchive`（230 段归属）** | **`4.16 s`** | **`S01=98.2 s`, `S02=174.3 s`, `S03=354.2 s`** | **精准 3 位** |

注意第二行的时间守恒：`S02 (134.2 s) + S04 (44.1 s) = 178.3 s ≈ 177.6 s`。第 14 分钟起出现的 `S04` 100% 是 `S02` 发生了槽位漂移。（注：前 3 行为 Nemotron-3 10 ms 有声帧原始累计时长，第 4 行为映射至 230 条 MOSS 有效语句后的文本覆盖时长，二者差值来自非语音呼吸与极短拟声词被 ASR 过滤。）

### 5.2 算法根因：非整块 `rc = 0` 提前冲刷与 STFT 断裂

对照 NVIDIA Streaming Sortformer 的分块合约，漂移机制可以直接定位。模型的标准推进一步消费 `chunkLen = 128` 帧主干 + `rightContext = 4` 帧前瞻上下文（下采样倍率 `subsampling = 8`，`hopLength = 160`，即每帧 80 ms，每满步需 `(128 + 4) × 1280 = 168,960` 个 16 kHz 采样点）。规范明确要求：只有整场录音真正结束的最后一块，才允许以 `is_last_audio_chunk = true`（`rc = 0`）把不足 128 帧的残尾冲入 AOSC 缓存。

而旧版离线管线将 `1077.49 s` 切为 18 个分块（17 个完整 60 s 块 + 1 个末尾块）独立送入 `diarizeChunk`：

```text
60 s 音频 = 750 帧 (80 ms/帧) = 5 × 128 帧 + 110 帧残尾

旧路径（60 s 硬切）：
[128+rc4] [128+rc4] ... [110, rc=0 强制写入 AOSC!] | STFT 断裂 | [下一块从 0 起算 ...]
                         ▲ 18 个分块中前 17 块均错误触发无前瞻冲刷

修复后（流式 pendingPCM 续接）：
[128+rc4] ... [110 帧仅在 scratchTailState 副本打分，不改写主 AOSC]
               └── 原始 PCM 存入 state.pendingPCM，拼接到下一块头部凑齐 128+rc4 后再正式提交
```

前 17 个分块连续触发无前瞻强制冲刷，叠加上下文 STFT 边界断裂，把大量低置信度的边界帧塞进了 `state.fifo` 和 `state.spkcache`；到第 12 至 14 分钟 `S03` 连续独白 2 分钟后，AOSC 中本就被污染稀释的 `S02` 特征被挤出主槽位，第 14 分钟 `S02` 再次开口便被分配进了全新的 `S04`。

### 5.3 流式与离线双路径根治

明确根因后，分别给流式录制与离线重转写落地最直接的解法：

1. **流式路径（`Nemotron3Diarizer.diarizeChunk`）**：在 `Nemotron3StreamingState` 中增加 `pendingPCM: [Float]` 与 `isFinalChunk: Bool`。未凑齐 `start + chunkLen + rightContext <= tEnc` 且非末尾块时，仅在 `scratchTailState` 拷贝上打分以保证当前块实时返回说话人标签，不改写主 `state`，并把未提交的原始 PCM 留到下一块头部拼接：

```swift
// Packages/MeetScribeCore/Sources/MeetScribeCore/Transcription/Nemotron3Diarizer.swift
let hasFullLookahead = (start + cfg.chunkLen + cfg.rightContext <= tEnc)
let commitStep = isFinalChunk || hasFullLookahead
// ...
if commitStep {
    state.update(chunkBodyEmbs: chunkBodyEmbs, preds80: preds80,
                 silenceEmbedding: silenceEmbedding, configuration: cfg)
    committedFrames80 = bodyEnd
} else {
    scratchTailState?.update(chunkBodyEmbs: chunkBodyEmbs, preds80: preds80,
                             silenceEmbedding: silenceEmbedding, configuration: cfg)
}
// ...
if isFinalChunk {
    state.pendingPCM = []
} else {
    let consumedSamples = min(combined.count, committedFrames80 * cfg.subsampling * cfg.hopLength)
    state.pendingPCM = consumedSamples < combined.count ? Array(combined[consumedSamples...]) : []
}
```

2. **离线路径（`retranscribeArchive` 解耦）**：离线重转写已持有完整的 `audio.caf`，不需要在每个 54 秒窗口里反复跑流式分离、结尾再覆盖一遍。我们在 `TrackTranscriptionEngine` 协议中增加 `includeDiarization: Bool` 与 `refineArchiveDiarization`：离线逐窗转写时传 `includeDiarization: false` 专心跑 MOSS ASR，全部窗口结束后由 `Nemotron3Diarizer.reattributeArchive` 对完整音轨执行**单次连续 ANE 推理**（18 分钟仅耗时 **`4.16 s`**），将全局说话人槽位精准映射到 230 条带时间戳的 MOSS 句子上。

实测验证两条路径均彻底消除 `S04` 漂移，同时还省去了离线模式下逐窗重复跑 20 次 Nemotron-3 的冗余计算。

---

## 6. 最终架构、代码减法与 Trade-off 总结

定型后的端侧离线转写架构只保留三个正交模型组件，各自承担单一职责：

```text
lossless dual-track audio.caf (L: 现场麦克风 / R: 系统会议音频)
  │
  ├──▶ [逐窗 54 s 静音谷切片 · includeDiarization = false]
  │      └─▶ FireRedVAD (CPU, 4.7 MB) ──▶ ≤28 s 静音谷拼窗 + 弱信号门控
  │            └─▶ WhisperLogMelExtractor (vDSP_mmul)
  │                  └─▶ MossAudioEncoder (macOS GPU / iOS ANE)
  │                        └─▶ Qwen3ANEDecoder (ANE, prefill=64, 复读守卫)
  │                              └─▶ 跨窗去重合并 + 单窗 APFS .atomic 写回 transcript.jsonl
  │
  └──▶ [文末单次整轨连续归属 · ~4.16 s / 18 min]
         └─▶ Nemotron3Diarizer (ANE, 104 MB, AOSC 264 + FIFO 40)
               └─▶ 按 MOSS 段级时间戳对齐 L/R 独立全局说话人 ID ──▶ 写回 speakers.json
```

替换完成后，我们没有把旧管线包成“多引擎抽象工厂”留作技术债，而是同步清理了全部遗留路径：

- 删除 `PyannoteDiarizer.swift`、`PyannoteVBxClusterer.swift` 与 `FunASRNanoEngine.swift`（净删 1,608 行）。
- 将 `SpeakerClusterRegistry.swift` 从 359 行精简至 130 行，剥离已退出生产路径的余弦声纹质心聚类代码，同时保持与历史 `speakers.json` 文件的 `Codable` 向后兼容。
- 清理 `KaldiFbank.swift` 中零生产引用的 `.weSpeaker`、`.funASRNano`、`applyLFR` 与 `subtractMeanPerBin`，仅保留 `FireRedVAD` 实际使用的 80-Mel 前端。
- 移除 `MacRecorderViewModel.swift` 中 20 余个纯转发 `RecordingSessionStore` 的计算属性，按 WWDC Observation 准则让 macOS SwiftUI 视图直接消费 `sessionStore`；代码知识图谱从 `532` 符号收敛至 `523` 符号，`SpeakerClusterRegistry` 度数从 `30` 降至 `26`，`MacRecorderViewModel` 度数从 `28` 降至 `25`，内部边解析率维持 `100.0%`、文件级循环导入为 `0`。

### 适用边界与退出成本

这套 `FireRedVAD + MOSS-Transcribe + Nemotron-3` 组合适合**强隐私、全离线、单轨不超过 8 位发言人、双轨不超过 16 位发言人**的 Apple Silicon 桌面与移动会议场景。但如果你的业务满足以下任一条件，应该审慎评估替代方案：

1. **需要跨会议自动认人（声纹库注册）**：`Nemotron-3` 的 AOSC 不暴露稳定跨会话声纹向量，需在其外围按归属后的纯人声片段补挂一个轻量声纹模型。
2. **要求 200 ms 级超低延迟实时字幕**：MOSS 基于 30 秒编码窗 + 自回归 LLM，强项在于会后离线高准度转写与叠声拆句；录中实时预览更适合交给苹果系统原生 `SpeechAnalyzer` / `SFSpeechRecognizer`，与会后 MOSS 离线精修形成互补。
3. **老旧低内存 iOS 设备**：整套权重约 1.1 GB 磁盘占用，尽管有单窗 `autoreleasepool` 与后台卸载护栏，仍建议在 iOS 端仅面向大内存现代机型开放本地 MOSS 离线精修。

---

## FAQ

### 为什么 18 分钟会议在 60 秒分块跑 Nemotron-3 时会从 3 位说话人漂移成 4 位？

NVIDIA Streaming Sortformer 每个推理块都依赖 `right_context = 4` 帧前瞻上下文，仅整段结束时才允许以 `is_last_audio_chunk = true`（`rc = 0`）清算尾帧。60 秒分块对应 750 帧（`5 × 128 + 110`），每块尾部都会触发一次无前瞻强制冲刷并切断 STFT 连续性，叠加长独白后挤占 AOSC 缓存，导致 `S02` 在第 14 分钟漂移出 `S04`。流式路径改用 `pendingPCM` 跨块续接尾帧，离线路径在分窗 ASR 后对完整音轨跑一次连续归属（`4.16 s`），即可稳定收敛为精准 3 人。

### 为什么 MOSS 的 Whisper-Medium 编码器在 macOS 上选 `.cpuAndGPU`，而在 iOS 上必须切回 `.cpuAndNeuralEngine`？

实测在 Apple M1 Pro 上，`enc_p1` 与 `enc_p2` 跑在 ANE 上首次编译耗时 `208.8 s` 且单次 30 秒编码需 `640 ms`；切到 `.cpuAndGPU`（Metal）后加载骤降至 `2.71 s`，编码缩短至 `494.3 ms`（快 23%）。但依据 Apple DTS #801229，iOS 应用切后台或锁屏后提交 Metal 计算会直接触发系统终止，因此通过 `#if os(macOS)` 条件编译在 macOS 走 GPU、iOS 走 ANE。

### Nemotron-3-Diarization 替代 PyannoteCommunity1 后，整场会议的转写总耗时能快多少？

18 分钟会议的说话人分离本身从 `9.42 s`（60 秒分块）/ `11.07 s`（整段）降至 `3.97 s`（`271.1×` 实时），单模块提速 `2.37×` 至 `2.79×`，且原生输出 10 ms 重叠语音并消除分块前的 7 簇过分裂。受阿姆达尔定律约束，端到端耗时大头仍在自回归 LLM 解码（约占 85% 以上），因此换掉分离引擎的核心收益是架构去冗余与说话人归属稳定性，而非整链路数倍提速。

### Core ML 的 ANE 编译缓存为什么会在脚本测试时反复失效，如何避免误判冷启动时间？

macOS E5RT 会按调用进程的可执行文件路径与 Bundle ID 隔离 ANE 编译缓存。使用 `uv run` 等临时虚拟环境工具时，每次命令都会生成不同路径的可执行文件，导致缓存全部未命中（复测出现 `279.82 s` 二次编译）。在固定可执行路径或应用 Bundle ID 下复测，`moss_llm_qwen3` 的 `decode` 加载可从 `24.74 s` 降至 `0.47 s`，`lm_head` 从 `3.54 s` 降至 `0.23 s`。
