# UIUX — 情感陪伴应用底座（UI / UX 设计规范 · 阶段 5 · 底座版）

> 阶段 5 产物 · 作者：my-flutter-agent-arch · 日期：2026-11-26
> 输入：`report/BRD.md` v2.0 底座版、`report/PRD.md` v2.0 底座版、`report/ARCHITECTURE.md`（阶段 4）、`report/progress.json`（`foundation_pivot` / `foundation_decisions`）。
> **本文只做阶段 5（设计规范），不含任何实现代码；代码在阶段 6 落地。**
> **交付形态**：参考 App = **全能力演示**（8 项能力均有可操作界面，并完整展示如何派生恋人 / 保姆 / 老师 / 朋友等人格应用）。
> **已授权本地语音增强**：`flutter_tts`（本地 TTS）+ `speech_to_text`（端侧 ASR，含 `RECORD_AUDIO` 权限）；两者失败均降级、不阻塞全链路。
> **定位纪律**：底座不是上架产品。广告 / 内购 / 付费墙 / 合规年龄门 / 终端运营指标 / 社区运营均不在本文设计范围（见 §10）。

---

## 0. 设计总纲与强制约束

| 项 | 规范 |
|---|---|
| 主题管理 | 统一 `ThemeData` + `ColorScheme` + 自定义 `ThemeExtension`；**Widget 内禁止硬编码颜色/尺寸/字体**（base-rules §四） |
| 深浅色 | 浅色 / 深色两套完整语义色板，`ThemeData` 按系统亮度自动切换；派生应用可整体替换 |
| 状态呈现 | 一切异步统一 `AsyncValue<T>` 三态（loading / data / error）；经统一 `AppStateView<T>` 包裹渲染 |
| 触控热区 | 可点击元素 **≥44×44pt**；主按钮 48dp 高、图标按钮 48×48、列表行 ≥56dp、FAB 56dp |
| 国际化 | **en 默认、zh 次要**；所有可见文案走 ARB；缺键回退 en，绝不显示原始 key |
| 组件化 | 单 Widget 文件 ≤300 行；每页拆为 shell + 子 Widget（各页给出分解） |
| 无 Key 可演示 | 默认 `LocalAdapters`（脚本化回复 + 系统 TTS/ASR）；界面须显式呈现适配器状态，且不因缺 Key 失效 |
| 派生友好 | 颜色/字体/间距全部经 ThemeExtension 单点定义，派生应用替换一处即可换肤 |

> 核心体验目标：**开发者打开参考 App，5 分钟内能走通「选角色 → 说话 → 听回复 → 看记忆 → 切音色/语气/习惯 → 看解锁 → 读派生指南」全链路，且每一步都能看到自己接的是哪一层适配器。**

---

## 1. Color Scheme（浅色 + 深色）

### 1.1 设计语言

- 主色 = 沉静紫罗兰（信任 / 陪伴感，且足够中性适合开发者底座）；辅色 = 青绿（语音 / 活动信号）；第三色 = 琥珀（解锁 / 高亮提示）。
- 所有语义色以 Material 3 `ColorScheme` 承载；`success / warning / info` 等 M3 未覆盖的语义经 `FoundationSemanticColors extends ThemeExtension<FoundationSemanticColors>` 提供。
- 目标满足 WCAG AA（正文对比 ≥4.5:1、大字 / UI 组件 ≥3:1）；落地时用对比度工具逐对核验（具体测量值**待核实**，不在文档中编造比值）。

### 1.2 Material 语义色（Light / Dark）

| Token | Light HEX | Dark HEX | 用途 |
|---|---|---|---|
| `primary` | `#5B4BA8` | `#C2B6FF` | 主按钮、主行动、选中态、链接 |
| `onPrimary` | `#FFFFFF` | `#2A1C5E` | primary 上的文字/图标 |
| `primaryContainer` | `#E8E2FA` | `#3E306F` | 选中容器、能力卡高亮底、Chip 底 |
| `onPrimaryContainer` | `#3F2F86` | `#E8E2FA` | primaryContainer 上的文字 |
| `secondary` | `#2E7D78` | `#8FD8CC` | 语音活动、Listening 指示、次要点缀 |
| `onSecondary` | `#FFFFFF` | `#123B37` | secondary 上的文字 |
| `secondaryContainer` | `#D6EFEA` | `#1D4B46` | 语音状态条底、状态指示胶囊底 |
| `onSecondaryContainer` | `#15544F` | `#D6EFEA` | secondaryContainer 上的文字 |
| `tertiary` | `#9A6700` | `#F0C674` | 解锁 / 高亮徽标、真实适配器标识 |
| `onTertiary` | `#FFFFFF` | `#4A3400` | tertiary 上的文字 |
| `tertiaryContainer` | `#FFE7B3` | `#5C4200` | 解锁目标卡底、Remote 适配器 Chip 底 |
| `onTertiaryContainer` | `#6B4700` | `#FFE7B3` | tertiaryContainer 上的文字 |
| `background` | `#FBFAFE` | `#121118` | 页面背景 |
| `onBackground` | `#1B1A22` | `#E8E5F0` | 背景上的正文 |
| `surface` | `#FFFFFF` | `#1B1A22` | 卡片 / 弹层 / AppBar 底 |
| `onSurface` | `#1B1A22` | `#E8E5F0` | surface 上的正文 |
| `surfaceContainerLowest` | `#FFFFFF` | `#0C0B10` | 最底层容器 |
| `surfaceContainerLow` | `#F5F3FA` | `#16151D` | 输入框 / 分段控件底 |
| `surfaceContainer` | `#EFEDF6` | `#1E1D26` | 普通容器 / 列表分组底 |
| `surfaceContainerHigh` | `#E8E5F0` | `#282730` |  elevated 卡片 |
| `surfaceContainerHighest` | `#E1DEEA` | `#33323B` | 高对比容器 / 深色高度叠加 |
| `onSurfaceVariant` | `#49475A` | `#CAC7D8` | 次要文字、辅助说明、图标 |
| `error` | `#B3261E` | `#F2B8B5` | 错误态、校验失败、危险操作 |
| `onError` | `#FFFFFF` | `#601410` | error 上的文字 |
| `errorContainer` | `#F9DEDC` | `#8C1D18` | 错误横幅 / 错误态卡片底 |
| `onErrorContainer` | `#8C1D18` | `#F9DEDC` | errorContainer 上的文字 |
| `outline` | `#74738A` | `#9694AB` | 描边、分割线（强） |
| `outlineVariant` | `#E1DEEA` | `#49475A` | 描边（弱）、分隔线 |
| `shadow` | `#000000` | `#000000` | 阴影基色 |
| `scrim` | `#000000` | `#000000` | 模态遮罩 |
| `inverseSurface` | `#30303B` | `#E8E5F0` | Snackbar 底、反向surface |
| `inverseOnSurface` | `#F5F3FA` | `#30303B` | Snackbar 文字 |
| `inversePrimary` | `#C2B6FF` | `#5B4BA8` | 反向主色 |

