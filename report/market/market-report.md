# 市场调研：语音大模型 Agent App（Flutter / Android / BYOK / 双链路）

- 调研日期：2026-11-26
- 目标市场：Android 先发；中文 + 英文起步；全球（Google Play）；用户自填 Key（BYOK），无自建后端
- 数据来源类型：免费公开数据（官方文档、Play/F-Droid/GitHub 页面、行业横评、Reddit 一线开发者长帖）
- 置信度：**中**（需求信号与延迟/打断痛点证据强；竞品数据多为公开页面，未能逐条抓取 300 条 Play 评论；市场数字多为第三方报告转引，口径不一）
- 结论：**有条件 Go（评分 56 / 100）** — 总分落在 55-69 区间，按 skill 规则需先做 2 个验证动作再进 L2；且**端到端供应商与"BYOK 无后端"的冲突**必须由用户拍板（见待决点 D1/D2）

> ⚠️ 本报告刻意呈现正反两面。这不是一个"没人做过的蓝海"：消费端有豆包/ChatGPT/Gemini 三座大山，BYOK 工具端有 Maskan/Aide/BetterAIChat 等一批开源竞品。真正的楔子是"双链路可切换 + 模板化 system prompt/workflow + BYOK 直连"这个组合，而不是任何单点。

---

## 1. 一句话结论

对 **愿意自付 API 费用、要自定义 system prompt/音色/工具开关的开发者与高级用户**，做 **一款 Android 上的 BYOK 语音 Agent App**，用 **级联与端到端双链路可切换 + 预设模板/参数配置（非节点编辑器）** 切入；
预计 **8-14 周**（含双链路与 BYOK 配置，高于普通工具 App），**MVP 不收费（用户自付 Key）**，首年目标 **保守：验证 30-50 名活跃自付用户 + 完成 Play 12×14 门槛**（`estimate`，非收入承诺）。

---

## 2. 市场定义

- **人群**：不是"所有人"。第一层是愿意填 Key、理解 token 计费的开发者/极客与高级用户；第二层是做语音 Demo/调试的开发者；第三层是企业/客服（目前证据最弱，排期最远）。普通"日常助手"用户被豆包/ChatGPT 免费产品充分满足，且不会填 Key [judgment，依据 S23/S24/S29/S30]。
- **场景**：① 在手机上用一个 App 试不同语音模型/链路的延迟与效果；② 改 system prompt/角色/音色/语言后立刻用语音对话验证；③ 无后端、不托管数据，Key 不出本机。
- **替代方案（现在怎么解决）**：
  1. **消费级免费语音助手**（豆包、ChatGPT Voice、Gemini Live、元宝、讯飞星火）——零配置、免费，但没有自定义 system prompt、没有 BYOK、链路不可选 [S10][S12][S29][S40]。
  2. **开源 BYOK 文本客户端 + 语音拼装**（Maskan、miniichat、BetterAIChat、VoxPen、speak-gpt）——有 system prompt/多 provider/本地加密，但语音多为级联 STT→LLM→TTS 或仅语音输入，缺端到端实时链路 [S23][S25][S26][S27][S28]。
  3. **开发者 CLI/Web 工具或自建服务**（Retell/Vapi/Dograh/Pipecat）——功能强但要在服务器/网页跑，不是"手机上随手调"的 App [S14][S21]。
- **品类/分类**：Google Play → Tools / Productivity / Education（语音 AI 助手）；BYOK 属性使其更接近开发者工具而非大众娱乐。

---

## 3. 需求证据（≥3 个独立信号）

| # | 信号 | 证据 | 来源 | 日期 | 强度 |
|---|---|---|---|---|---|
| 1 | **行业需求（第三方报告）** | AI voice agents 市场 2025 约 $2.5B、2026 约 $3.5B，2033 约 $35.2B，CAGR ~39%；另一家给 2026 $5.10B、2036 $43.83B、CAGR 24%。口径差 1.5-2 倍，但都指向高增长 | Grand View Research 转引 [S31]；Meticulous [S32] | 2026-11-07 / 2026-10-05 | 中强（口径不一，且主要是 B2B 呼叫中心，不等于消费级 App 市场） |
| 2 | **一线开发者痛点（社群）** | 9+ 条 Reddit 长帖反复出现同一组问题：延迟、VAD/打断、长 system prompt 拖慢、工具调用 5s、成本；多人明确使用 BYOK 并"keep control of keys and costs" | r/VoiceAutomationAI [S14][S17]、r/AI_Agents [S15][S20][S22]、r/speechtech [S16]、r/voiceagents [S18]、r/LLMDevs [S19]、r/AIVoice_Agents [S21] | 2026-02 ~ 2026-11 | 强（真实部署数据，非营销） |
| 3 | **竞品侧验证（已有付费意愿）** | Aide（Play）把语音输入+流式 TTS 放在 $9.99 一次性 Pro 层；Character.AI 用订阅解除通话次数限制；消费端免费但用通话做留存 | XDA [S24]、The Eliza Report [S30] | 2026-04-23 / 2026-10-12 | 中（证明语音功能可变现，但金额不大、且反订阅情绪存在） |
| 4 | **技术供给侧成熟** | 2025-08 OpenAI Realtime GA、2026-09 Gemini 3.8 Live Stable、2026-07 GPT-Live GA，端到端全双工 API 已可调用；级联 ASR/LLM/TTS 各家 BYOK 均可 | [S1][S3][S5][S7] | 2026-10 ~ 2026-11 | 强（供给侧就绪，降低工程不确定性） |
| 5 | **BYOK 品类存在** | F-Droid Maskan 11 provider + 12 system prompt 预设 + 设备 Keystore 加密；多个 GitHub BYOK 客户端活跃 | F-Droid [S23]、GitHub [S25][S26][S27][S28] | 2026-04 ~ 2026-11 | 中强（品类被验证，同时意味着竞争） |

