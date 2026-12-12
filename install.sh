#!/bin/sh
# WorkBuddy 签到工具 · 一键安装自检（macOS / Linux）
# 定位桌面端运行时 -> 离线自检 -> 打印可粘贴的定时任务命令
set -eu

here="$(cd "$(dirname "$0")" && pwd)"
js="$here/bin/wb_buddy_auto.js"

if [ ! -f "$js" ]; then
    echo '{"result":"MISSING_JS","report":"缺少 bin/wb_buddy_auto.js，请完整克隆仓库"}'
    exit 2
fi

exe="${WORKBUDDY_EXE:-}"
if [ -z "$exe" ]; then
    for p in \
        "/Applications/WorkBuddy.app/Contents/MacOS/WorkBuddy" \
        "$HOME/Applications/WorkBuddy.app/Contents/MacOS/WorkBuddy"
    do
        if [ -x "$p" ]; then exe="$p"; break; fi
    done
fi

if [ -z "$exe" ]; then
    echo '{"result":"RUNTIME_NOT_FOUND","report":"未找到 WorkBuddy 桌面端，请先安装并登录"}'
    exit 1
fi

out="$(ELECTRON_RUN_AS_NODE=1 "$exe" "$js" --doctor 2>/dev/null || true)"
printf '%s\n' "$out"

case "$out" in
    *'"result":"AUTH_READY"'*) : ;;
    *)
        echo '{"result":"NOT_READY","report":"自检未通过。请确认已在 WorkBuddy 桌面端登录，然后重跑本脚本"}'
        exit 1
        ;;
esac

echo ""
echo "OK。把下面这行原样写入每日定时任务的 prompt："
echo ""
echo "ELECTRON_RUN_AS_NODE=1 \"$exe\" \"$js\""