### 1.3 扩展语义色（ThemeExtension：M3 未覆盖的语义）

| Token（FoundationSemanticColors） | Light HEX | Dark HEX | 用途 |
|---|---|---|---|
| `success` / `onSuccess` | `#1B7A4B` / `#FFFFFF` | `#7BD6A0` / `#0C3B26` | 能力「已跑通」状态、保存成功 |
| `successContainer` / `onSuccessContainer` | `#D7F5E4` / `#0E4B2C` | `#1B4C33` / `#D7F5E4` | 成功态胶囊底 / 文字 |
| `warning` / `onWarning` | `#9A6700` / `#FFFFFF` | `#F0C674` / `#4A3400` | 降级提示、配置失效、冲突跳过 |
| `warningContainer` / `onWarningContainer` | `#FFE7B3` / `#6B4700` | `#5C4200` / `#FFE7B3` | 警告横幅底 / 文字 |
| `info` / `onInfo` | `#2E5FA8` / `#FFFFFF` | `#9CC0FF` / `#16325E` | 机制说明、扩展点提示 |
| `infoContainer` / `onInfoContainer` | `#DBE9FF` / `#1B3F75` | `#25406E` / `#DBE9FF` | 信息卡底 / 文字 |

### 1.4 表达形式（声明草图，非实现代码）

```dart
// Assigned in app/theme.dart; no Color(0xFF...) literals inside widgets.
final lightColorScheme = ColorScheme(...);   // §1.2 Light column
final darkColorScheme  = ColorScheme(...);   // §1.2 Dark column

// Semantic tokens not covered by Material 3.
final class FoundationSemanticColors extends ThemeExtension<FoundationSemanticColors> {
  const FoundationSemanticColors({required this.success, required this.warning,
      required this.info, /* + on*/});
  final Color success, warning, info; // containers & on* omitted here for brevity
  @override
  FoundationSemanticColors copyWith({...});
  @override
  FoundationSemanticColors lerp(ThemeExtension<FoundationSemanticColors>? other, double t);
}
```

- 用法示例：`Theme.of(context).colorScheme.primary`、`Theme.of(context).extension<FoundationSemanticColors>()!.success`。
- **适配器状态配色复用现成语义**：Local = `primaryContainer`、`Remote` = `tertiaryContainer`、Degraded = `warningContainer`（不新增颜色）。

---

## 2. Typography（六级层级 + 换主题字体）

### 2.1 六级字号与参数

| 层级 | 代表样式 | 字号(sp) | 字重 | 行高(sp) | 字距 | 用途 |
|---|---|---|---|---|---|---|
| **Display** | displayLarge / Medium / Small | 57 / 45 / 36 | 400 | 64 / 52 / 44 | −0.25 / 0 / 0 | 扩展指南页大标题、能力总览 Hero（移动端降级为 headlineLarge） |
| **Headline** | headlineLarge / Medium / Small | 32 / 28 / 24 | 600 | 40 / 36 / 32 | 0 | 页面主标题、区块标题 |
| **Title** | titleLarge / Medium / Small | 22 / 16 / 14 | 600 | 28 / 24 / 20 | 0 / 0.15 / 0.1 | 卡片标题、对话框标题、列表主文本 |
| **Body** | bodyLarge / Medium / Small | 16 / 14 / 12 | 400 | 24 / 20 / 16 | 0.5 / 0.25 / 0.4 | 正文、会话气泡、表单值、说明文 |
| **Label** | labelLarge / Medium / Small | 14 / 12 / 11 | 500 | 20 / 16 / 16 | 0.1 / 0.5 / 0.5 | 按钮、Chip、Tab、输入标签 |
| **Caption** | caption（自定义扩展） | 11 | 400 | 16 | 0.3 | 时间戳、能力状态副文、脚注、ARB 回退说明 |

### 2.2 派生应用换字体（单点可替换）

```dart
// FoundationTypography is a ThemeExtension; derived apps set fontFamily in one place.
final class FoundationTypography extends ThemeExtension<FoundationTypography> {
  const FoundationTypography({required this.fontFamily});
  final String fontFamily; // default: system UI stack (no bundled asset in base)
}
```

