---
title: "On-Device Meeting Transcription on Apple Silicon: Evaluating and Tuning MOSS-Transcribe, Nemotron-3, and AOSC Speaker Drift"
description: "An empirical engineering breakdown on Apple M1 Pro using an 18-minute real dual-track meeting recording: comparing PyannoteCommunity1 vs. Nemotron-3-Diarization and Fun-ASR-Nano vs. MOSS-Transcribe-Diarize-CoreML, tuning heterogeneous Core ML execution and Qwen3 tail prefill, and fixing Streaming Sortformer speaker drift."
lang: "en"
translationSlug: "on-device-meeting-asr-diarization-coreml"
pubDate: 2026-12-24
tags: ["Core ML", "ASR", "Speaker Diarization", "Swift", "Apple Silicon", "Audio"]
readingTime: 13
featured: true
faqs:
  - q: "Why did an 18-minute 3-speaker meeting drift into 4 speakers when running Nemotron-3 in 60-second chunks?"
    a: "NVIDIA Streaming Sortformer requires right_context = 4 lookahead frames on every streaming step and only allows is_last_audio_chunk = true (rc = 0) at the true end of the stream. A 60-second chunk holds 750 frames (5 × 128 + 110), forcing 17 premature zero-lookahead flushes across the first 17 chunks plus STFT discontinuities. After a 2-minute monologue, S02 was evicted and split into S04 (44.1 s). Carrying uncommitted tail samples via pendingPCM for streaming and running a single continuous full-track pass (4.16 s) for offline archives converges cleanly to the exact 3 speakers."
  - q: "Why does MOSS's Whisper-Medium encoder use .cpuAndGPU on macOS but switch to .cpuAndNeuralEngine on iOS?"
    a: "On Apple M1 Pro, running enc_p1 and enc_p2 on ANE incurs a 208.8 s first-time compile and 640 ms per 30 s encode. Switching to .cpuAndGPU (Metal) cuts cold load to 2.71 s and encoding to 494.3 ms (23% faster). However, per Apple DTS #801229, iOS terminates apps that submit Metal GPU work while backgrounded or locked, so compile-time #if os(macOS) routing keeps GPU on macOS and ANE on iOS."
  - q: "How much faster does end-to-end meeting transcription get after replacing PyannoteCommunity1 with Nemotron-3-Diarization?"
    a: "Standalone diarization for an 18-minute recording drops from 9.42 s (chunked) / 11.07 s (full-track) to 3.97 s (271.1× real-time), a 2.37×–2.79× speedup with native 10 ms overlap detection and zero 7-cluster over-splitting. By Amdahl's law, autoregressive LLM decoding still accounts for over 85% of total runtime, so the main win is speaker attribution stability and eliminating four-stage clustering complexity rather than multiplying end-to-end speed."
  - q: "Why did Core ML ANE compilation caching appear broken during Python CLI benchmarks?"
    a: "macOS E5RT isolates ANE compiled caches by executable path and Bundle ID. Running separate uv run invocations creates distinct temporary virtualenv executable paths, causing 0% cache reuse (measured at 279.82 s on a second run). Under a stable executable path or app Bundle ID, warm loads drop from 24.74 s to 0.47 s for moss_llm_qwen3[decode] and from 3.54 s to 0.23 s for moss_lm_head."
---

> **Test Environment**: Apple M1 Pro, macOS 26.6.2 (25G83), Xcode 27.2, Swift 6.4.2 (strict concurrency)  
> **Real-World Benchmark**: 18-minute dual-track meeting recording (`1077.49 s`, 16 kHz lossless PCM archive; left channel captures a 3-speaker far-field room with Chinese-English code-switching, overlapping speech, and a 2-minute monologue; right channel serves as a pure digital-silence control)  
> **Core Question**: Under strict 100% offline execution with a shared macOS/iOS Swift core, which VAD + ASR + diarization stack holds up on real meeting audio, and how do you eliminate cross-lingual hallucinations, decoding loops, and long-horizon speaker drift?

## TL;DR: Key Takeaways

