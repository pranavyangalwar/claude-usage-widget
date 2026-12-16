[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ErrorActionPreference = 'Stop'

$dir = Join-Path $env:LOCALAPPDATA 'ClaudeUsageWidget'
New-Item -ItemType Directory -Force -Path $dir | Out-Null

$base = 'https://raw.githubusercontent.com/pranavyangalwar/claude-usage-widget/main'
foreach ($f in 'ClaudeUsageWidget.ps1', 'ClaudeUsageWidget.vbs') {
    Invoke-WebRequest -Uri "$base/$f" -OutFile (Join-Path $dir $f) -UseBasicParsing
}

$usage = Join-Path $dir 'usage.json'
if (-not (Test-Path $usage)) {
    Set-Content -Path $usage -Value '{"updated":null,"rate_limits":null}' -Encoding ascii
}

$startup = [Environment]::GetFolderPath('Startup')
Remove-Item -Path (Join-Path $startup 'ClaudeUsageWidget.vbs') -ErrorAction SilentlyContinue
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut((Join-Path $startup 'ClaudeUsageWidget.lnk'))
$link.TargetPath = 'wscript.exe'
$link.Arguments = '"' + (Join-Path $dir 'ClaudeUsageWidget.vbs') + '"'
$link.Save()

Start-Process -FilePath 'wscript.exe' -ArgumentList ('"' + (Join-Path $dir 'ClaudeUsageWidget.vbs') + '"')
Write-Host 'Claude usage widget installed. It starts at every login.'
