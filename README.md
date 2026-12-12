# WorkBuddy 签到工具

一条命令完成 WorkBuddy「Buddy 加油站」每日积分签到与派猫猫旅行。幂等、只读本机登录态、不打印任何凭据。

这不是插件，是一个命令行工具。装法就是克隆 + 跑一个脚本。

## 用法

```bash
git clone https://github.com/Lzffancy/workbuddy_checkin_helper.git ~/.workbuddy/tools/wb-checkin
cd ~/.workbuddy/tools/wb-checkin

# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
# macOS
sh ./install.sh
```

脚本做三件事：定位 WorkBuddy 桌面端运行时 → 离线自检（`--doctor`）→ 打印定时任务该用的那行命令。打印出来长这样：

```
ELECTRON_RUN_AS_NODE=1 "C:\...\versions\5.12.3\WorkBuddy-app.exe" "C:\...\bin\wb_buddy_auto.js"
```

把这一行原样写进每日定时任务的 prompt 即可。建议建两条：`FREQ=DAILY;BYHOUR=9;BYMINUTE=30` 与 `FREQ=DAILY;BYHOUR=21;BYMINUTE=0`，互为兜底。

## 直接运行

```bash
# 完整签到 + 旅行（幂等）
node bin/wb_buddy_auto.js

# 离线自检登录态，不解密、不联网
node bin/wb_buddy_auto.js --doctor
```

没有 `node` 时用桌面端二进制替代，即 install 脚本打印的那一行。除上述两种入口外不支持其它参数。

## 输出

单行 JSON，只看这几个字段：

| 字段 | 含义 |
|------|------|
| `success` | 是否执行成功 |
| `checkin_result` | `CLAIMED` 本次领到 / `ALREADY` 今日已签 |
| `checkin.streak_days` | 连签天数 |
| `checkin.total_credits` | 累计积分 |
| `travel.result` | `OK` 或失败原因 |

`raw` 字段含完整请求响应，仅排查用，不要转发。

## 故障

| 现象 | 原因与处理 |
|------|-----------|
| 只有 `activation-log`、没有 JSON | 命中了启动器。改用 `versions\<ver>\WorkBuddy-app.exe`，不要用顶层 `WorkBuddy.exe` |
| `RUNTIME_NOT_FOUND` | 没装或没找到桌面端；非常规安装路径时设 `WORKBUDDY_EXE` 指过去 |
| `NO_AUTH` / `AUTH_REJECTED` | 登录态失效，重开桌面端登录后重跑，不要连续重试 |
| `NOT_READY`（install 脚本） | 同上，先登录再跑 install |

## 来源

fork 自 [xifan/workBuddyIntegral](https://github.com/xifanCode/workBuddyIntegral)，MIT License。相对原版只改了一处：Windows 运行时优先扫描 `versions\<ver>\WorkBuddy-app.exe`，因为 5.12.x 起顶层 exe 退化为启动器，原版会静默空跑。原作者说明见 [`README-原作者说明.md`](./README-原作者说明.md)。

## License

MIT，见 [`LICENSE`](./LICENSE)。二次分发须保留原版权声明。

调用的是桌面端非公开接口，官方调整后可能失效；届时更新脚本，不绕过限制。积分归属遵循官方活动规则。