- 底座**不内置字体资源**（零资产）；默认用系统 UI 字体栈，中文由系统 CJK 字体回退（具体字体随平台，**待核实**）。
- 派生应用可设自有 `fontFamily`（含自打包字体），`ThemeData.textTheme` 在 `app/theme.dart` 由上述六级参数 + 该 `fontFamily` 统一生成；页面只引用 `Theme.of(context).textTheme.*`。
- 长文本（扩展指南、示例协议）用 `bodyLarge`/`bodyMedium` + 行高 1.5，单行宽度 ≤640dp（避免过长行影响可读性）。

---

## 3. Spacing System（4dp 基准 / 圆角 / 阴影 / 栅格 / 热区）

### 3.1 间距刻度（基底 4dp）

| Token | 值 | 用途 |
|---|---|---|
| `spaceXs` | 4dp | 图标与文字间隙、徽标内边距 |
| `spaceSm` | 8dp | 紧密元素间距、Chip 内边距 |
| `spaceMd` | 12dp | 列表项内元素间距、栅格 gutter |
| `spaceLg` | 16dp | 页面左右安全边距、卡片内边距 |
| `spaceXl` | 24dp | 区块间距、卡片外边距 |
| `spaceXxl` | 32dp | 大区块分隔 |
| `spaceHuge` | 48dp | 空态上下留白、页面大段留白 |
| `spaceGiant` | 64dp | Hero / 扩展指南章节分隔 |

### 3.2 圆角与阴影

| Token | 值 | 用途 |
|---|---|---|
| `radiusSm` | 4dp | 小徽标、进度条 |
| `radiusMd` | 8dp | 输入框、按钮 |
| `radiusLg` | 12dp | 卡片、弹层 |
| `radiusXl` | 16dp | 底部抽屉、大卡片 |
| `radiusPill` | 28dp | Chip、状态胶囊、PersonaChip |
| `elevation0` | 无阴影 | 平面容器 |
| `elevation1` | blur 4 / offsetY 1 / `#0000001A` | 普通卡片、AppBar |
| `elevation2` | blur 8 / offsetY 2 / `#00000024` |  elevated 卡片、下拉菜单 |
| `elevation3` | blur 16 / offsetY 4 / `#0000002E` | 模态底部抽屉、FAB |

> 深色模式阴影以 `colorScheme.surfaceContainerHighest` 叠加表达（M3 做法），不直接用纯黑硬编码。

### 3.3 栅格与适配

- 手机：4 列栅格，左右边距 16dp，列间距 12dp；能力卡 2 列。
- 平板 / 桌面：`LayoutBuilder` 断点 ≥600dp 时内容最大宽 640dp 居中，能力卡 4 列；语音会话页 Transcript 区最大宽 720dp。
- 横竖屏切换不重建会话状态（Notifier 持有状态，Widget 仅渲染）。

### 3.4 触控热区

| 元素 | 最小尺寸 | 备注 |
|---|---|---|
| 图标按钮（返回 / 更多 / 导出 / 播放） | 48×48dp | 视觉可小于热区，热区用 `SizedBox` / `IconButton` 撑足 |
| 主 / 次按钮 | 高 48dp | 宽度按内容，最小 88dp |
| 列表行 / SettingRow | 高 ≥56dp | 整行可点 |
| Chip / PersonaChip | 高 ≥44dp | 横向可滚动，避免拥挤 |
| 麦克风主按钮（会话页） | 72×72dp | 高频主操作，大于最低热区 |

- 所有尺寸经 `FoundationSpacing extends ThemeExtension<FoundationSpacing>` 表达，禁止在 Widget 内写 `EdgeInsets.all(13)` 之类的魔法数。

---

## 4. 关键页面高保真原型（覆盖 PRD v2.0 全部 11 路由 + 协议占位页）

> 说明：以下为**线框 + 布局层次 + 组件分解 + 交互说明**，均为设计描述，不是代码。
> 通用约定：每页由 `AppScaffold`（AppBar + body + 可选 bottom）构成；异步区统一套 `AppStateView<T>`（见 §5.1）。
> 路由表对齐 PRD §4；`协议`页为底座提供的**示例占位 / 渲染机制**（见 §4.12），非合规文案。

### 4.1 路由 → 原型索引

| # | name | path | 本文节 | 重点 |
|---|---|---|---|---|
| 1 | capabilityOverview | `/` | §4.2 | 八能力入口 + 适配器状态 |
| 2 | voiceSession | `/session/:characterId` | §4.3 | **核心页**：状态指示 + 可打断 + 本地 TTS/ASR |
| 3 | characterList | `/characters` | §4.4 | 预设 + 自建 + 锁定态 |
| 4 | characterEditor | `/characters/create`、`/characters/:id/edit` | §4.5 | **重点**：六要素 + 扩展字段 + 人格预设 |
| 5 | voiceToneSettings | `/settings/voice-tone` | §4.6 | 音色 / 语气分离 |
| 6 | habitSettings | `/settings/habits` | §4.7 | 角色习惯 / 用户偏好习惯 |
| 7 | memorySpace | `/memory` | §4.8 | **重点**：查看 / 标记 / 导出 / 空间解锁 |
| 8 | unlockManagement | `/unlocks` | §4.9 | **重点**：C7 / C8 机制演示 |
| 9 | settings | `/settings` | §4.10 | 设置 + 适配器切换 |
| 10 | extensionGuide | `/extension-guide` | §4.11 | 二次开发者派生指南 |
| — | legal（示例占位） | `/legal` | §4.12 | 协议渲染机制占位 |
| 11 | notFound | `/404` | §4.13 | 兜底 |

### 4.2 能力总览 `/`

