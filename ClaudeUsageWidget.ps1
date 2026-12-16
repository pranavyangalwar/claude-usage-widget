Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$usageFile = Join-Path $PSScriptRoot 'usage.json'
$brush = New-Object Windows.Media.BrushConverter

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Topmost="True" ShowInTaskbar="False" SizeToContent="WidthAndHeight" ResizeMode="NoResize">
  <Border Background="#661C1B1A" CornerRadius="8" Padding="8,4" BorderBrush="#26FFFFFF" BorderThickness="1" Width="150">
    <StackPanel>
      <DockPanel>
        <TextBlock Text="Usage" Foreground="#FFD97757" FontWeight="SemiBold" FontSize="9" FontFamily="Segoe UI"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
          <TextBlock Name="Refresh" Text="&#x27F3;" Foreground="#88FFFFFF" Cursor="Hand" FontSize="12" Margin="0,0,8,0"/>
          <TextBlock Name="Close" Text="&#x2715;" Foreground="#88FFFFFF" Cursor="Hand" FontSize="12"/>
        </StackPanel>
      </DockPanel>
      <DockPanel Margin="0,2,0,0">
        <TextBlock Text="5h" Foreground="#CCF5F4EF" FontSize="9" FontFamily="Segoe UI" VerticalAlignment="Bottom"/>
        <TextBlock Name="PctA" Text="--" Foreground="#FFF5F4EF" FontSize="13" FontWeight="SemiBold" FontFamily="Segoe UI" HorizontalAlignment="Right"/>
      </DockPanel>
      <Grid Height="4" Margin="0,2,0,1">
        <Border Background="#22FFFFFF" CornerRadius="2"/>
        <Border Name="BarA" Background="#FFD97757" CornerRadius="3" HorizontalAlignment="Left" Width="0"/>
      </Grid>
      <TextBlock Name="ResetA" Text="" Foreground="#99F5F4EF" FontSize="7" FontFamily="Segoe UI"/>
      <DockPanel Margin="0,2,0,0">
        <TextBlock Text="Week" Foreground="#CCF5F4EF" FontSize="9" FontFamily="Segoe UI" VerticalAlignment="Bottom"/>
        <TextBlock Name="PctW" Text="--" Foreground="#FFF5F4EF" FontSize="13" FontWeight="SemiBold" FontFamily="Segoe UI" HorizontalAlignment="Right"/>
      </DockPanel>
      <Grid Height="4" Margin="0,2,0,1">
        <Border Background="#22FFFFFF" CornerRadius="2"/>
        <Border Name="BarW" Background="#FFD97757" CornerRadius="3" HorizontalAlignment="Left" Width="0"/>
      </Grid>
      <TextBlock Name="ResetW" Text="" Foreground="#99F5F4EF" FontSize="7" FontFamily="Segoe UI"/>
      <TextBlock Name="Foot" Text="" Foreground="#66F5F4EF" FontSize="6" FontFamily="Segoe UI" Margin="0"/>
    </StackPanel>
  </Border>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
$ui = @{}
foreach ($n in 'Close','Refresh','Foot','PctA','BarA','ResetA','PctW','BarW','ResetW') { $ui[$n] = $win.FindName($n) }
$wa = [Windows.SystemParameters]::WorkArea
$win.Left = $wa.Right - 160; $win.Top = $wa.Top + 20
$win.Add_MouseLeftButtonDown({ $win.DragMove() })
$ui.Close.Add_MouseLeftButtonDown({ param($s, $e) $e.Handled = $true; $win.Close() })
$ui.Refresh.Add_MouseLeftButtonDown({ param($s, $e) $e.Handled = $true; Update-Ui })

function Set-Plan($limit, $pct, $bar, $reset) {
    if ($null -eq $limit -or $null -eq $limit.used_percentage) {
        $pct.Text = '--'; $bar.Width = 0; $reset.Text = 'waiting for Claude Code to report'
        return
    }
    $p = [Math]::Round([double]$limit.used_percentage)
    $pct.Text = "$p%"
    $bar.Width = 134 * [Math]::Min(100, $p) / 100
    $bar.Background = $brush.ConvertFromString($(if ($p -ge 90) { '#FFE5484D' } elseif ($p -ge 70) { '#FFE9A23B' } else { '#FFD97757' }))
    $r = $limit.resets_at
    if ($null -eq $r) { $reset.Text = ''; return }
    $at = if ($r -is [string] -and $r -notmatch '^\d+(\.\d+)?$') { [DateTime]::Parse($r).ToUniversalTime() } else { [DateTime]::new(1970, 1, 1, 0, 0, 0, 0, 'Utc').AddSeconds([double]$r) }
    $left = $at - [DateTime]::UtcNow
    $reset.Text = if ($left.TotalSeconds -le 0) { 'resetting' } elseif ($left.TotalHours -ge 24) { 'Resets in {0}d {1}h' -f $left.Days, $left.Hours } else { 'Resets in {0}h {1:00}m' -f [int][Math]::Floor($left.TotalHours), $left.Minutes }
}

function Update-Ui {
    $rl = $null; $ui.Foot.Text = 'no data yet'
    if (Test-Path $usageFile) {
        try {
            $d = Get-Content $usageFile -Raw | ConvertFrom-Json
            $rl = $d.rate_limits
            $age = [DateTime]::UtcNow - [DateTime]::Parse($d.updated).ToUniversalTime()
            $ui.Foot.Text = if ($age.TotalMinutes -lt 1) { 'updated just now' } else { 'updated {0} min ago' -f [int][Math]::Floor($age.TotalMinutes) }
        } catch {}
    }
    Set-Plan $rl.five_hour $ui.PctA $ui.BarA $ui.ResetA
    Set-Plan $rl.seven_day $ui.PctW $ui.BarW $ui.ResetW
}

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(5)
$timer.Add_Tick({ Update-Ui })
Update-Ui
$timer.Start()
[void]$win.ShowDialog()
