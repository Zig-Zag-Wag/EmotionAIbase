# ARCHITECTURE — 情感陪伴应用底座（技术架构设计 · 阶段 4）

> 阶段 4 产物 · 作者：my-flutter-agent-arch · 日期：2026-11-26
> 输入：`report/BRD.md` v2.0 底座版、`report/PRD.md` v2.0 底座版、`report/progress.json`（`foundation_pivot` / `foundation_decisions`）、`report/log.md`。
> **本文只做阶段 4（技术调研 + 架构裁决），不含阶段 5 的 UI/UX 规范（Color Scheme / Typography / Spacing / 页面原型 / 兜底交互规范另文产出）**。
> **定位纪律**：本产品是「可二次开发的底座型产品 / 参考实现」，不是上架产品。合规 / 变现 / 终端运营指标全部下沉派生应用，底座不实现；任何依赖或方案若隐含变现/合规义务，均不进入底座。

---

## 0. 本文范围与技术基线（不可改）

| 项 | 锁定值 | 来源 |
|---|---|---|
| Flutter 版本 | **3.44.9 稳定版**（对应 **Dart 3.12.2**） | 用户基线 / 公开版本表（见 §1.1） |
| 平台 | Android 先发；派生应用可自行扩展 | BRD §6 / PRD §11 |
| 包名前缀 | Android `applicationId` / iOS `bundleIdentifier` 必须以 **`com.zizworks.`** 开头 | base-rules 铁律 6 |
| 依赖策略 | 白名单 + 授权例外机制；**底座本地可跑通路径零新增依赖** | BRD §6 / PRD §11 |
| 代码规范 | 注释**英文**、`flutter_lints` **零警告**、单 Widget 文件 **≤300 行** | base-rules §三 |
| 国际化 | **中英 ARB 为底座默认**（工程默认，非市场分发） | BRD §8 / PRD §11 |
| 交付形态 | 可运行参考 App + 可复用模块（分层封装）+ 扩展文档 | 用户三项确认 / progress.json |
| 技术验证口径 | **抽象接口 + 本地可跑通**；真实 API 为可插拔适配器，无 Key 可演示全链路 | 用户三项确认 |

> 设计总纲：**「本地可跑通」优先保证零 Key、零网络、零后端；真实能力与供应商实现全部封装在适配器接口之后，不进入底座默认路径。** 因此底座的成功是工程口径（链路通、可复用、可扩展），不是市场口径。

---

## 1. 技术调研（基于公开事实，不编造）

### 1.1 事实与核实状态约定

- 本节只陈述**可公开核实**的工程事实；凡涉及具体 API 参数、价格、延迟数值、SDK 版本约束的，统一标注 **「待核实」**，不在架构中固化。
- 已核实事实来源在表内以括号内标注（pub.dev / GitHub issue / Flutter 官方版本表等）；未标注的架构推理由本文给出，属于设计裁决而非外部事实。
- **关键已核实事实**：Flutter 3.44.9 对应 **Dart 3.12.2**（Flutter 官方版本表 / flutterreleases.com，3.44.9 发布 2026-08-06）。这直接决定了存储库选型（见 §1.4）。

### 1.2 语音链路候选：可用路径与特征

| 路径 | 机制 | 延迟特征（定性） | 成本特征 | 授权 / 合规特征 | 底座可用性 |
|---|---|---|---|---|---|
| **A. 级联 ASR→LLM→TTS** | 三段独立服务串联：语音转文本 → 文本生成回复 → 文本转语音 | 多段网络往返，首响延迟通常高于端到端（**具体数值待实测 / 待核实**） | 通常按各段用量计费（**价格随供应商与模型变化，待核实**）；可用 BYOK 或本地段替代 | 需分别处理三家服务 Key、音频数据外发（**合规责任下沉派生应用**） | **接口层支持**：定义 `AudioInputPort` / `ReplyGeneratorPort` / `AudioOutputPort`，可组装级联实现；底座默认不接真实服务 |
| **B. 端到端实时语音** | 单一实时多模态会话，边说边听、可打断（如 Gemini Live 类形态） | 首响与打断体验通常优于级联（**数值待核实**）；对网络稳定性更敏感 | 计费模型各家不同（**待核实**） | 裸 Key 直连的泄露面 / 数据外发风险（**合规下沉派生应用**）；progress.json 历史裁决「可打断、首响<1.5s」属**终端应用验证项，底座不设** | **接口层支持**：以 `VoiceInteractionPort` 的统一事件流抽象（`SessionEvent`）承载；具体供应商适配器后置 |
| **C. 本地脚本化链路（底座默认）** | 规则/脚本生成确定性回复，文本可选经系统 TTS 播放 | 无网络往返，延迟最低（本地事件流） | 零费用、零 Key | 无数据外发、无 Key 泄露面 | **底座默认实现**：保证无 Key / 无网络演示全链路；链路端点与 A/B 共用同一端口，可无缝互换 |

**裁决**：
1. 底座**不绑定任何具体供应商或链路**；A/B/C 三种路径在底座中统一收敛为 §2 的端口契约。
2. 「级联 / 端到端可切换」这一历史裁决（progress.json stage 0）在底座中**保留为接口形状**（端口层可组装 CascadeTransport / RealtimeTransport），但真实实现不在本阶段交付，标注「待核实 / 后置」。
3. 默认路径 = **C（脚本化本地适配器）**；A/B 作为派生应用可选适配器骨架（只给接口与接入说明，不给 Key、不固化价格）。