**反信号（必须写）**：
- 消费端已被免费、体验成熟的产品占满，且它们都在 2026 年补齐了全双工 [S12][S13]：一个需要用户填 Key 的 App **对普通用户没有明显优势**。
- BYOK 客户端赛道拥挤且多为 MIT/GPL 开源免费 [S23][S25][S26][S28]：付费转化空间被开源压低。
- 市场规模报告主要计的是企业呼叫中心/客服（inbound 占 52.1% 收入 [S32] 之外的口径，见 [S31][S33]），**不能直接当作消费级 App 的 TAM**。
- 端到端 API 官方均推荐生产环境用 ephemeral token 而非裸 Key [S1][S6]，"BYOK 无后端 + 端到端直连"存在安全与合规张力。

---

## 4. 市场规模（TAM / SAM / SOM）

> 全部为 `estimate`，方法为自下而上；**不把第三方报告的 B2B 数字直接当成本 App 的 TAM**。

- **TAM**：[estimate] AI voice agent 软件市场 2026 $3.5B-$5.1B（第三方报告 [S31][S32]，均为转引，误差：口径差 1.5-2 倍）。但本 App 可触达的是其中"移动端、BYOK、个人/小团队"这部分，**远小于该数字**。
- **SAM**：[estimate] 全球 Android 上愿意自填 Key 的开发者+高级用户。方法：以 BYOK 开源客户端（Maskan/Aide/BetterAIChat 等）的公开 star/下载/评论量级作代理，量级约 **数万至数十万**活跃用户；误差 5-10 倍（公开数据不完整）。**中文市场额外受"能否访问 OpenAI/Google API"限制**，实际可达人群更小。
- **SOM（12-24 个月）**：[estimate] 保守 **30-500 名活跃自付 Key 用户**；方法：以同类新 BYOK 工具在 Play 的评论增长速度类比；误差 5-10 倍。**不构成收入承诺**（MVP 不收费，App 无抽成）。
- 结论：市场增长是真的，但**本 App 的可达市场是细分中的细分**；不要用"百亿美元市场"给这个 App 背书。

---

## 5. 竞品格局（≥8 款，详见 competitors.csv）

### 分层

- **头部（消费端，不可撼动）**：豆包语音通话（Seeduplex，宣称 80ms、97.3% 打断修正 [S11]）、ChatGPT Voice / GPT-Live（全双工 + 后台 GPT-5.5 推理 [S12]）、Gemini Live（多模态、70 语种、屏幕共享 [S6][S8]）、讯飞星火（方言/专业词 [S40]）、腾讯元宝（微信生态 [S42]）。
- **腰部（BYOK 工具，功能最接近）**：Maskan（11 provider + 12 prompt 预设 + 语音 STT/朗读 [S23]）、Aide（BYOK + 自定义 system prompt + 语音 Pro + 设备工具 [S24]）、BetterAIChat（Agent 配置束 + 语音助手 + 设备工具 [S25]）、speak-gpt（语音输入 + system message + function calling [S28]）。
- **长尾/细分**：miniichat（纯文本，11 预设 + prompt 变量 [S26]）、VoxPen（语音键盘，仅 2 权限 [S27]）、Character.AI（角色语音通话，Play 2.2 分 / 244 万评论、18+ [S30]）、通义千问 Qwen-Audio-3.0-Realtime（模型层，工具调用强 [S11]）、火山引擎豆包 S2S API（供应商层 [S10]）。

### 关键功能矩阵（只列影响购买决策的项）

| 维度 | 豆包/ChatGPT/Gemini | Maskan/Aide/BetterAIChat | **本 App 目标** |
|---|---|---|---|
| 端到端实时语音（全双工/可打断） | ✅（已是标配） | ❌（多为级联 STT→LLM→TTS 或仅语音输入） | ✅ **双链路可切换** |
| 自定义 system prompt | ❌（固定人设/角色） | ✅（预设+编辑） | ✅ 预设模板 + 参数 |
| BYOK / 无后端 | ❌（厂商托管） | ✅（本地 Keystore 加密） | ✅ |
| 多 provider 直连 | ❌ | ✅（OpenAI 兼容） | ✅（LLM/ASR/TTS/实时各家） |
| 参数粒度（温度/轮次/音色/工具开关） | 有限 | 部分（温度/模型） | ✅ 更细 |
| 免费 | ✅（有用量/次数限制） | ✅（开源或免费层） | ✅（用户自付 Key） |
| 中文自然语言度 | 豆包最好 | 取决于 provider | 取决于 provider |

### 结论