```
┌──────────────────────────────────────────────┐
│ AppBar  情感陪伴应用底座        [AdapterChip] ⋮ │
├──────────────────────────────────────────────┤
│ Hero  「把八项能力跑通」  subtitle: 参考实现 v2 │
│ ┌──────────────────────────────────────────┐ │
│ │ 适配器状态：● 本地（无需 Key）  [切换 →]   │ │
│ └──────────────────────────────────────────┘ │
│ 能力矩阵 (2列手机 / 4列宽屏)                    │
│ ┌──────────┐ ┌──────────┐                    │
│ │C1 语音交互│ │C2 音色   │  每项: 图标+名称+   │
│ │●已跑通   │ │●已跑通   │  一句说明+状态点     │
│ └──────────┘ └──────────┘                    │
│ ┌──────────┐ ┌──────────┐                    │
│ │C3 记忆   │ │C4 角色设定│                    │
│ └──────────┘ └──────────┘ ... C5–C8          │
│                                              │
│ [ 查看派生指南 → /extension-guide ]           │
└──────────────────────────────────────────────┘
```
- 组件分解：`OverviewPage`(shell) / `HeroBanner` / `AdapterStatusCard` / `CapabilityTile` / `CapabilityGrid`。
- 交互：点任一能力卡 → 对应路由（C1→会话需先选角色，跳 `/characters`；C7/C8→`/unlocks`）；点 AdapterChip → `/settings`。

### 4.3 语音会话页 `/session/:characterId`（核心页 · 重点）

**布局层次**（上→下：上下文条 / 会话记录 / 状态指示 / 控制坞）：

```
┌──────────────────────────────────────────────┐
│ AppBar  [角色名 ▾]  [AdapterChip]  [音色·语气] ⋮│
├──────────────────────────────────────────────┤
│ CharacterContextStrip                        │
│  (头像圆+名字+PersonaChip+语气/音色/习惯摘要，点→设置)│
├──────────────────────────────────────────────┤
│ TranscriptArea (Expanded, ListView)          │
│   角色气泡(左)  「...」  [▶] 12:30            │
│          用户气泡(右)  「...」       12:31     │
│   角色气泡(左)  「...」  [▶] 12:31            │
├──────────────────────────────────────────────┤
│ SessionStateIndicator                        │
│  ● 聆听中 / 处理中 / 回应中  ~~~波形~~~        │
│  [ audio: TTS● ASR● ]  ← 音频路径小标          │
├──────────────────────────────────────────────┤
│ ControlDock                                  │
│  [🎤 按住说话/点击切换]  [输入文本…] [发送]      │
│  speaking 时显示: [■ 打断]                     │
│  mic 被拒时: 顶部 PermissionBanner + 文本输入常驻 │
└──────────────────────────────────────────────┘
```

- **组件分解**（每个均 <300 行）：`SessionPage`(shell) / `CharacterContextStrip` / `TranscriptList` / `MessageBubble` / `SessionStateIndicator` / `ControlDock` / `MicPermissionBanner`。
- **状态指示与可打断**：对齐架构 §5.4 事件流 `idle→loading→listening→processing→speaking→done`；`listening` 显示 secondary 色波形脉冲，`processing` 显示进度，`speaking` 显示 primary 波形 + **打断按钮**（点击调用 `cancel()`，立即停止 TTS 并回到 `idle`，保留已生成文本）。
- **本地语音增强**：ASR 走 `speech_to_text`（含权限）；TTS 走 `flutter_tts`；两者不可用时自动降级为「文本输入 / 仅文本回复」并在状态区显示 `降级` 胶囊（§5.4），链路不中断。
- **交互流程**：点麦克风→申请权限→聆听（显示 partial 文本）→停止/超时→处理→回复气泡出现→TTS 播报→`remember()` 沉淀记忆（C3）→下一轮 `recall()` 取用。文本路径全程可用作为回退。
- **无记忆是正常态**：不显示空错误；状态区不提示「无记忆」（PRD §5.1）。
- 每个 `MessageBubble` 的播放按钮（▶）仅在 `audioRef != null` 时出现，热区 48×48。

### 4.4 角色列表 `/characters`

```
┌──────────────────────────────────────────────┐
│ AppBar  角色  [搜索]                    [＋ FAB]│
├──────────────────────────────────────────────┤
│ 人格筛选: [全部][恋人][保姆][老师][朋友][原创]    │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │(头像) 小雨   [恋人]  [🔒锁定] 音色·温柔     │ │
│ │        亲密关系口吻 / 自我修正已启用        │ │
│ └──────────────────────────────────────────┘ │
│ ┌──────────────────────────────────────────┐ │
│ │(头像) 园丁   [保姆]         音色·活泼  [▶进入]│ │
│ └──────────────────────────────────────────┘ │
│ 空态: 「还没有角色」 + [新建角色]               │
└──────────────────────────────────────────────┘
```
- 组件：`CharacterListPage` / `PersonaFilterChips` / `CharacterTile` / `EmptyCharactersView`。
- 交互：点角色→若 unlocked 进 `/session/:id`，若 locked 弹「查看解锁条件」→`/unlocks`；长按需二次确认删除（PRD §3.4）；FAB→`/characters/create`。

### 4.5 角色编辑器 `/characters/create`、`/characters/:id/edit`（重点）

