# 傻瓜式上手指南（EmotionAIbase）

> 这份文档假设你**第一次接触这个项目**，照着做就能把 App 和后端跑起来，并让 App 真正连上后端。
> 不需要懂 AI、不需要懂 Cloudflare，先把路走通。

---

## 0. 30 秒了解这个项目

| 组成部分 | 位置 | 是什么 |
|---|---|---|
| 底座 App | `flutter_project/` | 一个 Flutter 参考 App，带 8 项能力（语音对话、音色、记忆、角色、语气、习惯、角色解锁、记忆空间解锁） |
| 可复用包 | `flutter_project/packages/foundation/` | 真正的"底座"，派生应用通过它开发新人格 |
| 后端网关 | `backend/` | 代理 LLM / 语音服务，让 App 不用把 API Key 写在手机里 |
| 示例应用 | `flutter_project/example/` | 老师型人格示例，演示"不改底座源码就能派生" |

**默认情况下 App 完全离线可跑**（本地脚本化回复 + 设备 TTS/ASR）。本指南后半部分教你怎么把它连到后端。

---

## 1. 准备环境（只做一次）

需要安装：

1. **Flutter 3.44.9**（项目锁定版本）
   - 验证：打开终端输入 `flutter --version`，看到 `Flutter 3.44.9` 即可
2. **Node.js 20 或更高**（后端需要）
   - 验证：`node --version`
3. 一个代码编辑器（VS Code 即可）

---

## 2. 第一步：先让 App 自己跑起来（不需要后端）

打开终端，依次执行：

```bash
cd D:\Projects\Uname3\flutter_project
flutter pub get
flutter run
```

看到 App 启动后：

- 进入「能力总览」，能看到 8 个能力入口
- 进入「语音会话」，用文字输入框发一句话，会收到角色回复
- 此时适配器徽标显示 **Local（本地）**，这是正常的

✅ 到这里说明 App 本身没问题。

---

## 3. 第二步：启动后端网关

**新开一个终端**（不要关掉上面的 App）：

```bash
cd D:\Projects\Uname3\backend
npm install
npm run dev
```

看到输出：

```
EmotionAIbase gateway listening on http://localhost:8787
```

再开一个终端验证后端活着：

```bash
curl http://localhost:8787/health
```

应该返回类似：

```json
{"ok":true,"version":"0.1.0","configured":{"llm":false,"asr":false,"tts":false,"byok":false}}
```

✅ `ok:true` 说明后端正常。`configured` 都是 `false` 是因为还没配模型的 Key——不影响后面连接测试。

---

## 4. 第三步：让 App 连上后端

### 4.1 在 App 里填写网关地址

打开 App → 进入「设置」页 → 找到 **Gateway（网关）** 小节：

- **Base URL** 填后端地址：
  - Android 模拟器：`http://10.0.2.2:8787`
    > ⚠️ 模拟器里的 `localhost` 指的是模拟器自己，不是你的电脑，所以必须用 `10.0.2.2`
  - 真机（与电脑连同一个 WiFi）：`http://你的电脑局域网IP:8787`，例如 `http://192.168.1.10:8787`
  - 如果 App 也是在本机桌面/浏览器运行：可以直接用 `http://localhost:8787`
- **Gateway token**：留空即可（除非你在后端设置了 `GATEWAY_TOKEN`）
- 点「保存」

### 4.2 切换到远端模式

在设置页找到「适配器模式」，选择 **Remote（远端）**。

观察适配器徽标：

- 显示 **Remote** → 连上了
- 显示 **Degraded（已降级）** 或 Local → 没连上，回到 4.1 检查地址

---

## 5. 第四步：验证真的走后端了

### 只看连接状态

设置页徽标变成 **Remote** 就说明 `GatewayAdapters` 已经被构造成功。

### 想看到真正的模型回复

后端默认没有配置模型 Key，所以聊天请求会**静默降级回本地脚本回复**（这是设计好的兜底，不会报错）。要看到真实模型回复，需要在**启动后端的那个终端**里设置环境变量：

**PowerShell：**

```powershell
$env:LLM_API_KEY = "你自己的 OpenAI 兼容 API Key"
$env:LLM_BASE_URL = "https://api.openai.com/v1"
$env:LLM_MODEL = "gpt-4o-mini"
npm run dev
```

然后 `curl http://localhost:8787/health`，看到 `configured.llm` 变成 `true` 就成功了。

> ⚠️ **常见坑**：`backend/.dev.vars` 是给 `wrangler dev`（Cloudflare 本地模式）用的，**本地 Fastify 模式不会读它**。本地开发请按上面方式设置环境变量。

---

## 6. 前后端是怎么分工的（重要）

| 能力 | 走哪里 | 说明 |
|---|---|---|
| 角色回复生成 | 后端 `/v1/chat` | 用角色六要素 + 习惯 + 记忆拼 system prompt |
| 语音播放 | 后端 `/v1/tts` | 拿二进制音频播放；失败则只显示文字 |
| 语音输入（ASR） | **设备本地** | 最小路径未接 `/v1/asr` |
| 记忆 / 角色 / 习惯 / 解锁 | **本地存储** | 后端没有这些接口，数据留在手机上 |

任何远端失败都会**自动降级到本地**，App 不会崩溃、不会白屏。这是底座的核心设计。

---

## 7. 常见问题排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 徽标一直是 Local | 没切到 Remote，或没保存 Base URL | 设置页确认两项都做了 |
| 徽标是 Degraded | Base URL 填错 / 后端没启动 | 用 `curl http://localhost:8787/health` 检查；模拟器用 `10.0.2.2` |
| 切 Remote 后没声音 | 后端没配 TTS Key，或 `voice` 不被供应商认识 | 属预期兜底：文字仍可用；需配 `TTS_API_KEY` 并用供应商认识的 voice ID |
| 聊天回复像脚本 | 后端没配 LLM Key | 配 `LLM_API_KEY` 后重启后端 |
| 后端启动报端口占用 | 8787 被别的程序用了 | 换端口：`$env:PORT="8788"; npm run dev`，App 里同步改 Base URL |
| `npm install` 网络错误 | 代理设置冲突 | 先试**不设代理**直接 `npm install`；npm registry 通常可直连 |

---

## 8. 可选：部署后端到 Cloudflare Workers

只有需要公网访问时才做这步。

```bash
cd D:\Projects\Uname3\backend
npm run deploy
```

部署前设置密钥（不会出现在代码或仓库里）：

```bash
npx wrangler secret put LLM_API_KEY
npx wrangler secret put TTS_API_KEY
```

部署后得到形如 `https://emotionaibase-gateway.你的账号.workers.dev` 的地址，把它填进 App 的 Base URL 即可。

> 详细配置见 `backend/README.md`。

---

## 9. 常用命令速查

```bash
# 检查 App 质量
cd D:\Projects\Uname3\flutter_project
flutter analyze
flutter test

# 检查后端质量
cd D:\Projects\Uname3\backend
npm run typecheck
npm test

# 后端打包检查（不部署）
npx wrangler deploy --dry-run
```

---

## 10. 我想基于这个底座做一个新人格 App

看这两个文件就够了：

1. `flutter_project/docs/FOUNDATION_EXTENSION.md` —— 派生指南（稳定扩展点、禁止改动清单）
2. `flutter_project/example/` —— 老师型人格完整示例

核心做法：写一个类实现/覆盖 `FoundationAdapters`，注入自己的 `InteractionStrategy` 和人格预设，**不需要改 foundation 源码**。