### 1.3 音色（C2）与语气风格（C5）的抽象方式

- **分离建模**：音色 = 声音的「身份/声线」（timbre / voiceId + 参数），语气 = 说话的「风格/情绪」（tone / style + 参数）。二者**独立存储、独立切换**，同一音色可配不同语气（对齐 PRD §3.2 / §3.5）。
- **绑定关系**：音色与语气都绑定到角色（`characterId`），通过 `VoiceProfile`（`characterId` + `voiceId/voiceParams` + `toneId/toneParams`）关联；解析时由 `TimbrePort` 与 `TonePort` 分别解析，再由语音输出端口合成 `VoiceUtterance`。
- **可插拔**：本地默认音色用「系统 TTS 声线标识 + 语速/音高参数」（参数含义**待核实**，随平台实现而异）；真实音色供应商适配器实现同一 `TimbrePort`。底座**不提供具体音色内容资源**（BRD §4.3 下沉项）。
- **语气生效点**：语气作为风格约束注入 `DialogueRequest`（参与回复生成），音色作为输出约束注入 `AudioOutputPort`；这样切换语气不干扰音色，切换音色不干扰文本生成。

### 1.4 记忆持久化候选与 Isar 规避裁决（重点）

**背景事实（已核实）**：
- Isar 稳定版 `3.1.0+1` 的 `environment.sdk` 上界为 `<3.0.0`，在 Dart 3.x 下版本求解失败；`isar_generator` 存在无 Dart 3.x 兼容版本 / `build_runner` 不生成 `.g.dart` 的公开问题（GitHub isar/isar#1673、StackOverflow 78670077、pub.dev isar_generator 版本页等）。这与上一项目实测一致。
- Flutter 3.44.9 = **Dart 3.12.2**，远高于 Isar 稳定版约束 → **Isar 稳定版在本项目不可用**。
- 社区分叉 `isar_community ^3.4.1` 存在（公开资料），但引入新包需授权且生态稳定性**待核实**。
- `drift`（SQLite 封装，基于 FFI `sqlite3`）是 base-rules `tech-stack.md` 明列的 **isar 备选方案**，且被多方资料列为 2026 年仍活跃维护的结构化本地库。

**裁决（三层存储策略）**：

| 层级 | 方案 | 是否新增依赖 | 理由 |
|---|---|---|---|
| **默认本地持久化（底座本地可跑通路径）** | **`shared_preferences` 存 JSON 序列化集合**（白名单内、零新增依赖） | 否 | 实体类型少（9 类）、参考 App 数据量小；读写简单、完全离线、导出即取 JSON 字符串；保证「无 Key 可跑通」零依赖 |
| **结构化升级路径（派生应用可选）** | **`drift`**（白名单备选）实现同一 `StorageService` 接口 | 是（需授权，`sqlite3` 原生库） | 关系型查询 / 大数据量场景；通过接口注入替换，不改上层 |
| **明确拒绝** | ~~`isar` 稳定版~~ | — | Dart 3.12.2 不兼容（见上）；本轮不重蹈覆辙 |

- 记忆导出 = `MemoryExporter` 把集合序列化为 JSON 文档（字符串）；写文件到可分享位置才需要 `path_provider`（**需授权例外，可选**），不影响默认演示。
- 所有存储访问经 `StorageService` 抽象接口，派生应用可换 drift / 其他实现，符合「可复用模块」定位。

### 1.5 本地可跑通的 TTS / ASR / LLM 选项（无 Key 层）

| 能力 | 候选 | 核实状态与特征 | 底座定位 |
|---|---|---|---|
| **TTS（输出）** | `flutter_tts`（pub.dev，Android minSdk 21） | 调用平台原生 TTS（Android `TextToSpeech` / iOS `AVSpeechSynthesizer`），**系统已装声线时可离线播放**；参数（rate/pitch/voice）语义随平台而异（**具体行为待核实**）。替代包 `speak` 存在 | **可选增强适配器**：本地脚本链路的文字回复可经此播放；无依赖时退化为「仅文本」，链路仍通 |
| **ASR（输入）** | `speech_to_text`（pub.dev） | 提供 `onDevice: true` 选项；Android 默认走 Google 服务（需网络），纯离线依赖设备离线识别能力（**可用性与语言支持待核实**）；Android SDK 30+ 需在 Manifest 声明 `<queries>` 的 `RecognitionService` | **可选增强适配器**：失败/不可用时退化为「文本输入」，链路仍通；`RECORD_AUDIO` 权限申请（合规下沉派生应用） |
| **ASR（纯端侧）** | whisper.cpp 类 Flutter 插件 / Picovoice 系离线包 | 公开资料显示存在端侧方案；模型体积、授权、准确率**待核实** | 记录为可选升级路径，**不进底座默认** |
| **LLM（回复生成）** | 端侧 llama.cpp（如 `flutter_local_llm` 等 FFI 包）、系统级 Gemini Nano / Apple Foundation Models | 公开资料显示可在兼容设备离线推理；模型分发、内存/发热、包体积、授权与版本稳定性**均待核实**（部分包自述 1.0 前仍有破坏性变更） | **不进底座 MVP**：底座默认用脚本化 `ReplyGeneratorPort`；端侧 LLM 作为派生的高级适配器预留接口 |

