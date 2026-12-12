' WorkBuddy 每日签到 · 静默执行
' 用法：把本文件（或其快捷方式）放进启动文件夹 shell:startup，登录后自动签到
' 删除即可取消
Dim sh
Set sh = CreateObject("WScript.Shell")
WScript.Sleep 45000
sh.Run """C:\Users\fancy\tools\workbuddy-checkin\daily-checkin.bat""", 0, False