- 头部不可撼动，但**没有一家提供"BYOK + 自定义 system prompt + 链路可选"**——这是空白。
- 腰部 BYOK 工具已具备 system prompt 与多 provider，**但语音多为级联、无端到端实时**——这是可切入的细分。
- 长尾证明"语音键盘""角色陪伴"等细分能活，但也说明**单点功能容易被复制**，必须靠组合壁垒。

---

## 6. 评论/一线反馈洞察

> **样本限制（如实声明）**：未逐条抓取并编码 300 条 Play 评论（证据门槛未达标，记为"证据不足"）。以下痛点来自 **9+ 条 Reddit 一线开发者长帖**（含实测毫秒数）+ 4 篇行业横评 + 官方 FAQ，按 review-mining 编码体系归类。频次为**基于帖子的定性出现频率**，标 `estimate`，不得当作统计比例。

| # | 编码 | 痛点 | 出现频率（定性） | 代表原话（≤2 句，去标识） | 涉及来源 | 可行动功能 | 优先级 |
|---|---|---|---|---|---|---|---|
| 1 | P | **延迟是生死线**：>400ms 明显可感；级联实测 1.28s，工具调用可达 3-7s | 9/9 帖 | "600ms is poor performance you need under 400 for anything acceptable"；"my AI receptionist has 3–7s latency… massive prompt is almost certainly the culprit" | [S14][S15][S19][S20][S21] | 端到端链路作为默认；延迟分项埋点显示；prompt 缓存；短回复引导 | **P0** |
| 2 | P/U | **打断（barge-in）仍未解决**：VAD 过敏/迟钝两难，语义打断 ~15% 误判；输出侧 1.17s 才停音 | 6/9 帖 | "Handling interruptions in voice AI is an unsolved problem… #1 technical challenge"；"another 1.17 seconds before audio actually stopped… close to six seconds of the caller being ignored" | [S16][S17] | 打断策略参数化（敏感度/最小词数/Backchannel 忽略）；可见"正在听/正在说"状态 | **P0** |
| 3 | F/U | **行为逻辑不能只靠 system prompt**：长 prompt 拖慢且无法处理真实音频时序 | 4/9 帖 | "barge-in handling, interruption detection, real-time context tracking, these need to live in the pipeline, not the system prompt" | [S17][S20][S22] | 把打断/轮次/工具确认做成 pipeline 参数，而非塞进 prompt | **P1** |
| 4 | M | **成本不透明**：实时按 token、每轮重发历史；缓存不到位账单翻 3 倍 | 5/9 帖 + 定价页 | "every second the agent speaks is then sent back as input on every later turn"；"with cache $0.07/min, without $0.43/min" | [S2][S4][S9] | App 内实时成本估算（按 provider 价目）+ 会话 token 展示 | **P1** |
| 5 | U/M | **Key 配置门槛**：多 provider、字段不同、连通性未知、填错难排查 | 隐含于 BYOK 竞品设计 | "paste your API key → provider auto-detected from the prefix (sk-ant- = Claude, AIza = Gemini)"（Aide 的降门槛做法） | [S24][S26] | 按 Key 前缀自动识别 provider；保存前连通性检测；错误码翻译 | **P0** |
| 6 | T | **隐私顾虑**：声纹属敏感个人信息；语音样本可能被认定为声纹；担心上传训练 | 法规+产品页 | "智能语音交互过程中所采集的语音样本如未经过特殊处理，可用于识别数据主体，也属于声纹语音样本"；"paid tier 内容不用于改进产品" | [S33][S35][S5] | 明确"不存音频/不上传第三方以外"；付费层声明；一键清除会话 | **P1** |
| 7 | Q | **识别错误与背景噪音**：电视声/口头禅触发误打断；方言/口音差异大 | 3/9 帖 + 横评 | "开着电视跟豆包聊天，它基本不会被电视里的声音干扰"（厂商宣称） | [S11][S16][S40] | 提供 ASR provider 切换（讯飞方言 vs Whisper）；噪声场景提示 | **P2** |
| 8 | S | **工具调用副作用**：口头确认完成但后端没写成；重复 booking | 2/9 帖 | "a booking the agent confirmed out loud that never got written… make every booking call idempotent" | [S22] | 工具执行结果回显 + 二次确认 + 幂等（企业层再做） | **P2**（MVP 工具仅只读） |

**付费阻力**：① 反订阅情绪强（Aide 用 $9.99 一次性、Character.AI 免费层限次引发不满 [S24][S30]）；② 开源免费竞品压价 [S23][S26]；③ BYOK 用户已为 API 付费，再付 App 费用意愿低 [S14]。→ **MVP 完全免费最稳**。

**用户用词（给 ASO）**：voice agent / realtime voice / AI voice chat / custom system prompt / bring your own key / BYOK / low latency voice / interrupt / 语音对话 / 实时语音 / 自定义提示词 / 语音助手 / 声纹 / 低延迟。

---

## 7. 技术可行性证据（关键）

### 7.1 端到端实时语音 API 对比（BYOK + 移动端直连可行性）

