$ErrorActionPreference = 'Stop'
try {
    $inputData = [Console]::In.ReadToEnd() | ConvertFrom-Json
    if (!$inputData.rate_limits -and !$inputData.context_window.current_usage) { return }
    $data = [ordered]@{ at = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
    foreach ($window in 'five_hour','seven_day') {
        $limit = $inputData.rate_limits.$window
        if ($null -ne $limit.used_percentage -and $limit.resets_at) {
            $data[$window] = @{ used = $limit.used_percentage; reset = $limit.resets_at }
        }
    }
    $folder = "$env:LOCALAPPDATA\EinkDisplay"
    $path = Join-Path $folder 'claude-usage.json'
    $temp = Join-Path $folder ("claude-{0}.tmp" -f [guid]::NewGuid())
    $backup = "$temp.previous"
    try {
        [IO.File]::WriteAllText($temp, ($data | ConvertTo-Json -Compress))
        for ($attempt=0; $attempt -lt 3; $attempt++) {
            try {
                if ([IO.File]::Exists($path)) { [IO.File]::Replace($temp, $path, $backup) }
                else { [IO.File]::Move($temp, $path) }
                break
            } catch [IO.IOException] {
                if ($attempt -eq 2) { throw }
                Start-Sleep -Milliseconds 50
            }
        }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
        if ([IO.File]::Exists($backup)) { [IO.File]::Delete($backup) }
    }
    if ($data.Contains('five_hour')) {
        "Claude Code | 5h used {0:0.#}%" -f [double]$data.five_hour.used
    }
} catch {
    'Claude Code | Pico usage sync unavailable'
}