Benchmarking on an 18-minute real meeting recording on Apple M1 Pro led us to replace `PyannoteCommunity1 + Fun-ASR-Nano` with **`FireRedVAD + MOSS-Transcribe-Diarize-CoreML + Nemotron-3-Diarization-CoreML`**. Standalone diarization dropped from **9.42 s to 3.97 s (271.1× real-time)** while removing 7-cluster over-splitting. Platform-conditional Whisper-Medium routing (`.cpuAndGPU` on macOS, `.cpuAndNeuralEngine` on iOS) plus padded tail `prefill(64)` in Qwen3 cut 65 s dense-dialogue latency by **25%**. Fixing premature `rc = 0` AOSC flushes via streaming `pendingPCM` carry-over and a single offline full-track pass (**4.16 s**) eliminated 3→4 speaker drift, producing **230 segments, exact 3 speakers, 0 repetition loops, and 0 timestamp inversions** in **366.19 s** (RTF **0.340**).

---

## 1. Hard Constraints and Legacy Pipeline Bottlenecks

Offline meeting transcription cannot inherit cloud ASR assumptions. Four engineering constraints shaped our evaluation:

1. **Zero network egress and lossless archival**: Audio writes directly to a dual-track `.caf` file (left: local microphone, right: system meeting audio), supporting silent zero-model recording with high-accuracy post-meeting transcription.
2. **Physical track isolation**: Remote online participants and local room speakers live on separate channels with independent diarization state machines so loudspeaker bleed cannot corrupt local speaker slots.
3. **Single shared Swift core**: All DSP and Core ML inference resides in a `nonisolated` Swift package (`MeetScribeCore`) consumed by both macOS and iOS apps, balancing long desktop batch runs against strict iOS Jetsam memory limits.
4. **Practical footprint and throughput**: Combined local model weights around 1.1 GB, with offline transcription staying below `RTF < 0.35` (roughly 6 minutes for an 18-minute recording).

Our initial stack paired `FireRedVAD` (4.7 MB), `PyannoteCommunity1` (21 MB), and `Fun-ASR-Nano` (900 MB). Unit tests passed cleanly, yet running the 18-minute real room recording exposed four systemic defects:

- **Chunked VBx over-splitting**: Feeding 60-second chunks through `PyanNet + WeSpeaker + PLDA/VBx` and greedy cross-window matching split 3 real speakers into **7 raw clusters** before consolidation, misattributing **19 of 141 real utterances** (`86.5%` agreement against the unchunked Pyannote upper bound).
- **Cross-lingual hallucinations and dropped overlaps**: Under low-SNR far-field speech or simultaneous interjections, `Fun-ASR-Nano` hallucinated unrelated Japanese or Cantonese phrases, split short English technical acronyms into Chinese homophones, and dropped overlapping turns.
- **Greedy repetition loops**: Quiet pauses or room noise occasionally trapped autoregressive decoding in repeating phrases until hitting `maxNewTokens`.
- **Missing long-run resilience**: Writing `transcript.jsonl` only after the entire file finished—without a macOS sleep assertion—risked losing an hour of completed work to App Nap, lid close, or process termination.

---

## 2. Diarization Selection: PyannoteCommunity1 vs. Nemotron-3-Diarization

The legacy diarizer chained four components: sliding-window `PyanNet` segmentation, per-speaker `WeSpeaker` (ResNet34) 256-D embeddings, `PLDA/VBx` local clustering, and cross-chunk centroid merging in `SpeakerClusterRegistry`. Short turns or overlaps near any 60-second cut propagated attribution errors downstream.