| 方案 | 状态 | 链路/打断 | 移动端直连 | BYOK 兼容性 | 价格 [fact，厂商页] | 关键限制 / 待核实 |
|---|---|---|---|---|---|---|
| **Gemini 3.8 Live**（`gemini-3.8-live`） | Stable / 推荐默认 [S7] | 原生 audio-to-audio；barge-in；function calling；Search grounding；70 语种 [S6] | **官方文档明确支持 client-to-server WebSocket 直连**；但生产环境推荐 ephemeral token [S6] | 免费层+付费层；付费层内容不用于改进产品 [S5] | 音频入 $3/1M≈$0.005/min，出 $12/1M≈$0.018/min；5 分钟通话约 $0.03-0.19 [S5][S9] | 免费层内容会被用于改进产品；每轮重算历史；context compression 可缓解。**移动端直连裸 Key 的安全边界待核实** |
| **OpenAI Realtime**（`gpt-realtime-2.1` / mini） | GA 2025-08-28 [S3] | WebRTC + WebSocket；barge-in；realtime tool use [S1] | WebRTC 适合浏览器/移动端；**需后端 `POST /v1/realtime/client_secrets` 生成 ephemeral secret** [S1] | 用户 Key → 需中间层换 ephemeral；**与"无后端"冲突** | $32/$64 per 1M audio tokens；mini $10/$20；实测 ~$0.078/min（flagship）/ $0.023/min（mini）[S2][S4] | GA 后移除 `OpenAI-Beta: realtime=v1` header；每轮重发历史；长 prompt 放大成本 [S2] |
| **OpenAI GPT-Live 1** | GA 2026-09-10 [S3] | 全双工；后台委托 GPT-5.5 做搜索/推理 [S12] | `/v1/live/sessions`；WebRTC 推荐；同样面临 ephemeral 问题 | 同上 | $0.05/min active、$0.02/min standby，按秒计费；后端模型另计 [S3][S41] | 结构化输出/微调不支持；智能档位可调但参数粒度待核实 |
| **豆包端到端 S2S**（火山引擎） | 商业可用 [S10] | S2S-Omni / S2S-Strong Character；自然语言控制情绪/方言/语速/声线；宣称 80ms、97.3% 打断修正 [S10][S11] | 经火山引擎方舟 API；**移动端直连 BYOK 可行性待核实** | 国内 Key，合规路径不同 | 待核实（公开页未给统一价） | 中文最强但**英文/复杂推理弱**；供应商锁定；国内合规材料待核实 |
| **通义 Qwen-Audio-3.0-Realtime** | 商业可用 [S11] | 自动工具调用、跨轮记忆、MCP/API/知识库；双工控制子模型 | 阿里云 API；**移动端直连待核实** | 国内 Key | 未公布延迟数字；价格待核实 | 风格偏正式；数据/隐私条款待核实 |

**裁决建议（给总控/用户）**：**首选 Gemini Live（`gemini-3.8-live`）作为端到端默认供应商**，OpenAI Realtime/mini 作为第二实现，豆包/通义作为"国内可选"后置。
理由：① 唯一在官方文档里明确给出 client-to-server 直连路径的方案，最贴合"无后端 BYOK" [S6]；② 价格约为 OpenAI flagship 的 1/3-1/5 [S5][S2]；③ 免费层便于用户零成本试用；④ 70 语种 + function calling 满足模板参数需求。
**但必须让用户拍板**：官方同时"推荐生产用 ephemeral token"，裸 Key 直连的安全风险需要知情接受（待决点 D1/D2）。

### 7.2 级联链路 BYOK 可行性

- **ASR**：Whisper / GPT-4o-transcribe（~$0.003-0.006/min [S41]）、Deepgram、Groq（免费层 [S27]）、讯飞（方言最强 [S40]）——均可 BYOK 直连。
- **LLM**：任何 OpenAI-compatible endpoint（OpenAI / Anthropic / Gemini shim / DeepSeek / Groq / Ollama / LM Studio），已有多个 Android 客户端验证 [S23][S26][S28]。**system prompt 与工具调用完全可控**（这是相对端到端链路的核心优势）。
- **TTS**：Edge TTS、ElevenLabs、Kokoro（可本地/ONNX [S19]）——BYOK 可行。
- **级联实测延迟**：本地 A40 全链路 1.28s（VAD 200ms + STT 271ms + LLM 372ms + TTS 298ms）[S19]；联网工具调用可达 1.5-7s [S21][S20]。→ **级联适合"可控/可调试"，不适合"自然对话"**，正符合双链路存在的意义。

### 7.3 双链路抽象对 workflow 插入点的影响（关键设计约束）

| 插入点 | 级联链路 | 端到端链路 | 结论 |
|---|---|---|---|
| **system prompt** | ✅ 完全可控（LLM 请求里传） | ⚠️ 部分：OpenAI Realtime 用 session `instructions`；Gemini Live 用 setup 的 system instruction。**但实时模型通常不暴露 temperature 等采样参数** | 模板需按链路做**能力裁剪**，不能一套参数通吃 |
| **工具调用 / function calling** | ✅ LLM 层标准 tool calling，结果可回显、可二次确认 | ⚠️ OpenAI Realtime 支持 realtime tool use；Gemini Live 支持 function calling + Search grounding。**但"先确认再执行"的同步语义更难做** | MVP 工具仅做**只读/无副作用**；有副作用操作（发消息/下单）后置 |
| **轮次上限** | ✅ App 侧计数即可 | ✅ 同样 App 侧计数（链路本身无此概念） | 统一在抽象层做 |
| **音色 / 语言 / VAD 灵敏度** | ✅ 各 provider 独立 | ⚠️ 端到端音色由 provider 决定；VAD 多为服务端（OpenAI 默认 500ms 静音规则，语义 VAD 可到 4.5s [S4]） | "打断策略"必须做成抽象层参数并明确标注"端到端链路下可能无效" |
| **延迟埋点** | ✅ 分段可测 | ⚠️ 只能测端到端首字节 | 抽象层需暴露不同的可观测指标 |

