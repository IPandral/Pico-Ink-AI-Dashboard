$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$mutex = [Threading.Mutex]::new($false,'Local\PicoInkDashboard')
try { $ownsMutex = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $ownsMutex = $true }
if (!$ownsMutex) { $mutex.Dispose(); exit }

$folder = "$env:LOCALAPPDATA\EinkDisplay"
$selectionFile = Join-Path $folder 'provider.txt'
$savedProvider = Get-Content -LiteralPath $selectionFile -ErrorAction SilentlyContinue
$providers = [ordered]@{
    Codex='Codex'
    Claude='Claude Code'
    Gemini='Gemini CLI'
    Antigravity='Antigravity'
    Copilot='GitHub Copilot'
    GitHub='GitHub CLI (API limits)'
}
$state = @{
    Provider = if ($savedProvider -and $providers.Contains($savedProvider)) {$savedProvider} else {'Codex'}
    Refresh = $true
    Exit = $false
}
$context = @{}
$items = @{}
$menu = [Windows.Forms.ContextMenuStrip]::new()
$null = $menu.Items.Add('Pico e-ink dashboard')
$menu.Items[0].Enabled = $false
foreach ($provider in $providers.Keys) {
    $context[$provider] = @{}
    $item = $menu.Items.Add($providers[$provider])
    $item.Tag = $provider
    $item.Add_Click({param($sender,$eventArgs) Select-Provider $sender.Tag})
    $items[$provider] = $item
}
$refresh = $menu.Items.Add('Refresh now')
$exit = $menu.Items.Add('Exit')
$tray = [Windows.Forms.NotifyIcon]::new()
$tray.Icon = [Drawing.SystemIcons]::Application
$tray.ContextMenuStrip = $menu
function Update-Tray {
    foreach ($key in $providers.Keys) { $items[$key].Checked = $state.Provider -eq $key }
    $name = $providers[$state.Provider]
    $tray.Text = "Pico e-ink dashboard - $name"
}
function Select-Provider([string]$provider) {
    if ($state.Provider -eq $provider) { return }
    $state.Provider = $provider
    Set-Content -LiteralPath $selectionFile -Value $provider -Encoding ASCII
    $state.Refresh = $true
    Update-Tray
}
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