```
┌──────────────────────────────────────────────┐
│ AppBar  [← 返回]  新建角色   [保存]             │
├──────────────────────────────────────────────┤
│ 人格预设 (PersonaChip 横滑，选中即填默认值)      │
│  [恋人][保姆][老师][朋友][原创]                 │
├──────────────────────────────────────────────┤
│ (头像占位圆，主题 primary  initials)            │
│ 姓名  [________________]                       │
│ 性格  [________________]                       │
│ 口吻  [________________]                       │
│ 背景故事 [________________________]            │
│ 关系设定 [________________________]            │
│ 目标   [________________]                      │
│ 禁忌   [________________]                      │
├──────────────────────────────────────────────┤
│ ▸ 派生应用扩展字段 (extendedFields: N) [只读预览]│
│ 音色/语气: 系统默认·温柔  [去设置 →]             │
│ 习惯:     0 条             [去设置 →]           │
│ 解锁条件: 始终解锁(示例)   [去管理 →]            │
├──────────────────────────────────────────────┤
│ [            保存角色            ] (sticky)     │
└──────────────────────────────────────────────┘
```
- 组件：`CharacterEditorPage` / `PersonaPresetSelector` / `SixElementForm` / `ExtendedFieldsPreview` / `LinkedSettingsRow` / `StickySaveBar`。
- 交互：选 PersonaChip → 预填六要素默认值（派生应用可改预设）；字段就地校验（必填缺失标红并保留草稿）；保存失败 Snackbar + 保留草稿；退出有未保存改动→二次确认。
- `extendedFields` 在底座为**只读 JSON 预览**（派生应用替换为自有表单，属稳定扩展点，架构 §6.2）。
- create / edit 共用同一 Widget，按 `characterId` 是否有值切换初始状态。

### 4.6 音色与语气设定 `/settings/voice-tone`

```
┌──────────────────────────────────────────────┐
│ AppBar  音色与语气  [← 角色名]                  │
├──────────────────────────────────────────────┤
│ [ 音色 ]  [ 语气 ]   ← Tab                     │
├──────────────────────────────────────────────┤
│ 音色页:                                       │
│  声线: [系统默认 ▾] (可用声线由 flutter_tts 枚举,待核实)│
│  语速  ───●────  音高 ──●───                    │
│  [▶ 试听]                                      │
│  ⓘ 音色绑定到角色，与语气独立存储                │
│ 语气页:                                       │
│  [温柔][活泼][严肃][关怀][讲解][自定义…]         │
│  语气参数 ──●────                              │
│  ⓘ 切换即时生效并持久化，影响回复风格            │
└──────────────────────────────────────────────┘
```
- 组件：`VoiceToneSettingsPage` / `VoiceToneTabs` / `TimbreForm` / `ToneForm` / `PreviewButton` / `SeparationInfoCard`。
- 交互：切换/试听即时生效；配置无效→回退默认 + warning 提示（§5.4）；系统声线列表可用性**待核实**。

### 4.7 习惯设定 `/settings/habits`

```
┌──────────────────────────────────────────────┐
│ AppBar  习惯设定 [← 角色名]                     │
├──────────────────────────────────────────────┤
│ 角色习惯（口癖 / 行为习惯）       [＋ 添加]       │
│  ┌────────────────────────────────────────┐  │
│  │「每句末尾带语气词」 触发:—  [编辑][删除]    │  │
│  └────────────────────────────────────────┘  │
│ 用户偏好习惯（同步至 C3 记忆）    [＋ 添加]       │
│  ┌────────────────────────────────────────┐  │
│  │ 称呼: 小名 / 回避话题: 政治  [编辑][删除]    │  │
│  └────────────────────────────────────────┘  │
│ ⚠ 冲突项已跳过（优先级低）— 提示条               │
│ [            保存             ]               │
└──────────────────────────────────────────────┘
```
- 组件：`HabitSettingsPage` / `HabitSection` / `HabitItemTile` / `ConflictBanner`。
- 交互：添加/编辑/删除；冲突→跳过并提示（错误态），不影响其余条目；用户偏好习惯保存时同步写入 C3 记忆；字段完整集 / 触发语法 / 冲突优先级**待确认**（按 PRD §3.6 默认定义落地）。

### 4.8 记忆空间页 `/memory`（重点）

**布局层次**：空间标签栏 / 过滤行 / 摘要条 / 记忆列表 / 导出入口。

```
┌──────────────────────────────────────────────┐
│ AppBar  记忆空间      [导出 ↗]  ⋮              │
├──────────────────────────────────────────────┤
│ 空间标签: [默认空间][🔒 亲密空间][＋]           │
├──────────────────────────────────────────────┤
│ 分类: [全部][用户事实][关系][情绪][历史][角色经历]│
│ [🔍 搜索]  [状态: 全部▾]                       │
│ 摘要: 当前空间 · 共 N 条 (容量 M)               │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │[用户事实] 用户喜欢喝咖啡  12:30  [⋯]      │ │
│ │ 来源: 会话 #12   ●有效                    │ │
│ └──────────────────────────────────────────┘ │
│ ┌──────────────────────────────────────────┐ │
│ │[关系状态] 与角色是朋友 ○过时  [标记/修正]   │ │
│ └──────────────────────────────────────────┘ │
│ 空态: 「还没有记忆，去聊几句」 + [开始对话 →]     │
├──────────────────────────────────────────────┤
│ 导出: 底部抽屉 选择范围(全部/当前空间) → [生成]   │
└──────────────────────────────────────────────┘
```
- 组件：`MemorySpacePage` / `SpaceTabs` / `MemoryFilterRow` / `MemorySummaryStrip` / `MemoryItemTile` / `MemoryExportSheet` / `EmptyMemoryView`。
- 交互：
  - 五类分类筛选固定（架构 §5.1 不建议改动）；点 tile 溢出菜单→「标记过时 / 自我修正 / 删除」。
  - 锁定空间：显示 lock 图标 + 只读/隐藏（按 `defaultPolicy`），点「查看解锁条件」→`/unlocks`；不越权解锁。
  - 导出：底部抽屉选范围→生成中（内联 loading）→成功提供「复制 JSON / 保存文件（需 path_provider，可选）」；失败显示 AppErrorView + 重试，**本地数据不丢**（§5.4）。
- 组件分解确保每文件 <300 行（列表项、过滤、导出抽屉各自独立）。

