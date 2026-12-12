#Requires -Version 5.1
<#
  WorkBuddy 签到工具 · 一键安装自检
  做三件事：定位桌面端运行时 → 跑离线自检 → 打印可粘贴的定时任务命令。
  不写注册表、不改客户端配置、不落盘任何凭据。
#>
param([switch]$Quiet)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$js = Join-Path $here 'bin\wb_buddy_auto.js'

if (-not (Test-Path $js)) {
    Write-Output '{"result":"MISSING_JS","report":"缺少 bin\wb_buddy_auto.js，请完整克隆仓库"}'
    exit 2
}

# --- 1. 定位运行时 -------------------------------------------------------
# 5.12.x 起顶层 WorkBuddy.exe 只是启动器（只打印 activation-log 就退出），
# 真正的 Electron 二进制在 versions\<ver>\WorkBuddy-app.exe。
$exe = $null

if ($env:WORKBUDDY_EXE -and (Test-Path $env:WORKBUDDY_EXE)) {
    $exe = $env:WORKBUDDY_EXE
}

if (-not $exe) {
    $root = Join-Path $env:LOCALAPPDATA 'Programs\WorkBuddy\versions'
    if (Test-Path $root) {
        $exe = Get-ChildItem $root -Directory |
            Sort-Object { try { [version]$_.Name } catch { [version]'0.0' } } -Descending |
            ForEach-Object { Join-Path $_.FullName 'WorkBuddy-app.exe' } |
            Where-Object { Test-Path $_ } |
            Select-Object -First 1
    }
}

if (-not $exe) {
    foreach ($p in @(
        (Join-Path $env:LOCALAPPDATA 'Programs\WorkBuddy\WorkBuddy.exe'),
        (Join-Path $env:ProgramFiles 'WorkBuddy\WorkBuddy.exe')
    )) {
        if ($p -and (Test-Path $p)) { $exe = $p; break }
    }
}

if (-not $exe) {
    Write-Output '{"result":"RUNTIME_NOT_FOUND","report":"未找到 WorkBuddy 桌面端，请先安装并登录"}'
    exit 1
}

# --- 2. 离线自检 ---------------------------------------------------------
# 子进程输出是 UTF-8；5.1 默认按控制台代码页解码，中文会乱码。
$prevEncoding = [Console]::OutputEncoding
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$env:ELECTRON_RUN_AS_NODE = '1'
$out = & $exe $js --doctor 2>$null | Out-String
Write-Output $out.Trim()

# 用 ASCII 关键字判定，避免 JSON 解析受编码影响
$ready = $out -match '"result"\s*:\s*"AUTH_READY"'

try { [Console]::OutputEncoding = $prevEncoding } catch { }

if (-not $ready) {
    Write-Output '{"result":"NOT_READY","report":"自检未通过。请确认已在 WorkBuddy 桌面端登录，然后重跑本脚本"}'
    exit 1
}

# --- 3. 输出定时任务命令 -------------------------------------------------
if (-not $Quiet) {
    Write-Output ''
    Write-Output 'OK。把下面这行原样写入每日定时任务的 prompt：'
    Write-Output ''
    Write-Output ('ELECTRON_RUN_AS_NODE=1 "{0}" "{1}"' -f $exe, $js)
}

exit 0
