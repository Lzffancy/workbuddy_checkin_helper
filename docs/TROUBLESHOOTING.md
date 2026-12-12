# 故障排查

## 1. 只有 activation-log，没有 JSON

现象：

```
activation-log launch version=5.12.3 pendingRevision=0
activation-log launch child-started pid=74172
```

原因：命中的 `%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe` 是启动器，不是 Electron 运行时。5.12.x 起顶层 exe 退化，只转交子进程就退出。

判断：真实运行时的路径形如 `%LOCALAPPDATA%\Programs\WorkBuddy\versions\<ver>\WorkBuddy-app.exe`。

处理：

1. 列出版本目录，取最新版本号：
   ```bash
   ls -d "$LOCALAPPDATA/Programs/WorkBuddy/versions/"*/
   ```
2. 显式指定运行时重跑：
   ```bash
   ELECTRON_RUN_AS_NODE=1 "<versions>/<ver>/WorkBuddy-app.exe" wb_buddy_auto.js
   ```
3. 该脚本已内置版本目录探测（按版本号降序优先），若仍失败，用 `WORKBUDDY_EXE` 环境变量锁定路径。

注意：客户端升级后旧版本目录可能被清理，路径带版本号不可长期硬编码。

## 2. NO_AUTH / AUTH_REJECTED

含义：找不到本地凭据，或凭据无法用 sym-v1 解密。

排查顺序：

1. 跑 `node wb_buddy_auto.js --doctor`，看 `result` 与 `runtime`。
2. `RUNTIME_NOT_FOUND` → 见第 1 节。
3. `AUTH_READY` 但正式运行失败 → 登录态可能已过期，让用户在桌面端重新登录。
4. 凭据文件常位于 `%LOCALAPPDATA%\CodeBuddyExtension\Data\Public\auth\workbuddy-desktop.info`；存在但解密失败说明运行时不对，不是文件损坏。

不要连续重试，不要尝试自行解密或复制凭据文件。

## 3. 签到成功但旅行未派

`travel.dispatch` 会给出原因：

- `daily_limit_reached` → 今日名额已用完，正常状态，不必处理。
- `traveling` → 已有一趟在途，等回来即可。
- 其它 → 记录原文，下次运行时复现再查。

## 4. 结果字段对照

| 码 | 处理 |
|----|------|
| `CLAIMED` | 本次领取成功 |
| `ALREADY` | 今日已签，幂等命中 |
| `NO_AUTH` | 见第 2 节，需人工重新登录 |
| `AUTH_REJECTED` | 凭据被拒，需人工 |
| `RUNTIME_NOT_FOUND` | 见第 1 节 |
| `ERROR` | 记录 `report` 原文，最多重跑一次 |