> 工程结论：`CascadeTransport` 与 `RealtimeTransport` 必须实现**同一事件接口**（音频帧、转写片段、回复片段、打断事件、工具调用请求、错误），但**能力集合不同**。模板配置 UI 必须按当前链路动态禁用不支持的参数，否则会产生"改了没反应"的体验债。

---

## 8. 机会定位

> 对 **要自定义语音 Agent 行为、又不想托管数据的开发者/高级用户**，本 App 是 **一款 BYOK 移动语音 Agent 配置器**，它能 **用同一套预设模板在级联与端到端链路间切换并直接语音对话**；不同于 **Maskan/Aide（只有级联+文本）**，它 **提供端到端实时链路与统一的 system prompt/workflow 参数面**。

**MVP 必须有**：
1. 双链路抽象 + 至少 1 家端到端（推荐 Gemini Live）+ 1 套级联（ASR/LLM/TTS 各至少 1 家）。
2. 预设 system prompt 模板（建议初始 6-8 个）+ 参数面板（音色/语言/温度/轮次上限/工具开关）。
3. BYOK 凭据管理：按 Key 前缀识别 provider、保存前连通性检测、Android Keystore 加密、错误码中文提示。
4. 延迟与成本可见：显示当前链路、首响时间估算、本轮 token/费用估算。
5. 隐私：不落盘音频、不上传第三方以外、会话一键清除、明确的数据安全声明。

**MVP 不做**：
1. 可视化节点编辑器 / DSL（用户已锁定不做）。
2. 自建后端、账号体系、托管 Key、抽成。
3. 有副作用的工具调用（发短信/下单/写日历）——只做只读工具（如搜索/查询）。
4. 企业级客服功能（坐席、转人工、会话归档、合规留痕）。
5. 儿童向角色/陪伴定位（_age 风险，见第 10 节）。
6. iOS（Android 先发）。

---

## 9. 定价与变现假设

| 方案 | 价格 | 依据 | 风险 |
|---|---|---|---|
| **MVP：完全免费 BYOK** | $0 | 用户已自付 API 费用；开源竞品全免费 [S23][S26]；反订阅情绪 [S24][S30] | 无直接收入；靠 Play 免费下载 |
| 未来 A：一次性买断高级模板/主题 | $4.99-$9.99 一次性 | Aide 用 $9.99 一次性验证 [S24] | 开源替代压价 |
| 未来 B：订阅解锁更多 provider/模板 | $2.99-$6.99/月 | Character.AI $4.99/$9.99 档位 [S30] | 反订阅情绪强 |
| 未来 C：不做 App 内变现，做品牌/渠道 | — | BYOK 用户价值在生态 | 变现路径弱 |

**建议**：MVP 完全免费；把变现决策推迟到有留存数据之后（L7）。**不在调研阶段承诺收入**。

---

## 10. 政策与合规风险

| 风险 | 等级 | 说明 | 规避 |
|---|---|---|---|
| **麦克风权限 / 语音数据** | 中 | Play 将 microphone 列为敏感个人数据；`RECORD_AUDIO` 对应 Data safety 的 "Voice or sound recordings" 类别 [S36][S39] | 仅使用时请求；首次弹 prominent disclosure；Data safety 如实填写 |
| **声纹 = 敏感个人信息（PIPL）** | **中高** | 中国网信办 2026-01 问答明确声纹属敏感个人信息，GB/T 45574-2025；"智能语音交互中采集的语音样本如未特殊处理，可属声纹语音样本" [S33][S35] | 不提取/不留存声纹；不落盘原始音频；如需声纹需单独同意（MVP 不做） |
| **Data safety 与隐私政策一致性** | 中 | Play 要求 Data safety 与隐私政策、SDK 行为一致，开发者负全责 [S37] | L4 逐项核对；无分析/广告 SDK 则声明无 |
| **儿童 / Families / COPPA / GDPR-K** | **中高** | 儿童敏感数据含 microphone sensor data；混合受众需中立年龄门；儿童向禁 AD_ID [S38]；Character.AI 被 App Store 标 18+ [S30] | **MVP 定位 18+ / 成人工具**；Play 目标受众选成人；不做儿童角色/陪伴模板 |
| **BYOK 裸 Key 直连** | **中高** | OpenAI/Gemini 官方均推荐生产用 ephemeral token，裸 Key 在客户端有泄露风险 [S1][S6] | 明确用户告知；Keystore 加密；网络白名单（Maskan 做法 [S23]）；提供"自行承担风险"确认 |
| **端到端供应商数据用途** | 中 | Gemini 免费层内容用于改进产品；付费层不用于 [S5] | UI 明确提示"试用层音频可能被供应商用于改进"；建议生产用付费 Key |
| **录音 / 音频存储边界** | 中 | Play 对录音有 prominent disclosure 要求 [S36] | 不落盘；会话内内存处理；退出即清 |
| **AI 生成语音 / 外呼（企业层）** | 高（后置） | 美国 FCC 2024 裁定 AI 语音属 TCPA "artificial"，外呼需事先同意；多州录音需双方同意 [S22] | **MVP 不涉及外呼/电话**；企业层再做合规设计 |
| **第三方商标/素材** | 低-中 | 竞品名/图标不得用于素材 | 只用自绘图标与可商用字体 |

