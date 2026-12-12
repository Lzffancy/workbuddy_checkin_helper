# WorkBuddy 每日签到助手

一键完成 WorkBuddy「Buddy 加油站」每日积分签到与派猫猫旅行。读取本机桌面端登录态，幂等防重复领取，不打印、不外传任何凭据。

> **AI 助手请先读 [`AGENTS.md`](./AGENTS.md)**，里面有安装分支、验证命令与定时任务模板。本文件是给人看的。

## 安装

两种形态，按需选一种：

| 形态 | 安装方式 |
|------|----------|
| 技能（推荐，最省事） | 下载 [`dist/workbuddy-daily-checkin.zip`](./dist/workbuddy-daily-checkin.zip)，在 **设置 → 技能 → 上传技能** 导入 |
| 专家包 | 插件管理 → **从本地目录导入**，选择本仓库根目录（含 `.codebuddy-plugin/` 的那一层），然后重启客户端 |

装完重启客户端，在对话里说「签到」即可。

## 来源

本项目 fork 自 [xifan/workBuddyIntegral](https://github.com/xifanCode/workBuddyIntegral)，遵循 MIT License。原作者的说明保留在 [`README-原作者说明.md`](./README-原作者说明.md)。

与原版的差异只有一处，见下节。

## 相对原版的改动

**修复 Windows 端运行时定位（5.12.x 客户端）。**

原版只查找 `%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe`。从 5.12.x 起该文件退化为启动器，在 `ELECTRON_RUN_AS_NODE=1` 下只打印两行 `activation-log` 就退出，不执行 JS，结果是静默空跑、没有任何 JSON 输出。

本版改为优先扫描 `versions/<ver>/WorkBuddy-app.exe`，按版本号降序取最新，顶层 `WorkBuddy.exe` 降为末位兜底。客户端升级或清理旧版本后无需手动改路径。

其余逻辑、接口调用、输出结构均未改动。

**其它调整：**

- 修复 Windows 各入口脚本（`daily-checkin.bat`、`bin/run-windows.bat`、`auto-checkin-silent.vbs`），统一改为优先探测版本目录；`bin/find-runtime.ps1` 负责按版本号数值降序挑选。
- 移除原版的 `bin/wb_buddy_auto.py`。它是废弃的 Python 实现，在当前客户端上会返回 `AUTH_ERROR / HELPER_PROTOCOL`，保留只会误导。

## 前置条件

安装并已登录 WorkBuddy 桌面端。脚本以桌面端自带的 Electron 二进制作为 JS 运行时，用于就地解密 `sym-v1` 格式的本地登录态；纯 node 不具备该能力，脚本会自动重启到 Electron 运行时。不需要 Python，也不需要单独安装 Node。

## 用法

```bash
# 自动定位运行时并执行（推荐）
node bin/wb_buddy_auto.js

# 显式指定运行时
ELECTRON_RUN_AS_NODE=1 "/path/to/WorkBuddy-app.exe" bin/wb_buddy_auto.js

# 离线自检登录态（不解密、不联网）
node bin/wb_buddy_auto.js --doctor

# Windows 本地调度入口
bin\run-windows.bat
```

仅支持两个入口：无参数执行完整签到与旅行，`--doctor` 做离线自检。传入其它参数会返回 `ERROR: 未知命令`。

环境变量覆盖：`WORKBUDDY_EXE` 指定桌面端可执行文件，`WORKBUDDY_AUTH_FILE` 指定凭据文件。

## 输出

单行 JSON，关键字段：

| 字段 | 含义 |
|------|------|
| `success` | 是否执行成功 |
| `checkin_result` | `CLAIMED` 本次领到 / `ALREADY` 今日已签 |
| `report` | 一句话汇总 |
| `checkin.today_credit` | 今日积分 |
| `checkin.streak_days` | 连签天数 |
| `checkin.total_credits` | 累计积分 |
| `travel.result` | `OK` 或具体失败原因 |
| `needs_attention` | `true` 时需人工介入 |

`raw` 字段含完整请求与响应，仅用于本机排查，**不要转发或公开**。

## 故障排查

见 [`docs/TROUBLESHOOTING.md`](./docs/TROUBLESHOOTING.md)。

最常见的两类：

- 只有 `activation-log` 没有 JSON → 命中了启动器，用 `WORKBUDDY_EXE` 显式指向 `versions/<ver>/WorkBuddy-app.exe`。
- `NO_AUTH` / `AUTH_REJECTED` → 登录态失效或无法解密，重新登录桌面端后重跑，不要连续重试。

## 合规

- 脚本仅在本机运行，只读取当前用户的登录态，不上传任何凭据。
- 调用的是逆向自桌面端的非公开接口，官方调整后可能失效；届时更新脚本，不绕过限制。
- 积分归属遵循 WorkBuddy 官方活动规则。
- 商业化或大规模分发前，需自行评估目标平台的服务条款。

## License

MIT，见 [`LICENSE`](./LICENSE)。二次分发须保留原版权声明。
