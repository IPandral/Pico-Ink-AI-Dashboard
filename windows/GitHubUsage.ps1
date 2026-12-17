function Get-GitHubReading {
    param([string]$Source)
    $endpoint = if ($Source -eq 'GitHub') {'rate_limit'} else {'copilot_internal/user'}
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo.FileName = (Get-Command gh.exe -ErrorAction Stop).Source
    $process.StartInfo.Arguments = "api --hostname github.com $endpoint"
    $process.StartInfo.UseShellExecute = $false
    $process.StartInfo.CreateNoWindow = $true
    $process.StartInfo.RedirectStandardOutput = $true
    $process.StartInfo.RedirectStandardError = $true
    $process.StartInfo.EnvironmentVariables['GH_PROMPT_DISABLED'] = '1'
    try {
        $null = $process.Start()
        $output = $process.StandardOutput.ReadToEndAsync()
        $errors = $process.StandardError.ReadToEndAsync()
        if (!$process.WaitForExit(10000)) {
            $process.Kill()
            throw 'GitHub timed out'
        }
        if ($process.ExitCode -ne 0) { throw 'Check gh auth status and account access' }
        $response = $output.Result | ConvertFrom-Json
    } finally { $process.Dispose() }

    if ($Source -eq 'GitHub') {
        foreach ($name in 'core','graphql') {
            $limit = $response.resources.$name
            if ($limit.limit -gt 0 -and $null -ne $limit.remaining) {
                @{label=if ($name -eq 'core') {'REST'} else {'GRAPHQL'}
                  remaining=$limit.remaining; total=$limit.limit; resetsAt=$limit.reset}
            }
        }
    } else {
        $labels = [ordered]@{premium_interactions='PREMIUM';chat='CHAT';completions='COMPLETIONS'}
        foreach ($name in $labels.Keys) {
            $limit = $response.quota_snapshots.$name
            if (!$limit.has_quota -or $limit.unlimited -or $limit.entitlement -le 0) { continue }
            $remaining = $limit.quota_remaining
            if ($null -eq $remaining) { $remaining = $limit.remaining }
            if ($null -eq $remaining) { continue }
            $reset = [long]$limit.quota_reset_at
            if (!$reset -and $response.quota_reset_date_utc) {
                $reset = [datetimeoffset]::Parse($response.quota_reset_date_utc).ToUnixTimeSeconds()
            }
            @{label=$labels[$name];remaining=$remaining;total=$limit.entitlement;resetsAt=$reset}
        }
    }
}

function Write-GitHubUsage {
    try {
        $windows = @(Get-GitHubReading $Provider | Select-Object -First 2)
        $footer = if ($windows.Count) {'REMAINING   /   GITHUB.COM'} else {'No metered quota available'}
    } catch {
        $windows = @()
        $footer = 'Check gh login or account access'
    }
    $g.FillRectangle($ink,147,23,2,81)
    for ($index=0; $index -lt 2; $index++) {
        $center = 74+148*$index
        $item = $windows[$index]
        if (!$item) {
            Write-Label '--' $center 31 30
            Write-Label 'Unavailable' $center 90 12
            continue
        }
        Write-Label $item.label $center 19 12
        $value = '{0:0.#}' -f [double]$item.remaining
        $size = [math]::Min(31,[int](198/$value.Length))
        Write-Label $value $center 33 $size
        $g.DrawRectangle([Drawing.Pens]::Black,($center-60),68,120,8)
        $g.FillRectangle($ink,($center-58),70,[int](117*[math]::Min(1.0,[double]$item.remaining/$item.total)),5)
        Write-Label "of $($item.total)" $center 90 12
    }
    $g.FillRectangle($ink,0,107,296,1)
    Write-Label $footer 148 109 12
    return @{primary=$windows[0];secondary=$windows[1]}
}
