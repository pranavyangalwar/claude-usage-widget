Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
CreateObject("WScript.Shell").Run "powershell -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & dir & "\ClaudeUsageWidget.ps1""", 0, False