**核心判断**：「本地可跑通」的**最低实现是脚本化适配器，不依赖任何 ML/音频包**；TTS/ASR/端侧 LLM 都是**可选增强**，全部在端口之后，失败即降级、不阻塞全链路。这使底座在**零新增依赖**下即可满足 AC-01 / AC-02。

### 1.6 调研结论摘要

1. **链路**：统一端口抽象，级联 / 端到端 / 脚本化三态可互换；默认脚本化（零 Key / 零网络）。
2. **音色/语气**：分离端口（`TimbrePort` / `TonePort`），分别注入输出与生成阶段。
3. **存储**：弃 Isar（Dart 3.12.2 不兼容，有公开证据）；默认 `shared_preferences + JSON`，升级路径 `drift`，均经 `StorageService` 接口。
4. **本地音频/智能**：TTS/ASR/端侧 LLM 均为可选适配器，失败降级；不固化任何 API 参数/价格/延迟数值。
5. **待核实清单**：各依赖在 Flutter 3.44.9 / Dart 3.12.2 下的具体兼容版本与 SDK 约束；`flutter_tts` 参数语义与离线声线可用性；`speech_to_text` `onDevice` 的实际离线可用语言与准确率；所有真实语音供应商的 API 参数、价格、延迟；端侧 LLM 包稳定性与授权。**这些项不在架构中编造数值，留到引入具体适配器前逐项核实。**

---

## 2. 八项能力的抽象接口与适配器契约（行为层）

### 2.1 设计原则

- **端口（Port）与适配器（Adapter）分离**：能力层只依赖抽象端口；本地默认实现与真实 API 适配器实现同一端口，上层无感知。
- **只定义行为契约，不写实现**：以下接口是架构裁决，具体实现留待阶段 6。
- **异步统一用 `AsyncValue` / `Stream`**：天然对齐 PRD 的加载/数据/错误三态。
- **失败降级是契约的一部分**：端口实现的异常由上层兜底为「无记忆态 / 仅文本 / 默认音色 / 锁定态」，不崩溃、不白屏、不丢数据。

### 2.2 端口总览

```
              ┌──────────────── 能力层（C1–C8，只依赖端口）────────────────┐
              │ 会话编排 / 角色编辑 / 记忆管理 / 设定 / 解锁查询            │
              └───────┬──────────────┬──────────────┬───────────────────┘
                      │              │              │
        ┌─────────────▼──┐  ┌────────▼────────┐  ┌──▼──────────────┐
        │ 语音端口组     │  │ 数据端口组      │  │ 机制端口组       │
        │ AudioInput    │  │ StorageService  │  │ UnlockPolicy    │
        │ AudioOutput   │  │ (JSON/drift)    │  │ InteractionStrat │
        │ ReplyGenerator│  │                 │  │                 │
        │ Timbre/Tone   │  │                 │  │                 │
        └─────────────┬──┘  └────────┬────────┘  └──┬──────────────┘
                      │              │              │
        ┌─────────────▼──────────────▼──────────────▼──────────────┐
        │ 适配器实现：LocalAdapters（默认，脚本化/系统能力）          │
        │            RemoteAdapters（可选，真实 API，待核实）        │
        └───────────────────────────────────────────────────────────┘
```

### 2.3 Dart 抽象接口（英文注释，接口形态即架构裁决）

```dart
// ---------- C1: voice interaction orchestration ----------
abstract interface class VoiceInteractionPort {
  Stream<SessionEvent> runSession(SessionRequest request);
  Future<void> cancel();
}

// C1 sub-ports: input (ASR), reply generation, output (TTS).
abstract interface class AudioInputPort {
  Future<bool> requestPermission();
  Stream<RecognitionEvent> startListening({String? locale});
  Future<void> stopListening();
}

abstract interface class ReplyGeneratorPort {
  Future<DialogueReply> generate(DialogueRequest request); // includes character, tone, habits, recalled memories
}

abstract interface class AudioOutputPort {
  Future<void> speak(VoiceUtterance utterance); // carries resolved timbre + tone
  Future<void> stop();
}

// ---------- C2: timbre, C5: tone (separate ports) ----------
abstract interface class TimbrePort {
  Future<TimbreProfile> resolve(String characterId);
  List<TimbreProfile> get availableTimbres;
}

abstract interface class TonePort {
  Future<ToneProfile> resolve(String characterId);
  List<ToneProfile> get availableTones;
}

// ---------- C3: memory ----------
abstract interface class MemoryPort {
  Future<void> remember(MemoryDraft draft);
  Future<List<MemoryItem>> recall(RecallQuery query);
  Future<void> markOutdated(String memoryId);
  Future<void> selfCorrect(String memoryId, String correctedContent);
  Future<String> exportSnapshot({String? spaceId}); // returns a JSON document
  Future<void> importSnapshot(String jsonDocument);
}

// ---------- C4: character cards ----------
abstract interface class CharacterPort {
  Future<CharacterCard> upsert(CharacterCard card);
  Future<CharacterCard?> getById(String id);
  Future<List<CharacterCard>> listAll();
  Future<void> delete(String id);
}

// ---------- C6: habits ----------
abstract interface class HabitPort {
  Future<HabitProfile> resolve(String characterId);
  Future<void> save(HabitProfile profile);
}

// ---------- C7 / C8: unlock mechanism (decoupled from monetization) ----------
abstract interface class UnlockPolicyPort {
  Future<UnlockDecision> evaluate(UnlockContext context); // condition is injected by derived apps
  Future<UnlockState> statusOf(UnlockTarget target);
}

// ---------- Extension point: replaceable interaction strategy ----------
abstract interface class InteractionStrategy {
  DialogueRequest buildRequest(DialogueContext context); // scripted / task / teaching / companion
}
```