**一票否决条件（当前未触发，但需用户确认）**：
1. 若用户坚持"必须同时做到端到端实时 + 裸 Key 直连 + 零风险"，技术上不可兼得 → 需接受知情风险或引入轻量 token 中转（那就不再是"无后端"）。
2. 若目标市场改为儿童/青少年陪伴 → 触发 Families/COPPA 高成本，建议不做。
3. 若要求端到端链路也支持"先确认再执行"的有副作用工具 → 当前 API 语义不支持可靠的同步确认，应降级为只读工具。

---

## 11. 结论与下一步（验证动作）

**结论：有条件 Go（56）**。不进 L2，先做 2 个验证动作：

1. **落地页 + 等待名单（2-3 天）**：用中文+英文各一页，说明"BYOK 语音 Agent、双链路、自定义 prompt"，放邮箱收集；目标 ≥50 个有效邮箱，其中 ≥15 个明确表示愿意填 Key。工具可用免费静态页。
2. **技术尖刺（3-5 天）**：用 Gemini Live 官方文档的 client-to-server WebSocket 路径，在 Android/Flutter 环境跑通一次"裸 Key 直连 + barge-in + function calling"，记录首响延迟、断连重连、Key 暴露面。**若直连不可行或延迟 >1.5s，则回到待决点 D1/D2 重选链路**。

通过后再进 L2（BRD/MRD/PRD），并由用户完成 ≥10 轮 30 问交互确认。

---

## 12. 结构化待决点清单（最重要，供总控逐轮提问）

> 每条含：问题 / 证据摘要 / 候选选项 / 推荐 / 对工程的影响。**不限制为 3 个**，共 20 条。

### D1 · 端到端供应商选择
- **问题**：端到端实时链路默认接哪家？
- **证据**：Gemini Live 是唯一官方文档明确 client-to-server 直连者，价格约 $0.005/$0.018 每分钟 [S5][S6]；OpenAI Realtime 需 ephemeral secret（要后端）[S1]，实测延迟 0.9-1.0s（默认 VAD）[S4]；豆包 80ms 领先但移动端 BYOK 直连待核实 [S10][S11]。
- **选项**：A. Gemini Live（推荐）B. OpenAI Realtime / GPT-Live C. 豆包/通义 D. 全部做可切换
- **推荐**：**A 为默认 + B 为第二实现**；D 在 MVP 过度设计。
- **工程影响**：决定 `RealtimeTransport` 的实现数量、移动端音频 SDK（WebRTC vs WebSocket）、依赖授权范围。

### D2 · BYOK 裸 Key 直连 vs ephemeral token
- **问题**：是否接受"客户端裸 Key 直连"的已知安全风险？
- **证据**：OpenAI [S1] 与 Gemini [S6] 官方都推荐生产用 ephemeral token；Maskan 用 Keystore 加密 + 网络白名单缓解 [S23]。
- **选项**：A. 接受裸 Key + 强告知 + Keystore（无后端）B. 加极轻量 token 中转（需后端，违背锁定）C. 只做级联不做端到端
- **推荐**：**A**，并在 UI 做"风险知情确认"；B 会推翻"无后端"锁定，需用户明确改需求。
- **工程影响**：决定是否需要后端、Keystore/加密实现、隐私政策与 Data safety 措辞。

### D3 · 级联链路 ASR/LLM/TTS 供应商范围
- **问题**：级联三家各支持几家？
- **证据**：OpenAI-compatible LLM 已有多个 Android 客户端验证 [S26][S28]；ASR 可选 Whisper/GPT-4o-transcribe/Deepgram/Groq/讯飞 [S27][S40]；TTS 可选 Edge/ElevenLabs/Kokoro [S19]。
- **选项**：A. 每家 1 家默认（Whisper/GPT-4o-mini/Edge TTS）B. 每家 2-3 家 C. OpenAI-compatible 通用入口 + 预设
- **推荐**：**C + 每家 1 个默认预设**，避免配置爆炸。
- **工程影响**：决定 provider adapter 数量、配置 UI 复杂度、依赖白名单例外数量。

### D4 · 预设模板数量
- **问题**：初始 system prompt 模板做几个？
- **证据**：Maskan 12 个预设 [S23]；miniichat 4 个 [S26]；BetterAIChat 用 Agent 配置束 [S25]。
- **选项**：A. 4-6 个 B. 8-12 个 C. 用户自建+社区下载
- **推荐**：**A（6 个）**：通用助手/角色扮演/翻译/编程/客服问答/调试检测。C 需要后端，排除。
- **工程影响**：模板数据结构、本地种子数据、UI 列表长度。

