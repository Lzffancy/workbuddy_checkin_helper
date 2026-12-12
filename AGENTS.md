# 给 AI 助手的安装指令

本文件面向执行安装的 AI 助手。人类用户请看 `README.md`。

## 先判断分发形态

本仓库同时提供两种形态，**不要混用**：

| 形态 | 入口文件 | 用户侧操作 | 适用 |
|------|----------|-----------|------|
| 技能（推荐） | `dist/workbuddy-daily-checkin.zip` | 技能 → 上传技能 → 选 zip | 用户只想「一句话签到」 |
| 专家包 | `.codebuddy-plugin/plugin.json` | 插件/专家 → 从本地目录导入 → 选仓库根目录 | 用户要独立的专家卡片 |

**没有「贴 GitHub 地址自动安装」的通道。** 不要假设 clone 完就装好了。客户端只在启动时加载插件与技能，装完必须重启客户端。

## 路径一：装技能包（优先选这个）

1. 取 `dist/workbuddy-daily-checkin.zip`（或直接下载：
   `https://raw.githubusercontent.com/Lzffancy/workbuddy_checkin_helper/main/dist/workbuddy-daily-checkin.zip`）。
2. 让用户打开 **设置 → 技能 → 上传技能**，选中该 zip。这是唯一需要用户动手的一步，不要试图绕过。
3. 装好后的脚本路径为：
   `~/.workbuddy/skills/workbuddy-daily-checkin/scripts/wb_buddy_auto.js`
   Windows 对应 `C:\Users\<用户>\.workbuddy\skills\workbuddy-daily-checkin\scripts\wb_buddy_auto.js`。
4. 验证：在对话里说「签到」。返回含 `checkin_result` 的 JSON 即成功。

## 路径二：专家包

1. clone 到任意持久目录（**不要放临时目录**，自动化任务会长期引用它），例如 `~/tools/workbuddy-integral`。
2. 让用户打开 **插件管理 → 从本地目录导入**，选择包含 `.codebuddy-plugin/` 的那一层，即仓库根目录。
3. 重启客户端，在专家列表里确认出现「WorkBuddy 签到助手」。
4. 验证：`node <repo>/bin/wb_buddy_auto.js --doctor` → `result` 应为 `AUTH_READY`。

## 创建每日自动签到任务

装好并验证通过后，才创建任务。任务 prompt 必须写死绝对路径，不要依赖当前工作目录。

**先确定运行时**。多数机器没有 `node`，用桌面端二进制代替：

```bash
# Windows：取最新版本目录下的真实二进制（顶层 WorkBuddy.exe 是启动器，不可用）
powershell -NoProfile -ExecutionPolicy Bypass -File "<repo>/bin/find-runtime.ps1"
# macOS
ls /Applications/WorkBuddy.app/Contents/MacOS/WorkBuddy
```

**任务 prompt 模板**（把 `<EXE>`、`<JS>` 替换成实测到的绝对路径）：

```
执行 WorkBuddy 每日签到。命令：
ELECTRON_RUN_AS_NODE=1 "<EXE>" "<JS>"
只读输出 JSON 里的 checkin_result、report、checkin.streak_days、checkin.total_credits、travel.result，用一句中文汇报。
checkin_result=ALREADY 时只回「今日已签到」。
不要输出 token、请求头、raw 字段。不要做其它操作。
```

**建议一次建两条**，互为兜底：`FREQ=DAILY;BYHOUR=9;BYMINUTE=30` 与 `FREQ=DAILY;BYHOUR=21;BYMINUTE=0`，`status=ACTIVE`。

建完后确认两条都是 ACTIVE，并把 `rrule` 原样核对一遍。

## 硬性约束

- **绝不修改** `known_marketplaces.json`、`installed_plugins.json`、`settings.json` 来自动注册插件。写坏会导致客户端无法加载，且无自动回滚。
- **绝不放临时目录**。`/tmp`、`%TEMP%` 会被清理，定时任务随之静默失败。
- **不要写死某台机器的路径**到仓库文件里。机器相关路径只出现在自动化 prompt 里。
- **不要输出** token、cookie、请求头、JSON 里的 `raw` 字段。
- 安装失败时如实说明卡在哪一步，不要报告「已装好」。

## 完成后自检

1. `--doctor` 返回 `AUTH_READY`。
2. 手动跑一次完整签到，`success=true`。
3. 定时任务的 prompt 里路径真实存在（`test -f` / `Test-Path`）。
4. 已有舱：告诉用户明天 9:30 前无需手动操作。