```dart
// ---------- Storage abstraction (shared_preferences JSON by default, drift optional) ----------
abstract interface class StorageService {
  Future<List<Map<String, Object?>>> readCollection(String name);
  Future<void> writeCollection(String name, List<Map<String, Object?>> rows);
  Future<Map<String, Object?>?> readSetting(String key);
  Future<void> writeSetting(String key, Object? value);
}

// ---------- Adapter bundle injected via Riverpod ----------
abstract interface class FoundationAdapters {
  AudioInputPort get audioInput;
  AudioOutputPort get audioOutput;
  ReplyGeneratorPort get replyGenerator;
  TimbrePort get timbre;
  TonePort get tone;
  MemoryPort get memory;
  CharacterPort get characters;
  HabitPort get habits;
  UnlockPolicyPort get unlockPolicy;
  InteractionStrategy get interactionStrategy;
}

// Two interchangeable implementations:
//   LocalAdapters   -> scripted reply + system TTS/ASR(optional) + JSON storage (default, no Key)
//   RemoteAdapters  -> real API adapters (optional, Key required, specs pending verification)
```

### 2.4 本地 / 真实适配器互换机制

- 通过 Riverpod 的 `adapterBundleProvider` 注入 `FoundationAdapters`；设置页切换 `adapterMode` 即切换 provider 覆盖值，上层页面/能力层代码不变（对齐 AC-06）。
- 真实适配器失败时抛出受控异常 → 上层 `AsyncValue.error` → 兜底策略切换回 `LocalAdapters` 并提示「已切换到本地实现」（对齐 PRD §8）。
- **适配器注册约定**：新增真实适配器 = 实现端口 + 在 `adapterBundleProvider` 增加分支；不改任何页面或领域实体。

---

## 3. 分层架构与目录结构

### 3.1 分层

```
┌──────────────────────────────────────────────────────────┐
│ L4 参考 App（可整体替换）                                  │
│    features/* 页面 + app/router + app/theme + shared/widgets │
├──────────────────────────────────────────────────────────┤
│ L3 状态层（Riverpod Notifier / Provider，见 §5.3）         │
├──────────────────────────────────────────────────────────┤
│ L2 领域层（实体 + 能力编排，只依赖端口）                    │
│    packages/foundation/lib/src/domain + domain services    │
├──────────────────────────────────────────────────────────┤
│ L1 端口层 + 适配器层（见 §2）                              │
│    ports/ + adapters/ + storage/                          │
└──────────────────────────────────────────────────────────┘
```

依赖方向自上而下单向；**L2 不得 import L4 的任何页面**（AC-05 模块可复用）。

### 3.2 目录结构（对齐 base-rules：代码在 `flutter_project/`，文档在 `report/`）

```
workspace_root/
├── report/
│   ├── BRD.md / PRD.md / MRD.md(归档) / market/**(归档)
│   ├── ARCHITECTURE.md            ← 本文（阶段4）
│   ├── 分模块开发迭代顺序表.md     ← 见 §7（阶段4 要求产出）
│   ├── AI开发约束指令.md          ← 见 §8（阶段4 要求产出）
│   ├── log.md / progress.json    ← 由总控维护，本文不触碰
│   └── （阶段5 产出另文：UI与交互规范.md / 全局兜底交互规范.md）
└── flutter_project/
    ├── packages/
    │   └── foundation/                       # 可复用底座模块（派生应用直接依赖）
    │       ├── pubspec.yaml                  # name: foundation（Dart 包名小写）
    │       ├── lib/
    │       │   ├── foundation.dart           # barrel export，派生应用唯一入口
    │       │   └── src/
    │       │       ├── domain/               # 实体与值对象（C2–C8 数据模型）
    │       │       │   ├── character.dart
    │       │       │   ├── voice_profile.dart    # 音色 + 语气分离
    │       │       │   ├── habit_profile.dart
    │       │       │   ├── memory.dart
    │       │       │   ├── unlock.dart
    │       │       │   └── session.dart
    │       │       ├── ports/                # §2 抽象接口（C1–C8 契约）
    │       │       ├── storage/              # StorageService + JSON 默认实现
    │       │       ├── adapters/             # LocalAdapters（脚本化默认）+ RemoteAdapters 骨架
    │       │       ├── state/                # Notifier / Provider 定义
    │       │       └── foundation_providers.dart
    │       └── test/                         # 能力层单元测试（无页面依赖）
    ├── lib/                                  # 可运行参考 App（整体可替换）
    │   ├── main.dart
    │   ├── app/router.dart                   # go_router，PRD §4 的 11 条路由
    │   ├── app/theme.dart                    # ThemeData（阶段5 细化）
    │   ├── app/bootstrap.dart                # DI 装配：覆盖 adapterBundleProvider
    │   ├── features/
    │   │   ├── overview/                     # 能力总览
    │   │   ├── session/                      # 语音会话
    │   │   ├── characters/                   # 列表 + 编辑器
    │   │   ├── memory/                       # 记忆空间 + 导出
    │   │   ├── unlocks/                      # 解锁管理
    │   │   ├── settings/                     # 音色/语气/习惯/适配器切换
    │   │   └── extension_guide/              # 派生指南入口
    │   └── shared/widgets/                   # 加载/空/错误/兜底组件（阶段5 细化）
    ├── l10n/                                 # 中英 ARB（底座默认）
    ├── assets/
    ├── test/
    └── pubspec.yaml
```