### 4.9 解锁管理页 `/unlocks`（重点）

**布局层次**：分段 Tab / 目标列表 / 详情抽屉 / 演示开关。

```
┌──────────────────────────────────────────────┐
│ AppBar  解锁管理  [ⓘ 机制说明]                 │
├──────────────────────────────────────────────┤
│ [ 角色解锁 ]  [ 记忆空间解锁 ]   ← 分段 Tab      │
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │
│ │ 小雨(角色)        [●已解锁]   [查看详情]     │ │
│ │ 条件: 始终解锁(示例)                       │ │
│ └──────────────────────────────────────────┘ │
│ ┌──────────────────────────────────────────┐ │
│ │ 亲密空间(空间)    [🔒锁定]   [查看详情]     │ │
│ │ 条件: 可配置条件(由派生应用注入)            │ │
│ └──────────────────────────────────────────┘ │
│ 详情抽屉:                                     │
│  当前状态: locked → evaluating → unlocked      │
│  条件说明: alwaysLocked / predicate(描述)      │
│  [演示开关] 满足条件 ⇄ 不满足条件 (仅演示用)     │
│  ⓘ 底座不实现计费；条件来源由派生应用注入        │
└──────────────────────────────────────────────┘
```
- 组件：`UnlockManagementPage` / `UnlockSegmentTabs` / `UnlockTargetTile` / `UnlockDetailSheet` / `ConditionDescription` / `DemoConditionToggle`。
- 交互：点目标→详情抽屉 showing 状态与抽象条件说明；`evaluating` 显示进度；读取失败→错误条 + 按锁定处理；**「演示开关」仅切换抽象条件以演示状态机，不涉及任何付费 / 计费 UI**。
- 明确**无付费墙 / 无购买按钮 / 无价格展示**（合规 / 变现下沉派生应用，§10）。

### 4.10 设置页 `/settings`

```
┌──────────────────────────────────────────────┐
│ AppBar  设置                                  │
├──────────────────────────────────────────────┤
│ 语言       [English ▾] (en 默认 / zh 次要)     │
│ 适配器     [本地 ◉] [真实(示例骨架) ○]          │
│           ⓘ 真实适配器需派生应用接入，底座不接 Key│
│ 默认人格预设 [恋人▾]                           │
│ ─────────────────────────────────────────── │
│ [ 查看扩展点说明 → /extension-guide ]          │
│ [ 示例协议 /legal ]                           │
│ ─────────────────────────────────────────── │
│ [⚠ 一键彻底删除本地数据]  → 二次确认对话框       │
│ 关于: 参考实现 v2 · Flutter 3.44.9             │
└──────────────────────────────────────────────┘
```
- 组件：`SettingsPage` / `SettingRow` / `AdapterModeSelector` / `ConfirmDeleteDialog`。
- 交互：切 `adapterMode` → 覆盖 `adapterBundleProvider`（架构 §2.4），上层不变；切真实失败→降级本地 + 提示（§5.4）；删除→二次确认后清空集合 + 设置（架构 §5.1）。**不出现广告 / 内购开关**。

### 4.11 扩展点说明页 `/extension-guide`（二次开发者核心页）

```
┌──────────────────────────────────────────────┐
│ AppBar  派生指南                               │
├──────────────────────────────────────────────┤
│ Hero: 从底座派生你的应用                        │
│ ① 交付结构: foundation 包 + 参考 App            │
│ ② 八能力 → 端口映射表 (C1..C8 ↔ *Port)          │
│ ③ 稳定扩展点 ✅ / 不建议改动 ⛔ (对照架构§6.2)    │
│ ④ 派生四步:                                    │
│    配置人格预设 → 选交互策略 → 换主题/界面 → 接变现条件│
│ ⑤ 示例人格配置 (文本片段, 可复制):               │
│    恋人 / 保姆 / 老师 / 朋友 各一段 personaType+预设│
│ ⑥ 入口: 引用 foundation.dart (barrel)           │
└──────────────────────────────────────────────┘
```
- 组件：`ExtensionGuidePage` / `GuideSection` / `CapabilityPortTable` / `ExtensionPointList` / `PersonaExampleCard` / `CodeEntryHint`。
- **这是底座特性的主要 UI 表达**：把「抽象端口 / 适配器可插拔 / 稳定接缝 / 多人格派生」可视化给二次开发者；示例人格以结构化文本卡呈现（恋人=亲密口吻+口癖，保姆=关怀+任务式策略，老师=讲解+教学式策略，朋友=共情+陪伴式策略），与架构 §6.1 一致。

### 4.12 协议占位页 `/legal`

- 底座提供**长文本渲染机制**：按语言从独立 JSON 读取（非 ARB），App 内原生渲染，无外部跳转（base-rules module-rules）。
- 页面内容仅为**示例占位文案**，明确标注「具体合规文案由派生应用编写」。底座不写隐私政策 / 用户协议实质内容，不做合规年龄门。

### 4.13 404 `/404`

- `AppErrorView`：图标 + 「页面不存在」+ [返回首页]，全部走 ARB（§5）。

---

## 5. 全局兜底交互规范

### 5.1 统一兜底组件（位于 `shared/widgets/`）

| 组件 | 职责 |
|---|---|
| `AppStateView<T>` | 包裹 `AsyncValue<T>`：loading→`AppLoadingView`；error→`AppErrorView`；data→child；空数据→`AppEmptyView` |
| `AppLoadingView` | 骨架屏（列表 / 卡片）或中心进度；首屏关键元素优先渲染 |
| `AppEmptyView` | 引导性空态：插画位 + 说明 + 1 个主行动按钮 |
| `AppErrorView` | 错误图标 + 可理解原因（非原始异常码）+ [重试] / [返回] |
| `AppBanner` | 页面顶部非阻断提示（降级 / 网络 / 权限），带关闭与行动 |
| `AppSnackBar` | 轻量操作反馈（保存成功 / 失败），基于 `inverseSurface` |
| `AdapterStatusChip` | 本地 / 真实 / 降级三态标识（复用语义色，§1.4） |