### D5 · System prompt 参数粒度
- **问题**：参数面板开放到什么程度？
- **证据**：用户已锁定"音色/语言/温度/轮次/工具开关"；但端到端实时模型通常不暴露 temperature [S1][S6]。
- **选项**：A. 严格按已锁定 5 项 B. 按链路动态裁剪（端到端隐藏温度）C. 再加 VAD 灵敏度/最大 token
- **推荐**：**B**（避免"改了没反应"）+ 端到端链路额外暴露"打断灵敏度"抽象参数。
- **工程影响**：`TransportCapabilities` 接口、UI 动态禁用逻辑、参数持久化 schema。

### D6 · Workflow 模板步骤/工具边界
- **问题**：模板能调什么工具？能做多步吗？
- **证据**：真实部署中工具调用把延迟推到 5s，且"口头确认完成但后端没写成"是高频事故 [S21][S22]；端到端的同步确认语义更难 [S1][S6]。
- **选项**：A. 仅只读工具（搜索/查询），无副作用 B. 加本地工具（闹钟/打开 App，需确认）C. 通用 MCP/任意 HTTP 工具
- **推荐**：**MVP = A**；B 放到开发者层（第二层用户）；C 排除（超出纯前端能力/安全风险）。
- **工程影响**：工具注册表、确认弹窗、幂等设计、权限声明。

### D7 · MVP 做哪一层用户
- **问题**：三层用户中 MVP 服务哪层？
- **证据**：普通用户被免费消费级产品满足且不会填 Key [S12][S29]；开发者痛点与 BYOK 高度匹配 [S14][S17]；企业层市场大但合规重 [S31][S32]。
- **选项**：A. 普通用户 B. 开发者/高级用户（推荐）C. 企业/客服 D. 普通+开发者
- **推荐**：**B**，包装成"开发者/极客的语音 Agent 调试器"，避免与豆包正面竞争。
- **工程影响**：商店文案/关键词、UI 专业度、是否需要默认值降低门槛。

### D8 · 后两层排期
- **问题**：开发者层和企业层何时做？
- **证据**：用户已锁定"普通用户起步→开发者→企业"，但调研显示起步层应是开发者。
- **选项**：A. L2 只写 PRD，开发排 v1.1 开发者、v2 企业 B. 三层全进 MVP C. 企业层永久不做
- **推荐**：**A**。
- **工程影响**：PRD 分期边界、架构预留扩展点、封闭测试招募人群。

### D9 · BYOK 配置体验
- **问题**：多供应商凭据怎么填？何时做连通性检测？
- **证据**：Aide 用"粘贴 Key→按前缀自动识别 provider→自动拉模型列表"降到 4 步 [S24]；miniichat 需手动选 provider [S26]。
- **选项**：A. 保存时检测（发一个最小请求）B. 首次使用时检测 C. 不检测，等报错
- **推荐**：**A + 前缀自动识别 + 错误码中文翻译**。
- **工程影响**：provider 识别规则、最小探测请求设计、错误分类 UI。

### D10 · 商业模式
- **问题**：MVP 是否完全免费？未来变现方向？
- **证据**：反订阅情绪 + 开源免费竞品 [S23][S24][S30]；用户已自付 API 费 [S14]。
- **选项**：A. 完全免费（推荐）B. 免费+一次性买断高级模板 C. 订阅 D. 不赚钱，做生态
- **推荐**：**A**，变现推迟到 L7 用数据决定。
- **工程影响**：是否接入 billing、是否有付费墙、隐私政策复杂度。

### D11 · 隐私与年龄分级
- **问题**：是否明确排除儿童？语音是否本地/上传？
- **证据**：Play 把麦克风列为儿童敏感数据 [S38]；声纹属敏感个人信息 [S33][S35]；Gemini 免费层内容用于改进产品 [S5]。
- **选项**：A. 18+ 工具，不落盘音频，不提取声纹（推荐）B. 13+ 中性年龄门 C. 面向儿童陪伴（不建议）
- **推荐**：**A**。
- **工程影响**：Play 目标受众/IARC 答案、隐私政策文案、是否做年龄门、会话清除功能。

### D12 · 双链路默认与切换时机
- **问题**：默认哪条链路？用户手动切还是自动降级？
- **证据**：端到端延迟低但参数少；级联可控但 1.3s+ [S19][S4]。
- **选项**：A. 默认端到端，手动切级联（推荐）B. 默认级联，手动切端到端 C. 自动按网络/失败降级
- **推荐**：**A**（先让用户感知"低延迟"这个核心价值），C 作为 v1.1。
- **工程影响**：启动默认配置、状态机、切换时会话是否保留。

### D13 · 打断/半双工交互规范
- **问题**：打断灵敏度、backchannel（"嗯嗯"）怎么处理？
- **证据**：VAD 两难、语义打断 ~15% 误判、输出侧停音延迟 1.17s [S16]；OpenAI 默认 500ms 静音规则、语义 VAD 4.5s [S4]。
- **选项**：A. 三档灵敏度 + 忽略短 backchannel（推荐）B. 纯半双工（按住说话，最简单）C. 完全交给 provider
- **推荐**：**A**；端到端链路下若 provider 不支持则明确标注。
- **工程影响**：`InterruptionPolicy` 抽象、UI 状态指示、真机测试脚本。