> 说明：采用 `packages/foundation` 单包而非 `lib/core`，是因为「可被第二个示例应用直接引入并通过测试」（AC-05）用 path 依赖最直接；该方案仍完全位于 `flutter_project/` 内，符合 base-rules 文件路由。
> **阶段 4 不生成上述代码文件**，此处仅为架构图纸，代码在阶段 6 落地。

### 3.3 包名与构建基线

- 参考 App Android `applicationId`：`com.zizworks.foundation.reference`（`com.zizworks.` 前缀 ✅）。
- 派生应用须自行使用 `com.zizworks.<自定义后缀>`；底座扩展文档给出校验提示。
- targetSdk / 16KB 页 / Play 上架等属**派生应用上架工程**范畴，不在底座阶段 4 设计（下沉）。

---

## 4. 依赖清单

### 4.1 白名单内（零授权，底座本地可跑通路径）

| 依赖 | 用途 | 理由 |
|---|---|---|
| `flutter_riverpod` | 状态管理（§5.3） | 白名单指定；轻量、Provider 覆盖实现适配器切换 |
| `go_router` | 声明式路由（PRD §4 的 11 路由） | 白名单指定；支持深链接与返回栈 |
| `shared_preferences` | 默认存储（JSON 集合 + 设置 + 解锁状态） | 白名单指定；零新增依赖、离线、满足参考 App 规模 |
| `flutter_localizations`（+ SDK `intl`） | 中英 ARB 国际化 | 白名单指定；缺键回退英文，不显示原始 key |

> `intl` 为 `flutter_localizations` 配套，按 Flutter SDK 官方国际化方案使用；具体版本约束以 `pub get` 解析为准（**待核实**）。

### 4.2 需用户授权的例外（可选增强 / 真实适配器，不阻塞本地可跑通）

| 依赖 | 用途 | 风险 / 备注 |
|---|---|---|
| `drift`（+ `sqlite3` 原生） | 派生应用结构化存储升级（§1.4） | 白名单明列备选；引入原生库需授权；版本与 Dart 3.12.2 兼容性**待核实** |
| `flutter_tts`（或 `speak`） | 本地 TTS 播放（可选增强） | 离线依赖系统声线；参数语义平台相关（**待核实**）；无需 Key |
| `speech_to_text` | 本地 ASR（可选增强） | `onDevice` 离线可用性与语言支持**待核实**；`RECORD_AUDIO` 权限；Android 30+ `<queries>` 配置 |
| `path_provider` | 记忆导出写入可分享文件（可选） | 仅导出落盘时需要；默认演示可不引入 |
| 真实 API 网络客户端 + 供应商 SDK | 真实语音/音色适配器（可选，后置） | **API 参数/价格/授权全部待核实**；底座不固化、不接 Key |
| 端侧 LLM（llama.cpp 类） | 高级本地回复适配器（可选，后置） | 模型分发/包体积/发热/授权/稳定性**待核实**；不进 MVP |

> **明确**：以上例外均为「增强/后置」；**底座在零授权下即可完成全部八项能力的本地演示**（脚本化适配器 + shared_preferences）。是否引入由用户按需要授权，架构不因此阻塞。

### 4.3 明确不纳入底座的白名单依赖

| 依赖 | 不纳入理由 |
|---|---|
| `google_mobile_ads` | 变现实现下沉派生应用；底座不接广告（BRD §5） |
| `in_app_purchase` | 订阅/解锁计费下沉派生应用；底座只提供 C7/C8 机制状态，不计费（BRD §4.2 / PRD §9.4） |
| `isar` / `isar_generator` | Dart 3.12.2 不兼容（§1.4），明确拒绝 |

### 4.4 版本锁定原则

- `pubspec.yaml` 用 `flutter pub add` 解析出的、经 `flutter analyze` 验证的**具体版本**锁定，不写 `any`；每个新依赖在引入前逐项核实其对 Flutter 3.44.9 / Dart 3.12.2 的 SDK 约束（**待核实**）。
- 底座只保证 `flutter analyze` 零 Error/Warning；`flutter test` 通过性在阶段 9 门禁验收。

---

## 5. 数据 / 状态设计

### 5.1 实体与存储映射（字段契约对齐 PRD §6）

