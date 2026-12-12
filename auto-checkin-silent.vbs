' WorkBuddy 签到助手 · 静默执行
' 用法：把本文件（或其快捷方式）放进启动文件夹 shell:startup，登录后自动签到
' 删除即可取消
' 自动定位同目录下的 daily-checkin.bat，不依赖本机绝对路径。
Dim fso, sh, here
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
here = fso.GetParentFolderName(WScript.ScriptFullName)
WScript.Sleep 45000
sh.Run """" & here & "\daily-checkin.bat""", 0, False