### 5.2 状态 → 呈现 → ARB → 下一步（全表）

| 状态 | 触发 | 呈现 | ARB key（示例） | 下一步操作 | 降级行为 |
|---|---|---|---|---|---|
| 加载 | 任何 async 进行中 | `AppLoadingView`（骨架） | `fallback.loading` | 等待（可取消则返回） | 首屏优先渲染 |
| 空态（无角色） | characters 空 | `AppEmptyView` | `fallback.empty.characters` | [新建角色] | 不显示空白页 |
| 空态（无记忆） | memories 空 | `AppEmptyView` | `fallback.empty.memories` | [开始对话] | 会话页无记忆为正常态，不报错 |
| 空态（无空间/无消息） | 对应集合空 | `AppEmptyView` | `fallback.empty.spaces` / `fallback.empty.messages` | 对应主行动 | 同上 |
| 一般错误 | 读写 / 解析失败 | `AppErrorView` 或 Snackbar | `fallback.error.generic` | [重试] / [返回] | 不崩溃、布局不破坏 |
| 网络异常 | 网络不可用 | `AppBanner`（info/warning）+ 保留本地数据 | `fallback.network.unavailable` | [重试] | 使用本地数据继续 |
| 本地适配器失败 | 脚本/系统能力异常 | `AppBanner` + 状态区「降级」胶囊 | `fallback.adapter.localFailed` | [重试] / 改用文本 | 降级文本交互，链路不中断 |
| 真实适配器失败 | 真实 API 抛错 | `AppBanner`「已切换到本地实现」 | `fallback.adapter.remoteFailed` | [重试连接] | 切回 `LocalAdapters`（架构 §2.4） |
| 麦克风权限拒绝 | `requestPermission` 返回 false | `MicPermissionBanner` + 文本输入常驻 | `fallback.permission.microphoneDenied` | [去设置]（系统）/ 直接打字 | 走文本输入路径 |
| 解锁未达成 | 条件不满足 / 读取失败 | 锁定态视图 + 条件说明 | `fallback.unlock.locked` | [查看解锁条件] | 按锁定处理，不越权、不丢数据 |
| 导出失败 | 序列化 / 写文件失败 | `AppErrorView` + 重试 | `fallback.export.failed` | [重试] | 本地数据不丢 |
| 配置失效（音色/语气/习惯） | 无效配置 | Snackbar + 回退默认 | `fallback.config.invalid` | [去设置] | 回退默认，会话继续 |

- **统一原则**：不崩溃、不白屏、不破坏布局、不丢数据；每个失败态都有明确「下一步」。
- 网络异常 / 真实适配器失败属**增强路径**；底座默认本地路径不依赖网络，因此这些态主要服务派生应用接入真实适配器后的演示。

### 5.3 ARB 规范（en 默认、zh 次要）

| key | en | zh |
|---|---|---|
| `fallback.loading` | Loading… | 加载中… |
| `fallback.empty.characters` | No characters yet. Create one to start. | 还没有角色，新建一个开始吧 |
| `fallback.empty.memories` | No memories yet. Chat a little to build them. | 还没有记忆，聊几句沉淀记忆吧 |
| `fallback.error.generic` | Something went wrong. Please retry. | 出错了，请重试 |
| `fallback.network.unavailable` | Network unavailable — using local data. | 网络不可用，正在使用本地数据 |
| `fallback.adapter.remoteFailed` | Switched to the local implementation. | 已切换到本地实现 |
| `fallback.permission.microphoneDenied` | Mic access denied. You can still type. | 麦克风权限被拒绝，仍可文字输入 |
| `fallback.unlock.locked` | Locked. View unlock conditions. | 未解锁，查看解锁条件 |
| `fallback.export.failed` | Export failed. Your local data is safe. | 导出失败，本地数据未丢失 |
| `capability.voiceSession` | Voice Session | 语音会话 |
| `persona.lover` | Lover | 恋人 |
| `adapter.local` | Local (no key needed) | 本地（无需 Key） |

- 命名约定：`fallback.*` / `page.*` / `capability.*` / `persona.*` / `adapter.*` / `common.*`。
- 缺键回退 en，绝不显示原始 key；含参数的文案用 ICU 占位（如 `{count}`）。
- 长文本（示例协议）不走 ARB，走独立 JSON（§4.12）。

---

## 6. 底座特性 UI 表达

1. **适配器状态可视化**：`AdapterStatusChip` 在总览 / 会话 / 设置三处常驻——Local（`primaryContainer`，「本地 · 无需 Key」）、Remote（`tertiaryContainer`，「真实适配器」）、Degraded（`warningContainer`，「已降级」）。会话页状态区附 `audio: TTS● ASR●` 小标，直观显示当前走了哪些增强能力。
2. **扩展点说明页**：`/extension-guide`（§4.11）是面向二次开发者的主界面，把端口映射、稳定接缝、派生四步、多人格示例全部可视化。
3. **多人格预设选择与切换**：角色编辑器 `PersonaPresetSelector`（§4.5）与角色列表 `PersonaFilterChips`（§4.4）提供恋人 / 保姆 / 老师 / 朋友 / 原创五种预设 chip；选中即预填默认六要素、语气、习惯与交互策略，并即时显示预览摘要，使「派生不同人格」可被直接演示。
4. **机制可视化**：解锁管理页的「演示开关」（§4.9）让开发者无需变现即可看到 `locked→evaluating→unlocked` 状态机；记忆空间页的锁定空间展示 `defaultPolicy` 行为（只读 / 隐藏）。