| 实体 | 关键字段（契约） | 底座默认存储 |
|---|---|---|
| `CharacterCard` | `id, name, personality, toneRef, backstory, relationshipSetting, goals, taboos, personaType, extendedFields?, createdAt, updatedAt` | `shared_preferences` JSON 集合 `characters` |
| `VoiceProfile` | `id, characterId, voiceId, voiceParams?, toneId, toneParams?`（音色/语气分离） | JSON 集合 `voice_profiles` |
| `HabitProfile` | `id, characterId, characterHabits[], userPreferenceHabits[], priority?` | JSON 集合 `habits` |
| `MemoryItem` | `id, characterId, spaceId, category, content, sourceSessionId, status, createdAt, updatedAt` | JSON 集合 `memories` |
| `MemorySpace` | `id, characterId, name, capacity?, unlockConditionRef?, defaultPolicy` | JSON 集合 `memory_spaces` |
| `UnlockState` | `id, targetType, targetId, conditionRef?, status, updatedAt` | JSON 集合 `unlock_states` |
| `Session` | `id, characterId, startedAt, endedAt?, turnsCount` | JSON 集合 `sessions` |
| `Message` | `id, sessionId, role, contentText, audioRef?, timestamp` | JSON 集合 `messages` |
| `Settings` | `locale(en/zh), adapterMode(local/remote), activePersonaPreset?` | `shared_preferences` settings 键值 |

- **人格可扩展**：`personaType` 标识人格类型（恋人/保姆/老师/朋友/原创），`extendedFields` 为派生应用追加自有字段（Map<String, dynamic>），不改核心实体（稳定扩展点，§6.2）。
- **记忆五类分类固定**：`user_fact / relationship_state / emotion_preference / interaction_history / character_experience`；空间归属用 `spaceId`（不建议改动，§6.2）。
- **删除行为**：提供「一键彻底删除」（清空各集合 + 设置），对齐 BRD §8「本地暂存 + 可彻底删除」保留项。

### 5.2 Riverpod Provider / Notifier 层级

| 层 | Provider / Notifier | 职责 |
|---|---|---|
| L1 基础设施 | `storageServiceProvider`、`adapterBundleProvider` | 注入存储与适配器；`adapterBundleProvider` 可被覆盖切换本地/真实 |
| L2 仓储 | `characterRepositoryProvider` 等（基于 `StorageService`） | 实体 CRUD 封装，隔离存储细节 |
| L3 领域 Notifier | `CharacterListNotifier`、`ActiveSessionNotifier`、`MemoryNotifier`、`HabitNotifier`、`VoiceToneNotifier`、`UnlockNotifier`、`SettingsNotifier`、`AdapterModeNotifier` | 业务状态机；统一暴露 `AsyncValue<T>` 三态 |
| L4 派生/UI | `availableCharactersProvider`、`currentSpaceMemoriesProvider`、`currentVoiceProfileProvider` 等 | 页面只读派生状态；不持有业务写入逻辑 |

约定：
- 所有异步状态用 `AsyncValue<T>`（loading/data/error），页面按三态渲染（阶段 5 兜底组件实现）。
- `ActiveSessionNotifier` 消费 `VoiceInteractionPort.runSession()` 的事件流，维护会话状态机（§5.4）。
- Notifier 只调用端口/仓储，不 import 参考 App 页面文件（保证 AC-05）。

### 5.3 解锁状态机（C7 / C8，与变现解耦）

```
        evaluate(UnlockContext)
   ┌──────────────────────────────┐
   │                              │
locked ──────────► evaluating ──────────► unlocked
   ▲                    │
   └────────────────────┘ (condition not met / read failure -> stay locked)
```

- 状态语义固定为 `locked / unlocked`，`evaluating` 仅为 UI 加载态（非持久状态）。
- `UnlockContext` 携带抽象 `UnlockCondition`（sealed：如 `alwaysLocked` / `alwaysUnlocked` / `predicate`）；**派生应用注入自己的条件来源**（订阅检查、Feature Flag 等），底座只消费条件、不关心来源、不做计费。
- 底座默认演示：示例角色/空间设为 `alwaysUnlocked`（可演示），保留一个 `alwaysLocked` 目标演示锁定态提示。
- 异常兜底：条件缺失 → 默认锁定；读取失败 → 按锁定处理 + 提示，不越权解锁、不丢数据（对齐 PRD §3.7 / §3.8）。

### 5.4 会话事件状态机（C1）

```
idle → loading(载入角色/音色/语气/习惯/记忆) → listening → processing → speaking
  ▲                                                          │
  └────────────────── cancel / error → 提示 + 可重试 ◄─────────┘
```

- `SessionEvent`  sealed 类：`sessionLoading / listening / partialTranscript / replyReady / speaking / sessionError / sessionDone`。
- 无记忆是**正常态**（不显示空错误，PRD §5.1）；输入/播放失败保留上下文、可重试，不崩溃。
- 会话结束触发 `MemoryPort.remember()` 沉淀（C3），引用相关 `MemoryItem` 参与下一轮 `recall()`。

---

## 6. 扩展点设计

### 6.1 派生不同人格（恋人 / 保姆 / 老师 / 朋友 / 原创）

| 应用类型 | 配置/替换项（不改核心代码） |
|---|---|
| 恋人型 | `personaType=lover` + 角色卡六要素 + 语气（亲密）+ 习惯（口癖） |
| 保姆型 | `personaType=caregiver` + 语气（关怀）+ 习惯（提醒/照料）+ `InteractionStrategy`（任务式） |
| 老师型 | `personaType=teacher` + 语气（讲解/鼓励）+ `InteractionStrategy`（教学式） |
| 朋友型 | `personaType=friend` + 习惯 + `InteractionStrategy`（陪伴式） |
| 原创 | `personaType=custom` + `extendedFields` 追加字段 |

