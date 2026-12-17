# Run from the repository root under Windows PowerShell.
$ErrorActionPreference = 'Stop'
$folder = Join-Path $env:LOCALAPPDATA 'EinkDisplay'
New-Item -ItemType Directory -Path $folder -Force | Out-Null
$keyPath = Join-Path $folder 'pair.bin'
if (!(Test-Path $keyPath)) {
    $key = New-Object byte[] 32
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($key) } finally { $rng.Dispose() }
    $file = [IO.File]::Open($keyPath, [IO.FileMode]::CreateNew)
    try { $file.Write($key,0,32) } finally { $file.Dispose() }
}
if ((Get-Item $keyPath).Length -ne 32) { throw 'Existing pairing key has an unexpected length.' }
Copy-Item "$PSScriptRoot\windows\*.ps1", "$PSScriptRoot\windows\*.cjs" $folder
Push-Location $folder
try { & .\make-font.ps1 } finally { Pop-Location }
$startup = [Environment]::GetFolderPath('Startup')
$link = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $startup 'Pico Usage.lnk'))
$link.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$link.Arguments = '-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $folder + '\Monitor.ps1"'
$link.WorkingDirectory = $folder
$link.Save()
Write-Output "Installed to $folder. Follow the firmware steps in README.md."
