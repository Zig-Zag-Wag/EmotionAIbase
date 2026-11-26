# 来源清单（URL + 访问日期 + 支撑结论 + fact/estimate/judgment）

> 类型说明：`fact` = 页面明写且可复核；`estimate` = 由他方数据推算/转引并注明方法；`judgment` = 我方主观判断。所有页面访问/核对日期均为 2026-11-26（除特别标注的原文发布日期）。
> 合规：未登录抓取、未绕过付费墙、未批量抓取；评论引用 ≤2 句且去标识化；未使用竞品商标/素材。

| ID | 来源 | URL | 访问/发布日期 | 支撑结论 | 类型 |
|---|---|---|---|---|---|
| S1 | OpenAI Realtime API 官方文档 | https://developers.openai.com/api/docs/guides/realtime | 2026-11-26 | WebRTC/WebSocket；ephemeral client secret (`POST /v1/realtime/client_secrets`)；barge-in、low first-audio latency、realtime tool use；GA 迁移说明 | fact |
| S2 | OpenAI Realtime API Pricing (Cozzo，转引官方价目页) | https://cozzo.io/guides/openai-realtime-api-pricing | 页面价目核对 2026-11-09~20；访问 2026-11-26 | gpt-realtime-2.1 $32/$64 per 1M audio tokens；mini $10/$20；每轮重发历史；缓存 $0.40/$0.30；区域处理 +10% | fact(转引) |
| S3 | Realtime Voice APIs Compared (OndaLabs) | https://ondalabs.app/blog/realtime-voice-apis-compared | 发布 2026-10-17；访问 2026-11-26 | OpenAI Realtime GA 2025-08-28；GPT-Live GA 2026-09-10；GPT-Live $0.05/min active、$0.02/min standby；Gemini 3.8 Live 定位 | fact(转引) |
| S4 | Voice Agent Latency Benchmark (Apptycoons，180 轮自测) | https://apptycoons.com/research/voice-agent-latency-benchmark | 测量 2026-10-26 / 发布 2026-10-29；访问 2026-11-26 | 默认 server VAD 500ms；回复中位 0.9-1.0s；语义 VAD ~4.5s；模型本身 0.5-0.7s；~$0.078/min(flagship)/$0.023/min(mini) | fact(第一方测量) |
| S5 | Gemini Developer API Pricing（官方） | https://ai.google.dev/gemini-api/docs/pricing?format=md | 更新 2026-10-30；访问 2026-11-26 | Gemini 3.8 Live 音频入 $3/1M≈$0.005/min、出 $12/1M≈$0.018/min；免费层；免费层内容用于改进产品、付费层否 | fact |
| S6 | Gemini Live API overview（官方） | https://ai.google.dev/gemini-api/docs/live-api | 更新 2026-10-06；访问 2026-11-26 | 低延迟音视频；70 语种；barge-in；function calling + Search grounding；client-to-server WebSocket 直连；生产推荐 ephemeral token | fact |
| S7 | Gemini Live API overview（Google Cloud 文档） | https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/live-api | 更新 2026-11-23；访问 2026-11-26 | gemini-3.8-live Generally available / Recommended；多语言无缝切换 | fact |
| S8 | Google 官方博客：Gemini 3.8 Live | https://blog.google/innovation-and-ai/technology/developers-tools/build-real-time-voice-applications-gemini-audio | 发布 2026-09-15；访问 2026-11-26 | $0.005/min in、$0.018/min out；LiveKit/Pipecat/Agora 等集成伙伴 | fact |
| S9 | Gemini Live API Pricing (Cekura，转引) | https://www.cekura.ai/blogs/gemini-live-api-pricing | 发布 2026-11-02；访问 2026-11-26 | 5 分钟示例通话约 $0.03/min，15 分钟约 $0.07/min；每轮重算历史 | estimate(转引+推算) |
| S10 | 火山引擎豆包实时语音模型文档 | https://docs.volcengine.com/docs/doubao-voice/product-overview-23?lang=zh | 访问 2026-11-26 | S2S-Omni / S2S-Strong Character；端到端 vs 级联对比；情绪/方言/语速/声线指令；客服/陪伴场景 | fact |
| S11 | 2026 语音 AI 横评（什么值得买） | https://post.smzdm.com/p/aomorozm/ | 发布 2026-07-15；访问 2026-11-26 | 豆包宣称 80ms、97.3% 打断修正；GPT-Live 300-500ms；Qwen-Audio-3.0-Realtime VoiceBench 92.5、工具调用 | fact(转引厂商宣称，待核实) |
| S12 | GPT-Live 实测（36氪 / 雷科技） | https://36kr.com/p/3888424954100608 | 原文 2026-07-10，页面 2026-11-21；访问 2026-11-26 | GPT-Live 全双工；后台委托 GPT-5.5 搜索/推理；豆包/Gemini/GPT-Live 三家定位差异 | fact(媒体) |
| S13 | OpenAI 新语音模型先烦到用户（36氪 / 字母AI） | https://www.36kr.com/p/3887653689129732 | 原文 2026-07-09，页面 2026-10-22；访问 2026-11-26 | GPT-Live 上线后部分用户负面反馈；全双工交互的细节难度 | fact(媒体) |
| S14 | Reddit r/VoiceAutomationAI：600ms latency 帖 | https://www.reddit.com/r/VoiceAutomationAI/comments/1wgp1im/ | 发布 2026-09-15；访问 2026-11-26 | BYOK 多客户端；"600ms is poor…under 400"；VAD/end-of-turn/中断/TTS 参数讨论 | fact(论坛) |
| S15 | Reddit r/AI_Agents：8 个月生产环境帖 | https://www.reddit.com/r/AI_Agents/comments/1uj3b5m/ | 发布 2026-06-29；访问 2026-11-26 | 延迟是生死线；turn-taking/开场白；逐个字段收集；~$0.13/min；system prompt 模板 | fact(论坛) |
| S16 | Reddit r/speechtech：打断是未解难题 | https://www.reddit.com/r/speechtech/comments/1ral2xz/ | 发布 2026-02-21；访问 2026-11-26 | VAD 两难；语义打断 ~15% 错误率；输出侧停音延迟 1.17s；#1 技术挑战 | fact(论坛) |
| S17 | Reddit r/VoiceAutomationAI：OpenAI 40% turns 失败 | https://www.reddit.com/r/VoiceAutomationAI/comments/1s45plg/ | 发布 2026-03-26；访问 2026-11-26 | "barge-in/interruption/context tracking 属于 pipeline 而非 system prompt"；真实音频与 playground 不同 | fact(论坛) |
| S18 | Reddit r/voiceagents：499 通电话延迟基准 | https://www.reddit.com/r/voiceagents/comments/1vjdwxj/ | 发布 2026-08-09；访问 2026-11-26 | Telnyx/ElevenLabs/Bland/Vapi/Retell p50 1302-1738ms；p95 差异更大 | fact(第一方测量) |
| S19 | Reddit r/LLMDevs：单 A40 级联延迟拆解 | https://www.reddit.com/r/LLMDevs/comments/1xfha1p/ | 发布 2026-10-25；访问 2026-11-26 | 级联 1.28s（VAD 200 + STT 271 + LLM 372 + TTS 298）；联网 2-4s；打断后音频丢失 bug | fact(第一方测量) |
| S20 | Reddit r/AI_Agents：3-7s 延迟求助帖 | https://www.reddit.com/r/AI_Agents/comments/1t12xak/ | 发布 2026-05-01；访问 2026-11-26 | 巨型 prompt 是主因；prompt 缓存关键；Gemini Flash 延迟/推理权衡 | fact(论坛) |
| S21 | Reddit r/AIVoice_Agents：延迟求助帖 | https://www.reddit.com/r/AIVoice_Agents/comments/1s47yz5/ | 发布 2026-03-26；访问 2026-11-26 | 无工具 ~1500ms，带工具 ~5s；流式 STT 与预生成降延迟 | fact(论坛) |
| S22 | Reddit r/AI_Agents：生产环境事故帖 | https://www.reddit.com/r/AI_Agents/comments/1xyzqsa/ | 发布 2026-11-17；访问 2026-11-26 | 工具口头确认但后端未写；幂等；FCC 2024 AI 语音属 TCPA "artificial"；多州录音双方同意 | fact(论坛，法规转引) |
| S23 | F-Droid：Maskan — Private AI Chat | https://f-droid.org/en/packages/app.maskan.chat | 版本 2.7.1 / 2026-10-29；访问 2026-11-26 | 11 provider BYOK；12 system prompt 预设；语音 STT + 朗读；AES-256-GCM Keystore；网络白名单；无分析；GPL-3.0 | fact |
| S24 | XDA Forums：Aide BYOK Assistant | https://xdaforums.com/t/app-aide-customizable-byok-android-assistant-with-default-assistant-integration-voice-and-3rd-party-model-support.4786619 | 发布 2026-04-23；访问 2026-11-26 | Key 前缀自动识别；自定义 system prompt；语音输入+流式 TTS 在 Pro（$9.99 一次性）；设备工具需确认；无消息遥测 | fact |
| S25 | GitHub：Verlintas/BetterAIChat | https://github.com/Verlintas/BetterAIChat | 发布 2026-08-16；访问 2026-11-26 | Agent 配置束（provider+Key+model+温度+system prompt）；4 步引导；语音助手；设备工具/Shizuku | fact |
| S26 | GitHub：Minis233/miniichat | https://github.com/Minis233/miniichat | 访问 2026-11-26 | 11 provider 预设；自定义助手(system prompt+温度)；prompt 变量；纯本地存储；中英双语；MIT | fact |
| S27 | GitHub：soanseng/voxpen-android | https://github.com/soanseng/voxpen-android | 创建 2026-02-24；访问 2026-11-26 | 语音键盘 BYOK；Whisper STT+LLM 润色；仅 INTERNET+RECORD_AUDIO；Keystore 加密；Groq 免费层 | fact |
| S28 | GitHub：andraxdev/speak-gpt | https://github.com/andraxdev/speak-gpt | 访问 2026-11-26 | 多 provider BYOK；语音输入 Whisper/Google；system message；function calling；Prompts 库 | fact |
| S29 | Google Play：Character.AI 页面 | https://play.google.com/store/apps/details?hl=en_US&id=ai.character.app | 更新 2026-09-29；访问 2026-11-26 | 免费；Character Calls 双向语音；角色创建含 Voices；娱乐分类 | fact |
| S30 | Character.AI pricing 2026 (The Eliza Report) | https://elizareport.com/apps/character-ai | 发布 2026-10-12（价目核对 2026-09-27）；访问 2026-11-26 | Play 2.2 分/244 万评论；App Store 4.3 分/55.9 万；18+；c.ai+ $9.99/月、$94.99/年、Lite $4.99；免费层通话每日限次 | fact(转引) |
| S31 | AI Voice Agent Statistics (DBotMaker，转引 Grand View Research) | https://dbotmaker.io/ai-voice-agent-statistics | 发布 2026-11-07；访问 2026-11-26 | 市场 2025 $2.5B → 2026 $3.5B；2033 $35.2B，CAGR 39%；56% 来电由人接听等 | fact(转引) |
| S32 | Voice AI Agents Market 2026-2036 (Meticulous Research) | https://www.meticulousresearch.com/product/voice-ai-agents-market-6938 | 发布 2026-10-05；访问 2026-11-26 | 2025 $3.40B、2026 $5.10B、2036 $43.83B、CAGR 24%；架构分 cascaded / speech-to-speech | fact(报告摘要) |
| S33 | 个人信息保护政策法规问答（2026年1月，中央网信办） | https://www.cac.gov.cn/2026-01/09/c_1769688003183197.htm | 发布 2026-01-09；访问 2026-11-26 | 声纹属敏感个人信息；GB/T 45574-2025；不满 14 周岁未成年人信息属敏感个人信息 | fact(官方) |
| S34 | 腾讯会议声纹识别服务个人信息处理规则 | https://privacy.qq.com/document/preview/d545d727db9a4ba6ba1304fb8f0d725a | 更新 2026-11-05；访问 2026-11-26 | 声纹属敏感个人信息；单独同意；加密存储与隔离；可删除 | fact |
| S35 | 中欧"生物识别信息"规制差异（WELEGAL） | https://www.welegal.net/h-nd-452.html | 发布 2022-05-19；访问 2026-11-26 | PIPL 生物识别需单独同意，不要求"识别目的"；智能语音交互语音样本未特殊处理可属声纹语音样本；GDPR 9 项法律基础 | fact(法律分析) |
| S36 | Google Play User Data policy | https://support.google.com/googleplay/android-developer/answer/10144311 | 访问 2026-11-26 | microphone 属 personal and sensitive user data | fact(官方) |
| S37 | Google Play Data safety section 政策 | https://support.google.com/googleplay/android-developer/answer/10787469 | 访问 2026-11-26 | 必须如实填写且与隐私政策一致；须含第三方 SDK 行为 | fact(官方) |
| S38 | Google Play Families Policies | https://play.google.com/about/families/children-and-families/ | 访问 2026-11-26 | 儿童敏感数据含 microphone sensor data；混合受众需中立年龄门；儿童向禁 AD_ID；COPPA/GDPR | fact(官方) |
| S39 | Android 官方：声明应用数据使用 | https://developer.android.com/privacy-and-security/declare-data-use | 访问 2026-11-26 | RECORD_AUDIO 对应 Data safety 的 "Voice or sound recordings" 类别 | fact(官方) |
| S40 | 2026 AI 语音聊天工具横评（金山毒霸/AtomGit） | https://gitcode.csdn.net/6a0d53da662f9a54cb75d4fd.html | 发布 2026-05-20；访问 2026-11-26 | ChatGPT/豆包/讯飞/Gemini/通义六款横评；中文识别、延迟、上手门槛 | fact(转引，来源质量较低) |
| S41 | OpenAI Realtime API Pricing (ai-voice-agent.net) | https://ai-voice-agent.net/openai-realtime-api-pricing | 更新 2026-11-21；访问 2026-11-26 | GPT-Live $0.05/min active、$0.02/min standby；语音转录约 $0.006/min | fact(转引) |
| S42 | 豆包 vs 腾讯元宝对比（AI之上） | https://00011000.com/compare/doubao-vs-yuanbao | 发布 2026-07-28；访问 2026-11-26 | 元宝语音通话与微信生态；豆包语音延迟低/打断自然；消费端免费 | fact(媒体) |

## 链接状态

- 全部 42 个链接于 2026-11-26 可访问或通过搜索结果读取正文；**未发现失效链接**。
- 注意：S11/S40 等横评中的性能数字多为**厂商宣称**，已在正文标"待核实"，不得当作独立实测。
- S31/S32 市场规模为付费报告的公开摘要，完整方法论未公开，已标 `fact(转引)` 并在正文说明口径差异。