> 派生 = **人格预设配置 + 角色卡 + 选定交互策略 + 可选界面主题**；具体人格内容/尺度/边界由派生应用负责（PRD §9.1）。

### 6.2 稳定扩展点 vs 不建议改动

| 稳定扩展点（推荐改） | 不建议改动（改动成本高） |
|---|---|
| `personaType` 预设 + `extendedFields` | C1–C8 端口方法签名（输入/输出契约） |
| 界面 / 主题 / 品牌（L4 整体可替换） | 记忆五类分类 + `spaceId` 归属模型 |
| `InteractionStrategy` 实现（对话流程） | 解锁状态语义（`locked/unlocked`）与 `UnlockCondition` 抽象 |
| 语气 / 习惯配置值 | 适配器端口形态（§2） |
| 真实 API 适配器实现 | 实体主键与关联关系（`id` / `characterId` / `sessionId`） |
| C7 / C8 解锁条件来源（派生应用注入） | `StorageService` 接口签名 |

### 6.3 三类替换操作指南（底座提供接缝，不实现业务）

- **替换界面**：派生应用自绘 L4 页面 / 换 ThemeData / 换品牌，只要继续调用 L2 端口与 L3 Notifier，八项能力不受影响。
- **替换交互逻辑**：注入自定义 `InteractionStrategy`（即兴剧情 / 任务式 / 教学式 / 陪伴式），改变 `DialogueRequest` 构造，不改 C1–C8。
- **接入变现**：派生应用自行接入订阅/买断/广告，把条件来源接入 `UnlockCondition`；底座仅按条件判定 `locked/unlocked`、提供查询，不参与计费（PRD §9.4）。**底座代码库不得出现任何广告/内购依赖或付费墙 UI**。

---

## 7. 模块迭代顺序（M1–M9，对应阶段 6–9）

> 写入 `report/分模块开发迭代顺序表.md`（本文 §7 即其内容源，由总控按需拆出独立文件）；每模块完成门禁 = `flutter analyze` 零 Error/Warning（阶段 9 另加 `flutter test`）。

| 模块 | 阶段 | 内容 | 门禁 |
|---|---|---|---|
| M1 | 6 | `packages/foundation` domain 实体 + 值对象 + `StorageService` + JSON 默认实现 | analyze 零警告 |
| M2 | 6–7 | §2 全部端口接口 + `LocalAdapters`（脚本化回复 + 默认音色/语气解析 + 解锁默认策略） | analyze 零警告 |
| M3 | 7 | Riverpod 层级（§5.2）+ go_router 11 路由骨架 + ThemeData/ARB 脚手架 | analyze 零警告 |
| M4 | 8 | 参考 App：能力总览 + 角色列表/编辑器（C4/C7） | analyze 零警告 |
| M5 | 8 | 语音会话页（C1+C2+C3+C5+C6）+ 可选 TTS/ASR 适配器（需授权） | analyze 零警告 |
| M6 | 8–9 | 记忆空间 + 自我修正 + 导出（C3/C8） | analyze 零警告 |
| M7 | 9 | 设置页 + 解锁管理 + 适配器切换（含失败降级本地） | analyze 零警告 |
| M8 | 9 | 扩展示例（老师型人格预设）+ 中英 ARB 补全 + 扩展指南页 | analyze 零警告 |
| M9 | 9 | 集成验收：`flutter test` 通过 + 第二个示例应用引入 foundation + 三态/兜底/无 Key 演示走查 | analyze 零警告 + test 通过 + AC-01…AC-09 |

> 依赖顺序：M1→M2→M3→{M4,M5,M6}→M7→M8→M9；M4/M5/M6 互不阻塞但都依赖 M1–M3。

---

## 8. AI 开发约束指令（初稿）

> 写入 `report/AI开发约束指令.md`（本文 §8 即其内容源，由总控按需拆出独立文件）。

### 8.1 技术约束
1. Flutter **3.44.9** / Dart 3.12.2；Android 先发；包名 `com.zizworks.*` 前缀。
2. 状态管理仅用 Riverpod；路由仅用 go_router；禁止引入 `provider` 等同类库。
3. 默认存储 = `shared_preferences + JSON`；**禁止使用 `isar`**（Dart 3.12.2 不兼容）；升级用 `drift` 且需用户授权。
4. 任何能力实现必须经 §2 端口；页面/Notifier 不得直接依赖具体供应商 SDK。
5. 底座**不得出现**广告/内购/订阅计费代码或依赖；合规文案不写。
6. 所有异步用 `AsyncValue` 三态；失败静默降级、不崩溃、不白屏、不破坏布局、不丢数据。

### 8.2 代码规范
1. 注释**英文**；禁止中文/拼音注释。
2. `flutter_lints` **零警告**；PascalCase 类/文件，camelCase 变量/函数，SCREAMING_SNAKE_CASE 常量。
3. 单 Widget 文件 **≤300 行**，复杂页拆子 Widget。
4. 颜色/字体/间距走 ThemeData，**禁止硬编码**（阶段 5 定规范）。
5. 中英 ARB 齐备，缺键回退英文，不显示原始 key。

