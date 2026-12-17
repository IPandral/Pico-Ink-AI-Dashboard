$base="$env:LOCALAPPDATA\EinkDisplay"
$key=[IO.File]::ReadAllBytes("$base\pair.bin")
$port=48296
$ascii=[Text.Encoding]::ASCII
function Get-Tag([byte[]]$bytes) {
    $h=[Security.Cryptography.HMACSHA256]::new($key)
    try {return ,$h.ComputeHash($bytes)} finally {$h.Dispose()}
}
function Test-Tag([byte[]]$a,[byte[]]$b) {
    return [Convert]::ToBase64String($a) -ceq [Convert]::ToBase64String($b)
}
function Find-Panel {
    $udp=[Net.Sockets.UdpClient]::new()
    try {
        $udp.EnableBroadcast=$true
        $udp.Client.ReceiveTimeout=3000
        $q=$ascii.GetBytes('INK2')+[guid]::NewGuid().ToByteArray()
        [byte[]]$msg=$q+(Get-Tag $q)
        $null=$udp.Send($msg,$msg.Length,'255.255.255.255',$port)
        $peer=[Net.IPEndPoint]::new([Net.IPAddress]::Any,0)
        $reply=$udp.Receive([ref]$peer)
        if (!(Test-Tag $reply (Get-Tag ($ascii.GetBytes('here')+$q)))) { throw 'Discovery failed' }
        $peer.Address.ToString()
    } finally { $udp.Dispose() }
}
function Send-Image([byte[]]$pixels) {
    $ip=Get-Content "$base\ip.txt" -ErrorAction SilentlyContinue
    foreach ($attempt in 0,1) {
        $client=[Net.Sockets.TcpClient]::new()
        try {
            if (!$ip -or $attempt) { $ip=Find-Panel }
            if (!$client.ConnectAsync($ip,$port).Wait(3500)) {throw 'Pico offline'}
            $stream=$client.GetStream()
            $stream.ReadTimeout=15000
            $stream.WriteTimeout=4000
            $reader=[IO.BinaryReader]::new($stream)
            $nonce=$reader.ReadBytes(16)
            if ($nonce.Length -ne 16 -or !(Test-Tag ($reader.ReadBytes(32)) (Get-Tag ($ascii.GetBytes('panel')+$nonce)))) { throw 'Panel authentication failed' }
            [byte[]]$packet=$pixels+(Get-Tag ($ascii.GetBytes('image')+$nonce+$pixels))
            $stream.Write($packet,0,$packet.Length)
            $signature=$reader.ReadBytes(32)
            $response=$reader.ReadBytes(512)
            if (!(Test-Tag $signature (Get-Tag ($ascii.GetBytes('done')+$nonce+$response)))) {throw 'Invalid confirmation'}
            if ($attempt -or !(Test-Path "$base\ip.txt")) {$ip | Set-Content "$base\ip.txt" -Encoding ASCII}
            return $ascii.GetString($response)
        } catch {if ($attempt) {throw} else {Write-Verbose $_.Exception.Message}}
        finally { $client.Dispose() }
    }
}

