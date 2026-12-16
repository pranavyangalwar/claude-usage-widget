$ErrorActionPreference = 'SilentlyContinue'

Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -match 'ClaudeUsageWidget\.ps1' -and $_.ProcessId -ne $PID } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

$startup = [Environment]::GetFolderPath('Startup')
Remove-Item -Path (Join-Path $startup 'ClaudeUsageWidget.lnk'), (Join-Path $startup 'ClaudeUsageWidget.vbs') -Force
Remove-Item -Path (Join-Path $env:LOCALAPPDATA 'ClaudeUsageWidget') -Recurse -Force

Write-Host 'Claude usage widget removed. If you set up a "Refresh Claude usage widget" scheduled task in Claude, delete it in the Scheduled section.'