### 8.3 禁止事项
- ❌ 在 `report/` 外生成业务文档/代码；代码只在 `flutter_project/`。
- ❌ 引入白名单外且未授权的依赖。
- ❌ 编造 API 参数/价格/延迟数值；未核实项标注「待核实」。
- ❌ 阶段 6 之前写实现代码、阶段 5 之前定 UI 规范。
- ❌ 破坏性修改已完成模块；采用外科手术式修改。
- ❌ 把合规/变现/终端运营指标写进底座。

---

## 9. 风险台账

| ID | 风险 | 等级 | 缓解 |
|---|---|---|---|
| R1 | Isar 与 Dart 3.12.2 不兼容 | 高（已规避） | 默认 shared_preferences+JSON；升级走 drift；拒绝 isar（§1.4，有公开证据） |
| R2 | `flutter_tts` 离线声线不可用 / 参数平台相关 | 中 | 退化为「仅文本」，链路仍通；参数**待核实** |
| R3 | `speech_to_text` `onDevice` 离线可用性/权限 | 中 | 退化为「文本输入」；权限申请下沉派生应用；**待核实** |
| R4 | 真实供应商 API 参数/价格/授权未核实 | 中 | 底座不固化数值、不接 Key；接入前逐项核实 |
| R5 | 端侧 LLM 包稳定性/授权/包体积 | 中 | 不进 MVP，仅预留端口；**待核实** |
| R6 | 派生应用误把变现/合规写回底座 | 中 | §8.1/§8.3 约束 + §6.3 扩展文档 + 扩展点红线 |
| R7 | 共享偏好存大数据性能下降 | 低 | 参考 App 规模足够；大规模派生换 drift（§1.4） |
| R8 | 依赖在 Flutter 3.44.9 / Dart 3.12.2 下版本冲突 | 低–中 | 引入前核实 SDK 约束并锁版本（§4.4） |

---

## 10. 阶段 4 自检清单（逐项）

- [x] **目录结构与 base-rules 一致**：代码在 `flutter_project/`（`packages/foundation` + `lib/` + `l10n/` + `assets/`），文档在 `report/`（§3.2）。
- [x] **依赖策略明确**：白名单内 4 项零授权；例外逐项列理由/风险；ads/iap/isar 明确不纳入（§4）。
- [x] **数据存储方案明确**：默认 `shared_preferences+JSON`，升级 `drift`，拒绝 isar（有证据），经 `StorageService` 接口（§1.4 / §5.1）。
- [x] **八项能力抽象接口已定义**：§2 给出端口 Dart 接口 + 本地/真实互换机制；本地可跑通路径不依赖 Key。
- [x] **Riverpod 状态层级已设计**：L1–L4 Provider/Notifier + `AsyncValue` 三态（§5.2）。
- [x] **解锁机制状态机已设计**：C7/C8 locked/evaluating/unlocked 与变现解耦（§5.3）。
- [x] **扩展点已设计**：多人格派生矩阵 + 稳定/不建议改动清单 + 三类替换指南（§6）。
- [x] **模块迭代顺序已排定**：M1–M9 → 阶段 6–9，逐模块门禁（§7）。
- [x] **AI 约束指令初稿 + 风险台账**：§8 / §9。
- [x] **技术调研基于公开事实**：Flutter/Dart 版本、Isar 不兼容、包可用性均有依据；API/价格/延迟标「待核实」，无编造（§1）。
- [x] **未越界**：只写本文；未触碰 BRD/PRD/MRD/market/progress/log/代码；未做阶段 5 UI/UX 规范。

---

## 11. 阻塞 / 需用户授权 / 需转给用户的问题

**阻塞**：无。底座本地可跑通方案在零新增依赖、零授权下成立，阶段 6 可立即开工（M1 从 `packages/foundation` domain 起步）。

**需用户授权的新依赖清单**（均为可选增强/后置，不阻塞本地跑通）：
1. `drift`（+ `sqlite3`）—— 派生应用结构化存储升级。
2. `flutter_tts`（或 `speak`）—— 本地 TTS 播放增强。
3. `speech_to_text` —— 本地 ASR 增强（含 `RECORD_AUDIO` 权限）。
4. `path_provider` —— 记忆导出落盘（可选）。
5. 真实 API 网络客户端 / 供应商 SDK —— 真实语音适配器（后置，参数/价格待核实）。
6. 端侧 LLM（llama.cpp 类）—— 高级本地回复适配器（后置，待核实）。

**需总控转给用户的问题（≤3）**：
1. 是否授权引入 `flutter_tts` / `speech_to_text` 做本地语音的「可选增强」？（不授权则底座默认仅文本 + 脚本化，链路仍完整。）
2. 参考 App 范围取「全能力演示」还是「精简示例」？（影响 M4–M8 工作量与扩展文档深度；PRD §12 列为待确认。）
3. C6 习惯设定的字段完整集 / 触发条件语法 / 冲突优先级是否已有既定口径？（若无，底座按 PRD §3.6 默认定义 + 「待确认」落地。）

---

*本文为阶段 4 技术架构设计（底座版）。阶段 5 UI/UX 规范（Color Scheme / Typography / Spacing / 页面原型 / 全局兜底交互规范）另行产出；MRD 与 `report/market/` 为历史归档，未作为本文设计输入。*
