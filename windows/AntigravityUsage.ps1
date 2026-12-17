# Read only the aggregate quota summary from a running local Antigravity app.
function Get-AntigravityBuckets {
    $directory = Join-Path $HOME '.gemini\antigravity\daemon'
    $hubs = Get-ChildItem -LiteralPath $directory -Filter 'hub_*.json' -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending
    foreach ($file in $hubs) {
        try {
            $hub = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
            $port = [int]$hub.httpPort
            if (!$hub.csrfToken -or $port -lt 1 -or $port -gt 65535) { continue }
            $process = Get-Process -Id $hub.pid -ErrorAction Stop
            if ($process.ProcessName -ne 'language_server') { continue }
            $listener = Get-NetTCPConnection -State Listen -LocalPort $port -OwningProcess $process.Id -ErrorAction Stop
            if (!$listener) { continue }
            $uri = "http://127.0.0.1:$port/exa.language_server_pb.LanguageServerService/RetrieveUserQuotaSummary"
            $headers = @{'X-Codeium-Csrf-Token'=$hub.csrfToken;'Connect-Protocol-Version'='1'}
            $result = Invoke-RestMethod -Uri $uri -Method Post -Body '{}' -ContentType 'application/json' -Headers $headers -TimeoutSec 5 -MaximumRedirection 0 -ErrorAction Stop
            if ($result.response.groups) { return $result.response.groups }
        } catch { continue }
    }
    throw 'Antigravity quota unavailable'
}

function Write-AntigravityUsage {
    $values = @{}
    try {
        foreach ($group in (Get-AntigravityBuckets)) {
            foreach ($bucket in $group.buckets) {
                if ($bucket.bucketId -notin 'gemini-5h','gemini-weekly','3p-5h','3p-weekly') { continue }
                $fraction = $bucket.remainingFraction
                if ($null -ne $fraction -and $fraction -ge 0 -and $fraction -le 1) {
                    $values[$bucket.bucketId] = [math]::Round(100 * [double]$fraction)
                }
            }
        }
    } catch { $values.Clear() }
    $g.FillRectangle($ink,147,22,2,103)
    foreach ($index in 0,1) {
        $center = 74 + 148*$index
        $groupId = @('gemini','3p')[$index]
        Write-Label @('GEMINI','CLAUDE + GPT')[$index] $center 20 14
        foreach ($window in '5h','weekly') {
            $top = if ($window -eq '5h') { 37 } else { 91 }
            $key = "$groupId-$window"
            $percent = if ($values.ContainsKey($key)) { "$($values[$key])%" } else { '--' }
            Write-Label $(if ($window -eq '5h') {'5 HOUR'} else {'WEEKLY'}) ($center-36) ($top+7) 12
            Write-Label $percent ($center+27) $top 23
            $g.DrawRectangle([Drawing.Pens]::Black,($center-61),($top+28),122,6)
            if ($values.ContainsKey($key)) {
                $g.FillRectangle($ink,($center-59),($top+30),[int](119*$values[$key]/100),3)
            }
        }
    }
    # The firmware draws two black countdowns here. Leave the centre free for a label.
    $g.FillRectangle($ink,0,79,296,12)
    Write-Label 'LEFT' 148 78 10 $paper
    if (!$values.Count) {
        $g.FillRectangle($paper,0,20,296,56)
        Write-Label 'Quota unavailable' 148 24 17
        Write-Label 'Open Antigravity and sign in' 148 49 13
    }
    return @{primary=$null;secondary=$null}
}