---

## 7. 无障碍与适配（WCAG 导向）

- 语义标签：所有图标按钮提供 `tooltip` / `Semantics(label:)`；会话气泡含角色与时间戳语义。
- 动态字体：字号随系统文本缩放（`MediaQuery.textScalerOf`），布局用 `Wrap` / `Expanded` 避免溢出。
- 焦点与导航：键盘 / 遥控器可达主操作；焦点态用 `outline` 描边（≥3:1）。
- 动效：波形脉冲等装饰性动画尊重 `MediaQuery.disableAnimations`；无闪烁诱发光敏内容。
- 对比度：正文 ≥4.5:1、大字 / UI ≥3:1（落地核验，见 §1.1）。

---

## 8. 与架构 / PRD 一致性核对

| 约束 | 来源 | 本文落实 |
|---|---|---|
| 11 条路由 + 三态 | PRD §4 | §4.1 全覆盖；每页 `AppStateView` 三态（§5.1） |
| 会话状态机 + 可打断 | 架构 §5.4 | §4.3 状态指示 + 打断按钮 |
| 解锁状态机 + 变现解耦 | 架构 §5.3 / PRD §3.7–3.8 | §4.9 演示开关，无付费 UI |
| 五类记忆 + 空间归属 + 导出 | 架构 §5.1 / PRD §3.3 | §4.8 分类筛选 + 空间标签 + 导出抽屉 |
| 音色 / 语气分离 | 架构 §1.3 / PRD §3.2,3.5 | §4.6 双 Tab + 分离说明卡 |
| 多人格派生 | 架构 §6.1 / PRD §9.1 | §4.5/§4.11 预设 chip 与示例配置 |
| 适配器可插拔 + 降级 | 架构 §2.4 / PRD §8 | §4.10 切换 + §5.2 降级态 |
| 中英 ARB + 缺键回退 | PRD §11 | §5.3 |
| 触控 ≥44×44pt / ThemeData / 单 Widget ≤300 行 | base-rules | §3.4 / §1.4 / 各页组件分解 |

---

## 9. 阶段 5 自检清单（逐项）

- [x] **Color Scheme 已定义（浅色 / 深色）**：§1 两套完整语义色板（含 primary/secondary/background/surface/on*/error/success/warning/outline 等），每色 HEX + 用途，全部经 `ThemeData`/`ColorScheme`/`ThemeExtension` 表达，禁止 Widget 硬编码。
- [x] **Typography 字体层级已定义**：§2 六级（display/headline/title/body/label/caption）含字重 / 行高 / 字距，且支持派生应用换主题字体（`FoundationTypography`）。
- [x] **Spacing 间距系统已定义**：§3 4dp 基准刻度、圆角、阴影、栅格、热区 ≥44×44pt。
- [x] **全局兜底交互规范覆盖**：§5 覆盖加载 / 空 / 错误 / 网络异常 / 本地适配器失败降级 / 真实适配器失败降级 / 麦克风权限拒绝 / 解锁未达成 / 导出失败，全部走 ARB（en 默认、zh 次要），不白屏 / 不崩溃 / 有下一步。
- [x] **关键页面原型已输出**：§4 覆盖 PRD v2.0 全部 11 路由 + 协议占位页；语音会话 / 记忆空间 / 角色编辑器 / 解锁管理四页给出布局层次、组件分解与交互说明。
- [x] **底座特性 UI 表达**：§6 适配器状态可视化 + 扩展点说明页 + 多人格预设切换。
- [x] **明确不设计**：§10 列出广告 / 内购 / 付费墙 / 合规年龄门 / 终端运营指标 / 社区运营。
- [x] **未越界**：只写 `report/UIUX.md`；未触碰 BRD / PRD / ARCHITECTURE / MRD / market/\*\* / progress.json / log.md / 代码；未跑阶段 6。

---

## 10. 明确不设计（下沉派生应用，本文不产出）

- ❌ 广告位 / 内购 / 订阅 / 付费墙 / 价格展示 / Key 完成率漏斗
- ❌ 合规年龄门 / 隐私政策与用户协议实质文案 / Data safety / 内容护栏 / 举报入口
- ❌ 终端运营指标（留存 / 回访）/ 社区运营 / 具体人格内容运营的尺度与边界策略
- ❌ 任何具体音色内容资源、真实供应商 Key 输入界面（底座只留适配器接缝）

---

## 11. 阻塞 / 需总控转给用户的问题

**阻塞**：无。设计规范已可支撑阶段 6 按架构 M3/M4 落地 ThemeData、组件与页面骨架。

**需总控转给用户的问题（≤3）**：
1. 默认主题色是否采用本方案的「紫罗兰主色 + 青绿辅色 + 琥珀点缀」？（派生应用可整体替换 ThemeData，此处仅定参考 App 默认观感。）
2. 语音会话页麦克风交互取「点击切换（tap-to-toggle）」还是「按住说话（push-to-talk）」？本方案默认**点击切换 + 文本输入常驻回退**（更利于无 Key 演示与无障碍）。
3. 解锁管理页是否保留「演示用条件切换开关」？（本方案建议保留：仅切换抽象条件演示状态机，不涉及任何计费，便于二次开发者理解机制。）

---

*本文为阶段 5 UI/UX 设计规范（底座版）。阶段 6 将按 `ARCHITECTURE.md` 的 M3/M4 顺序落地 ThemeData、通用组件与页面骨架；MRD 与 `report/market/` 为历史归档，未作为本文设计输入。*