### D14 · 技术基线例外依赖范围
- **问题**：录音/播放/实时音频 SDK 哪些走依赖白名单例外？
- **证据**：项目锁定 Flutter 3.44.9 + 依赖白名单+授权例外；实时音频可能需 native 插件/WebRTC。
- **选项**：A. 尽量用 Dart/平台通道自带能力（record/audioplayers）+ WebSocket（推荐）B. 引入 WebRTC/agora 等 SDK C. 全 native 实现
- **推荐**：**A**，仅在实测证明延迟不达标时才申请 B 的授权例外。
- **工程影响**：`flutter analyze` 通过性、16KB 页对齐、授权例外清单、AAB 体积。

### D15 · 会话数据是否留存
- **问题**：转写文本/对话历史存本地吗？
- **证据**：BYOK 竞品普遍"纯本地存储、无账号" [S23][S26][S27]。
- **选项**：A. 内存会话，退出即清（推荐，隐私最强）B. 本地加密留存，可导出 C. 云同步（排除）
- **推荐**：**A**；如用户要历史，v1.1 再做 B。
- **工程影响**：状态管理（Riverpod）、持久化依赖、隐私政策措辞。

### D16 · 连通性检测与错误呈现
- **问题**：Key 无效/额度耗尽/网络不通时怎么提示？
- **证据**：多 provider 错误格式不一，Aide 做自动识别 [S24]。
- **选项**：A. 统一错误分类 + 中文提示 + 一键跳 provider 控制台（推荐）B. 原样显示 provider 错误 C. 静默重试
- **推荐**：**A**。
- **工程影响**：错误码映射表、i18n 文案量、重试策略。

### D17 · 多语言优先级
- **问题**：UI 语言先做哪些？
- **证据**：项目未锁定语言；Gemini Live 支持 70 语种 [S6]；BYOK 竞品多为中英双语 [S26]。
- **选项**：A. 简体中文 + 英文（推荐）B. 加繁体 C. 日语/西语
- **推荐**：**A**，与项目既有 l10n 流程一致。
- **工程影响**：ARB 文件数量、商店文案语种、封闭测试人群。

### D18 · 延迟/成本埋点是否进 MVP
- **问题**：是否展示首响延迟与 per-session 成本估算？
- **证据**：延迟是 #1 痛点 [S15][S18]；成本不透明导致账单翻 3 倍 [S2][S9]。
- **选项**：A. MVP 就做（推荐，这是差异化的一部分）B. v1.1 再做 C. 不做
- **推荐**：**A**，但成本估算标"估算，以 provider 账单为准"。
- **工程影响**：事件 schema、价目表本地化（需定期更新）、UI 位置。

### D19 · 端到端供应商的中文策略
- **问题**：中文用户是否默认走国内方案（豆包/通义）？
- **证据**：豆包中文自然度与方言最好 [S11][S40]；Gemini 中文偶有偏差 [S40]。
- **选项**：A. 全球统一 Gemini Live，中文也用它（推荐，简单）B. 按语言自动选国内 provider C. 让用户自选
- **推荐**：**A**，把"中文极致自然"作为局限写进商店说明，不承诺。
- **工程影响**：是否需要接第二家国内 API、合规材料、provider 切换逻辑。

### D20 · 验证动作与 Go/No-Go 门槛
- **问题**：什么条件下确认进入 L2？
- **证据**：评分 56 属有条件 Go，skill 要求 2 个验证动作 [scorecard]。
- **选项**：A. 落地页 ≥50 邮箱 + 技术尖刺跑通（推荐）B. 直接进 L2 C. 降到 No-Go
- **推荐**：**A**；若技术尖刺失败（裸 Key 直连不通或延迟 >1.5s），回到 D1/D2。
- **工程影响**：是否提前做落地页（不在 Flutter 项目内）、尖刺是否产生例外依赖。

---

## 13. 如果 Go，给 my-flutter-agent 的输入摘要

- **目标用户**：开发者/高级用户（18+），自填 Key；普通消费层与企业层后置。
- **核心流程**：选模板/改参数 → 配置各家 Key（前缀识别+连通性检测）→ 选链路（默认端到端）→ 语音对话（可打断）→ 查看延迟/成本 → 清除会话。
- **差异化**：同套模板参数跨级联/端到端双链路切换；BYOK 无后端；参数能力随链路动态裁剪。
- **变现**：MVP 完全免费，无 billing、无广告、无账号。
- **平台/语言**：Android 先发；简体中文 + 英文；Flutter 3.44.9；包名 `com.zizworks.*`。
- **明确不做**：节点编辑器/DSL、自建后端、托管 Key、儿童向、有副作用工具、iOS、云同步。
- **技术裁决**：端到端首选 Gemini Live（裸 Key 直连 + 知情告知），第二实现 OpenAI Realtime/mini；级联 Whisper/GPT-4o-mini/Edge TTS 起步；工具仅只读。
- **合规基线**：18+；不落盘音频；不提取声纹；Data safety 声明麦克风与语音 recordings；无分析/广告 SDK。

---

## 14. 来源

见 `sources.md`（S1–S42）。所有关键结论已在正文用 `[S#]` 标注；数字已标 `fact` / `estimate` / `judgment`。
