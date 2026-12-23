' Starts start-attendance.bat with no visible window
Set shell = CreateObject("WScript.Shell")
folder = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
shell.Run Chr(34) & folder & "\start-attendance.bat" & Chr(34), 0
