function Write-LocalUsage {
    $folder = Join-Path $env:LOCALAPPDATA "EinkDisplay\$Provider"
    $log = Join-Path $folder ($now.ToString('yyyy-MM-dd') + '.csv')
    $calls = 0
    $secondaryCount = 0L
    $last = 0L
    if (Test-Path -LiteralPath $log) {
        foreach ($record in (Get-Content -LiteralPath $log)) {
            if ($Provider -eq 'Antigravity' -and $record -match '^(\d{10}),(model|tool)$') {
                if ($Matches[2] -eq 'model') { $calls++ } else { $secondaryCount++ }
                $last = [math]::Max($last, [long]$Matches[1])
            } elseif ($Provider -eq 'Gemini' -and $record -match '^(\d{10}),(\d{1,15})$') {
                $calls++
                $secondaryCount += [long]$Matches[2]
                $last = [math]::Max($last, [long]$Matches[1])
            }
        }
    }
    $reset = ([datetimeoffset]$now.LocalDateTime.Date.AddDays(1)).ToUnixTimeSeconds()
    $g.FillRectangle($ink,147,23,2,81)
    Write-Label 'MODEL CALLS' 74 21 13
    Write-Label $(if ($Provider -eq 'Gemini') {'TOKENS'} else {'TOOL USES'}) 222 21 13
    Write-Label "$calls" 74 36 31
    $formatted = $secondaryCount.ToString('N0',[cultureinfo]::InvariantCulture)
    $size = [math]::Min(31,[int](207/$formatted.Length))
    Write-Label $formatted 222 (36+[int]((31-$size)*0.65)) $size
    foreach ($x in 74,222) {
        $g.FillRectangle($ink,($x-58),73,116,1)
        Write-Label 'Local midnight' $x 90 11
    }
    $g.FillRectangle($ink,0,107,296,1)
    $footer = "TODAY   /   Waiting for $Provider"
    if ($last) {
        $time = [datetimeoffset]::FromUnixTimeSeconds($last).ToLocalTime().ToString('h:mm tt')
        $footer = "LOCAL TODAY   /   Last event $time"
    }
    Write-Label $footer 148 109 12
    return @{primary=@{resetsAt=$reset};secondary=@{resetsAt=$reset}}
}