We evaluated [`Nemotron-3-Diarization-CoreML`](https://huggingface.co/bitsbyteslab/Nemotron-3-Diarization-CoreML) (`w8a16`, OpenMDW-1.1 license). Built on NVIDIA Streaming Sortformer, it combines a 128-bin Slaney Log-Mel + 8× FeatureStacking frontend with a single ANE-resident Transformer that maintains global arrival-order speaker slots via **AOSC (264 frames) + FIFO (40 frames)**, emitting independent 10 ms multi-speaker probabilities with no external embedding extractor or VBx backend.

Running all three configurations in Swift on the exact same 18-minute recording (`1077.49 s`) on Apple M1 Pro yielded clear numbers:

| Metric | `Pyannote` 60 s Chunked + Registry | `Pyannote` Single Full-Track (Ceiling) | `Nemotron-3-Diarization` (`w8a16` ANE) |
| :--- | ---: | ---: | ---: |
| **18-min diarization wall time** | `9.42 s` (`114.4×`) | `11.07 s` (`97.3×`) | **`3.97 s` (`271.1×`, `2.37×–2.79×` faster)** |
| **Model load (cold / warm cache)** | `0.09 s` / `0.09 s` | `0.09 s` / `0.09 s` | `19.82 s` (first ANE compile) / **`0.067 s`** |
| **Per-chunk ANE latency** | — | — | `35.1 ms / 10.24 s chunk` (`106/106` zero-copy) |
| **`phys_footprint` delta after load** | `+16.3 MB` | `+16.3 MB` | **`+17.4 MB`** |
| **On-disk footprint** | `21 MB` | `21 MB` | `104.2 MB` (`+83.2 MB`) |
| **Speaker convergence (ground truth: 3)** | **7 clusters** pre-merge, 3 post-merge | 3 speakers (3 missed as `NONE`) | **Exact 3 natively** (`N04–N08 = 0.00 s`, 0 `NONE`) |
| **Right-channel 18-min silence false positive** | `0.00 s` | `0.00 s` | **`0.00 s` (0.00%)** |
| **Overlap detection** | None (single-speaker argmax) | None (single-speaker argmax) | **Native 10 ms multi-speaker (`23.6 s` detected)** |

Frame-level parity confirmed accuracy: on a 10 ms grid, `Nemotron-3` matched **unchunked full-track `Pyannote`** on **`96.67%`** of voiced frames (57,137 / 59,107 frames; VAD IoU `89.5%`) and agreed on **`91.5%`** of 141 real utterances (129 / 141), correcting all 19 cross-chunk errors made by chunked `Pyannote`. Adding a `vDSP_maxmgv` peak gate (`peak > 1e-5`) short-circuits pure digital silence on unused tracks in `0.21 ms` with zero ANE work.

The trade-offs are concrete and bounded:

- **Speaker ceiling**: `Nemotron-3` supports up to **8 speakers per track** (up to **16 total** across our dual-track local + remote separation), covering routine meetings but not large single-mic auditoriums.
- **No persistent cross-meeting voiceprints**: AOSC encodes temporary arrival-order session features rather than reusable 256-D embeddings. Automatic cross-session speaker recognition would require adding a separate voiceprint model later.

Architecturally, switching allowed us to delete `PyannoteDiarizer.swift` (541 lines) and `PyannoteVBxClusterer.swift` (730 lines), replacing a four-stage statistical pipeline with one ANE-resident model.

---

## 3. ASR Selection: Fun-ASR-Nano vs. MOSS-Transcribe-Diarize-CoreML

Once diarization dropped below 4 seconds, over 85% of runtime and nearly all transcript quality variance sat in the ASR engine. `Fun-ASR-Nano` (900 MB) lacked native utterance-level timestamps and overlapping-turn separation, and degraded sharply on far-field code-switching.

We evaluated [`MOSS-Transcribe-Diarize-CoreML`](https://huggingface.co/BitesBytesLab/MOSS-Transcribe-Diarize-CoreML) (`989 MB`, Apache-2.0). Its architecture pairs a two-part 24-layer Whisper-Medium audio encoder (`moss_whisper_enc_p1.mlmodelc`, `moss_whisper_enc_p2.mlmodelc`, outputting `375 × 1024` audio embeddings) with a `Qwen3-0.6B` Core ML MultiFunction ANE decoder (`moss_llm_qwen3.mlmodelc`, 10-Split LUT8 `moss_lm_head.mlmodelc`, and `embed_tokens_q8.safetensors`).

Two structural mechanisms separate MOSS from standard single-stream ASR models:

1. **5-second numeric time anchors**: `MossPromptBuilder` interleaves plain digit tokens (`'0'..'9'` mapped to Qwen3 token IDs `15..24`) every `62` audio tokens (`AUDIO_TOKEN_ID = 151671`, ~5 s given 375 frames per 30 s), giving the LLM an explicit time grid inside each window.
2. **Overlap-capable structured decoding**: The decoder emits `[start][Sxx]text[end]` spans directly, allowing multiple speakers to coexist within overlapping timestamps before `MossOutputParser` extracts typed `MossUtterance` values. Importantly, MOSS's `[Sxx]` labels are local to each 30-second window and reset across windows; in production, MOSS handles ASR text, utterance timestamps, and overlap splitting while `Nemotron-3` owns global cross-window speaker IDs.

Before touching production Swift code, we ran a standalone A/B evaluation across the 8 hardest windows of the 18-minute recording (235 s total, covering far-field quiet speech, rapid interjections, English technical acronyms, and long pauses):

| Failure Mode | `Fun-ASR-Nano` | `MOSS-Transcribe-Diarize` |
| :--- | :--- | :--- |
| **Low-SNR cross-lingual hallucination** | Repeatedly emitted spurious Japanese place names and Cantonese slang | Zero cross-lingual hallucinations; quiet segments stayed clean or recovered real speech |
| **Far-field homophone corruption** | Misheard Mandarin phrases as stray English words or unrelated nouns | Preserved conversational meaning from acoustic + linguistic context |
| **English technical acronyms** | Split 2–4 letter acronyms into Chinese phonetic approximations | Retained intact English acronyms inside mixed Chinese-English sentences |
| **Overlapping interjections** | Collapsed overlap into one speaker, dropping the interjection | Separated overlapping turns cleanly into distinct `[start][Sxx]...[end]` spans |

For production integration, we implemented `WhisperLogMelExtractor` in pure Swift using `Accelerate` (`vDSP_mmul`, 16 kHz, `n_fft = 400`, `hop = 160`, 80 Slaney mel bins, 200-sample reflect padding, periodic Hann window, `log10` clamp `[max - 8, max]`, `(x + 4) / 4` scaling). Verified against HuggingFace's reference `WhisperFeatureExtractor`:

- Slaney mel filterbank max absolute error: **`1.25e-16`**
- Full `80 × 3000` log-mel spectrogram max absolute error: **`6.11e-08`**

---

## 4. Four Counter-Intuitive Core ML Runtime Tuning Findings

Porting validated weights from Python to Swift uncovered four runtime behaviors where default assumptions actively hurt latency or stability.

### 4.1 Heterogeneous Compute Units: GPU on macOS, ANE on iOS

Running every Core ML sub-model on ANE is not optimal for Whisper-Medium 24L. Measured on Apple M1 Pro:

| Sub-Model | Compute Units | Cold Load (Compile) | Warm Load (Cached) | 30 s Window Encode |
| :--- | :--- | ---: | ---: | ---: |
| `moss_whisper_enc_p1 + p2` | `.cpuAndNeuralEngine` | `208.8 s` | — | `640.0 ms` |
| **`moss_whisper_enc_p1 + p2`** | **`.cpuAndGPU` (macOS)** | **`2.71 s`** (`1.17 s + 1.54 s`) | **No ANE compile** | **`494.3 ms` (23% faster)** |
| `moss_llm_qwen3` (`decode`) | `.cpuAndNeuralEngine` | `24.74 s` (~65 s full pack) | **`0.47 s`** (52× faster) | ANE-resident |
| `moss_lm_head` (10-Split LUT8) | `.cpuAndNeuralEngine` | `3.54 s` | **`0.23 s`** | ANE-resident |

On macOS, routing `enc_p1` and `enc_p2` to `.cpuAndGPU` eliminates a 3.5-minute cold compile while running 23% faster than ANE. On iOS, however, **Apple DTS #801229** prohibits Metal GPU submissions once an app moves to the background or the screen locks (terminating the process outside M3+ iPads using `BGContinuedProcessingTask`). Compile-time platform routing solves both without runtime probing:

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

### 4.2 E5RT Cache Isolation by Executable Path

Early Python `uv run` tests showed a **`279.82 s`** second load, almost misleading us into thinking ANE compilation could not cache across launches. Each `uv run` invocation generated a fresh temporary virtualenv executable path, missing macOS E5RT's per-executable / per-Bundle-ID cache completely. Re-testing under a fixed executable path confirmed warm loads under **`1.5 s`** total (`0.47 s` for `decode`, `0.23 s` for `lm_head`).

Because a brand-new device still incurs a one-time ~65 s ANE compile for `moss_llm_qwen3`, `RecordingSessionStore` surfaces an explicit `retranscribeStatusText` phase across the macOS menu bar, archived detail view, and iOS history view (first-time Neural Engine warmup → transcription percentage → full-track speaker alignment) instead of leaving progress stalled at `0%`.

### 4.3 Qwen3 ANE Decoder: Padded Tail `prefill(64)`, Official Pre-Tokenizer, and Loop Guard

`moss_llm_qwen3.mlmodelc` exposes `MultiFunction(prefill=64, decode=1)` over a shared `MLState` KV cache (`MAX_SEQ = 1024`) paired with a 10-Split LUT8 `moss_lm_head.mlmodelc` (input tensor named `"hidden_state"`). Three targeted fixes in `Qwen3ANEDecoder.swift` delivered measurable gains:

1. **Zero-padded final `< 64` tail via `prefill(64)`**: Replacing per-token `decode(1)` fallback on the trailing `< 64` prompt tokens with one masked `prefill(64)` call cut a 65-second dense-dialogue benchmark from **`40.90 s` to `30.64 s` (25% faster)** with 100% character-identical output across 23 utterances.
2. **Exact Qwen3 pre-tokenizer regex + precomputed prompt embeddings**: Switching from whitespace splitting to Qwen3's official `NSRegularExpression` ensures `[S01]` digits tokenize individually as trained. Caching `beforeEmbeddings`, `afterEmbeddings`, and digit `'0'..'9'` vectors in `MossTranscribeDiarizeEngine.init` avoids redundant INT8 SafeTensors dequantization per window.
3. **Trailing repetition truncation (`truncateOnTrailingRepetition`)**: With `minRepeats = 4` and `maxNgramLength = 16`, natural triple interjections remain intact while degenerate 4×+ loops truncate cleanly on the first cycle (`0` segments over 120 characters across the full 18-minute meeting; max segment length `73` characters).

### 4.4 Long-Meeting Operational Safeguards

- **Aligned silence-valley windowing**: Offline archive streaming uses **`54 s`** windows (`2 × 27 s`, matching inner FireRedVAD `≤ 28 s` grouping) and searches `±25%` around the target boundary via `findSilenceCutFrame` for `≥ 300 ms` silence valleys to avoid mid-word splits.
- **macOS App Nap protection + atomic APFS persistence**: Rather than introducing a separate checkpoint file and resume state machine, `retranscribeArchive` wraps execution in `ProcessInfo.beginActivity` and atomically persists `transcript.jsonl` after every completed window:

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

- **Two-tier memory bounds**: Each 30-second MOSS window runs inside a `nonisolated` synchronous `autoreleasepool` (respecting Swift 6 actor isolation rules) to release Core ML Objective-C temporaries immediately, while `LocalModelRuntimeCache` evicts cached models on both `DispatchSourceMemoryPressure` and iOS `UIApplication.didEnterBackgroundNotification`.

---

## 5. Fixing Speaker Drift: Streaming Sortformer AOSC Boundary Analysis

After integrating MOSS and Nemotron-3, the first full 18-minute offline run produced clean text (230 segments, 0 hallucinations, 0 repetition loops, 0 timestamp inversions) yet reported **4 speakers (`S01..S04`)** instead of the ground-truth 3.

### 5.1 Controlled Experiment Pinpointing the Cause

Running the exact same 18-minute audio with only chunking changed isolated the bug immediately:

| Execution Mode | Diarization Time | Active Speaker Durations | Outcome |
| :--- | ---: | :--- | :--- |
| **Continuous 18-min single pass** | `4.06 s` | **`S01=103.9 s`, `S02=177.6 s`, `S03=371.0 s`** | **Exact 3 speakers** |
| **60 s chunked (old offline path)** | `4.20 s` | `S01=112.4 s`, `S02=134.2 s`, `S03=364.6 s`, **`S04=44.1 s`** | **`S02` split into `S04`** |
| **Fixed: streaming 60 s chunks + `pendingPCM`** | `~4.1 s` | **`S01=106.1 s`, `S02=178.5 s`, `S03=373.9 s`** | **Exact 3 speakers** |
| **Fixed: offline full-track `reattributeArchive` (230 segs)** | **`4.16 s`** | **`S01=98.2 s`, `S02=174.3 s`, `S03=354.2 s`** | **Exact 3 speakers** |

The conservation identity is unmistakable: `S02 (134.2 s) + S04 (44.1 s) = 178.3 s ≈ 177.6 s`. `S04` starting at minute 14 was `S02` drifting into a fresh slot. *(Note: the first three rows sum raw 10 ms voiced frames from Nemotron-3, whereas the fourth row sums durations of the 230 attributed MOSS utterances; the delta reflects non-lexical breaths and brief backchannels filtered out by ASR.)*

### 5.2 Root Cause: Premature `rc = 0` Flushes and STFT Breaks

Per NVIDIA's Streaming Sortformer specification, each committed step consumes `chunkLen = 128` frames plus `rightContext = 4` lookahead frames (`subsampling = 8`, `hopLength = 160` → `168,960` samples at 16 kHz). Flushing a partial tail with `is_last_audio_chunk = true` (`rc = 0`) is only valid once at the end of the entire recording.

Slicing `1077.49 s` into 18 chunks (17 full 60-second chunks plus 1 final chunk) broke that invariant:

```text
60 s audio = 750 frames (80 ms/frame) = 5 × 128 frames + 110 trailing frames

Old 60 s hard-cut path:
[128+rc4] [128+rc4] ... [110, rc=0 flushed to AOSC!] | STFT break | [next chunk starts at 0 ...]
                         ▲ 17 premature zero-lookahead flushes across the first 17 chunks

Fixed streaming pendingPCM path:
[128+rc4] ... [110 frames scored on scratchTailState copy only; main AOSC untouched]
               └── raw tail PCM carried in state.pendingPCM and prepended to the next chunk
```

Seventeen unbuffered non-final flushes plus STFT discontinuities polluted `state.fifo` and `state.spkcache`. Once `S03` held a 2-minute monologue around minutes 12–14, `S02`'s weakened representation was evicted from AOSC, causing `S02`'s next turn at minute 14 to allocate `S04`.

### 5.3 Dual-Path Fix

1. **Streaming path (`Nemotron3Diarizer.diarizeChunk`)**: Added `pendingPCM: [Float]` and `isFinalChunk: Bool` to `Nemotron3StreamingState`. Any trailing segment shorter than `chunkLen + rightContext` on a non-final chunk scores against a temporary `scratchTailState` copy for immediate UI output without mutating the persistent AOSC state, carrying raw PCM into the next chunk:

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

2. **Offline archive path (`retranscribeArchive` decoupling)**: Since offline re-transcription already owns the full `audio.caf`, running per-chunk diarization only to overwrite it later is redundant. Adding `includeDiarization: Bool` and `refineArchiveDiarization` to `TrackTranscriptionEngine` skips per-window diarization during MOSS decoding and executes one continuous `Nemotron3Diarizer.reattributeArchive` pass at the end (**`4.16 s`** for 18 minutes), mapping global speaker IDs cleanly onto all 230 MOSS utterances.

---

## 6. Final Architecture, Code Subtraction, and Trade-offs

The resulting offline transcription pipeline consists of three orthogonal on-device models:

```text
lossless dual-track audio.caf (L: local mic / R: system meeting audio)
  │
  ├──▶ [54 s silence-valley windows · includeDiarization = false]
  │      └─▶ FireRedVAD (CPU, 4.7 MB) ──▶ ≤28 s speech grouping + SNR gating
  │            └─▶ WhisperLogMelExtractor (vDSP_mmul)
  │                  └─▶ MossAudioEncoder (macOS GPU / iOS ANE)
  │                        └─▶ Qwen3ANEDecoder (ANE, prefill=64, loop guard)
  │                              └─▶ overlap dedup + per-window APFS .atomic transcript.jsonl
  │
  └──▶ [Single continuous full-track pass · ~4.16 s / 18 min]
         └─▶ Nemotron3Diarizer (ANE, 104 MB, AOSC 264 + FIFO 40)
               └─▶ align global L/R speaker IDs to MOSS spans ──▶ speakers.json
```

Instead of keeping the deprecated models behind a multi-engine abstraction layer, we removed dead complexity immediately:

- Deleted `PyannoteDiarizer.swift`, `PyannoteVBxClusterer.swift`, and `FunASRNanoEngine.swift` (1,608 lines removed).
- Slimmed `SpeakerClusterRegistry.swift` from 359 to 130 lines, removing unused cosine centroid clustering while preserving `Codable` compatibility with existing `speakers.json` archives.
- Pruned zero-reference frontend paths in `KaldiFbank.swift` (`.weSpeaker`, `.funASRNano`, `applyLFR`, `subtractMeanPerBin`), keeping only `.fireRedVAD`.
- Removed 20+ pure forwarding properties from `MacRecorderViewModel.swift` so macOS SwiftUI views observe `RecordingSessionStore` directly per WWDC Observation guidelines. Code graph metrics tightened from `532` to `523` symbols, `SpeakerClusterRegistry` degree dropped from `30` to `26`, `MacRecorderViewModel` degree dropped from `28` to `25`, with `100.0%` internal edge resolution and `0` circular imports.

### Scope Boundaries

This `FireRedVAD + MOSS-Transcribe + Nemotron-3` architecture fits **strictly offline Apple Silicon meeting workflows with ≤ 8 speakers per track (≤ 16 dual-track)**. Consider alternatives when:

1. **Cross-meeting voiceprint enrollment is mandatory**: Because AOSC does not expose persistent speaker embeddings, pair diarized clean speech spans with a dedicated voiceprint extractor.
2. **200 ms live captioning is the primary goal**: MOSS's 30-second encoder window excels at post-meeting accuracy and overlapping turns; keep Apple's native `SpeechAnalyzer` / `SFSpeechRecognizer` for live preview and reserve MOSS for post-meeting refinement.
3. **Targeting low-RAM legacy iOS devices**: Even with per-window `autoreleasepool` and background cache eviction, ~1.1 GB on-disk weights make local MOSS best suited to modern high-memory devices.

---

## FAQ

### Why did an 18-minute 3-speaker meeting drift into 4 speakers when running Nemotron-3 in 60-second chunks?

NVIDIA Streaming Sortformer requires `right_context = 4` lookahead frames on every streaming step and only allows `is_last_audio_chunk = true` (`rc = 0`) at the true end of the stream. A 60-second chunk holds 750 frames (`5 × 128 + 110`), forcing 17 premature zero-lookahead flushes across the first 17 chunks plus STFT discontinuities. After a 2-minute monologue, `S02` was evicted and split into `S04` (`44.1 s`). Carrying uncommitted tail samples via `pendingPCM` for streaming and running a single continuous full-track pass (`4.16 s`) for offline archives converges cleanly to the exact 3 speakers.

### Why does MOSS's Whisper-Medium encoder use `.cpuAndGPU` on macOS but switch to `.cpuAndNeuralEngine` on iOS?

On Apple M1 Pro, running `enc_p1` and `enc_p2` on ANE incurs a `208.8 s` first-time compile and `640 ms` per 30 s encode. Switching to `.cpuAndGPU` (Metal) cuts cold load to `2.71 s` and encoding to `494.3 ms` (23% faster). However, per Apple DTS #801229, iOS terminates apps that submit Metal GPU work while backgrounded or locked, so compile-time `#if os(macOS)` routing keeps GPU on macOS and ANE on iOS.

### How much faster does end-to-end meeting transcription get after replacing PyannoteCommunity1 with Nemotron-3-Diarization?

Standalone diarization for an 18-minute recording drops from `9.42 s` (chunked) / `11.07 s` (full-track) to `3.97 s` (`271.1×` real-time), a `2.37×–2.79×` speedup with native 10 ms overlap detection and zero 7-cluster over-splitting. By Amdahl's law, autoregressive LLM decoding still accounts for over 85% of total runtime, so the main win is speaker attribution stability and eliminating four-stage clustering complexity rather than multiplying end-to-end speed.

### Why did Core ML ANE compilation caching appear broken during Python CLI benchmarks?

macOS E5RT isolates ANE compiled caches by executable path and Bundle ID. Running separate `uv run` invocations creates distinct temporary virtualenv executable paths, causing 0% cache reuse (measured at `279.82 s` on a second run). Under a stable executable path or app Bundle ID, warm loads drop from `24.74 s` to `0.47 s` for `moss_llm_qwen3[decode]` and from `3.54 s` to `0.23 s` for `moss_lm_head`.
