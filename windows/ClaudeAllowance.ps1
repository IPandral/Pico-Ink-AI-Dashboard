param([string]$CacheFile = "$env:LOCALAPPDATA\EinkDisplay\claude-usage.json")

function Get-ClaudeAllowance {
    $limits = @{primary=$null;secondary=$null}
    if (!(Test-Path -LiteralPath $CacheFile)) {
        return @{Data=$limits;Stale=$true}
    }
    $snapshot = Get-Content -LiteralPath $CacheFile -Raw | ConvertFrom-Json
    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    foreach ($entry in @(@{Source='five_hour';Target='primary'},@{Source='seven_day';Target='secondary'})) {
        $limit = $snapshot.($entry.Source)
        if ($null -ne $limit.used -and $limit.used -ge 0 -and $limit.used -le 100 -and $limit.reset -gt $now) {
            $limits[$entry.Target] = @{ usedPercent = [double]$limit.used; resetsAt = [long]$limit.reset }
        }
    }
    return @{Data=$limits;Stale=($now-[long]$snapshot.at -gt 120)}
}
