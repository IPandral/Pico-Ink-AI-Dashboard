$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$mutex = [Threading.Mutex]::new($false,'Local\PicoInkDashboard')
try { $ownsMutex = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $ownsMutex = $true }
if (!$ownsMutex) { $mutex.Dispose(); exit }

$folder = "$env:LOCALAPPDATA\EinkDisplay"
$selectionFile = Join-Path $folder 'provider.txt'
$state = @{
    Provider = if ((Get-Content -LiteralPath $selectionFile -ErrorAction SilentlyContinue) -eq 'Claude') {'Claude'} else {'Codex'}
    Refresh = $true
    Exit = $false
}
$context = @{'Codex'=@{};'Claude'=@{}}
$menu = [Windows.Forms.ContextMenuStrip]::new()
$null = $menu.Items.Add('Pico e-ink dashboard')
$menu.Items[0].Enabled = $false
$codex = $menu.Items.Add('Codex')
$claude = $menu.Items.Add('Claude Code')
$refresh = $menu.Items.Add('Refresh now')
$exit = $menu.Items.Add('Exit')
$tray = [Windows.Forms.NotifyIcon]::new()
$tray.Icon = [Drawing.SystemIcons]::Application
$tray.ContextMenuStrip = $menu
function Update-Tray {
    $codex.Checked = $state.Provider -eq 'Codex'
    $claude.Checked = $state.Provider -eq 'Claude'
    $name = if ($claude.Checked) {'Claude Code'} else {'Codex'}
    $tray.Text = "Pico e-ink dashboard - $name"
}
function Select-Provider([string]$provider) {
    if ($state.Provider -eq $provider) { return }
    $state.Provider = $provider
    Set-Content -LiteralPath $selectionFile -Value $provider -Encoding ASCII
    $state.Refresh = $true
    Update-Tray
}
$codex.Add_Click({ Select-Provider 'Codex' })
$claude.Add_Click({ Select-Provider 'Claude' })
$refresh.Add_Click({ $state.Refresh = $true })
$exit.Add_Click({ $state.Exit = $true })
Update-Tray
$tray.Visible = $true

$next = [datetime]::MinValue
$worker = $null
try {
    while (!$state.Exit) {
        [Windows.Forms.Application]::DoEvents()
        if ($worker -and $pending.IsCompleted) {
            try {
                $message = $worker.EndInvoke($pending) -join ' '
                if ($worker.Streams.Error.Count) { $message = $worker.Streams.Error[0].Exception.Message }
            } catch {
                $message = $_.Exception.Message
            } finally {
                $worker.Dispose()
                $worker = $null
            }
            "$(Get-Date) $sentProvider $message" | Set-Content -LiteralPath (Join-Path $folder 'status.txt')
        }
        $now = Get-Date
        if (!$worker -and ($state.Refresh -or $now -ge $next -or $next -gt $now.AddSeconds(30))) {
            $state.Refresh = $false
            $next = $now.AddTicks(300000000 - (($now.Ticks + 150000000) % 300000000))
            $sentProvider = $state.Provider
            $worker = [PowerShell]::Create()
            $null = $worker.AddCommand((Join-Path $PSScriptRoot 'Dashboard.ps1')).
                AddParameter('Send').
                AddParameter('Provider',$sentProvider).
                AddParameter('State',$context[$sentProvider]).
                AddParameter('Rotate180',(Test-Path -LiteralPath (Join-Path $PSScriptRoot 'rotate.flag')))
            $pending = $worker.BeginInvoke()
        }
        Start-Sleep -Milliseconds 100
    }
} finally {
    if ($worker) { $worker.Stop(); $worker.Dispose() }
    $tray.Visible = $false
    $tray.Dispose()
    $menu.Dispose()
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}

