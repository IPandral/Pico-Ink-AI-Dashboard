Add-Type -AssemblyName System.Drawing
$map=@()
foreach($size in 12,13){
 $font=[Drawing.Font]::new('Segoe UI',$size,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
 foreach($ch in '0123456789:/-C AMPONTUEWDHFRISResinmhdt'.ToCharArray() | Select-Object -Unique){
    $bmp=[Drawing.Bitmap]::new(26,20)
    $g=[Drawing.Graphics]::FromImage($bmp)
    $g.TextRenderingHint='SingleBitPerPixelGridFit'
    $g.DrawString([string]$ch,$font,[Drawing.Brushes]::White,0,0)
    $cols=@()
    for($x=0;$x -lt 26;$x++){
        $bits=0
        for($y=0;$y -lt 16;$y++){if($bmp.GetPixel($x,$y).R){$bits=$bits -bor (1 -shl $y)}}
        if ($bits -or $cols.Count){$cols+=$bits}
    }
    while($cols.Count -and !$cols[-1]){$cols=@($cols | Select-Object -SkipLast 1)}
    if($ch -eq ' '){$cols=@(0,0,0)}
    $map+="$size$ch" + "="+($cols -join ',')
    $bmp.Dispose(); $g.Dispose()
 }
 $font.Dispose()
}
$map | Set-Content glyphs.txt -Encoding ascii


