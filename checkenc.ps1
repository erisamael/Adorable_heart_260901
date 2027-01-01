param([string]$p = 'D:\Adorable-heart-beta1\Adorable_heart_260901\CAN_FOCUS_PREVIEW.html')
$bytes = [System.IO.File]::ReadAllBytes($p)
$bom = ($bytes.Length -gt 2 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
$t = [System.Text.Encoding]::UTF8.GetString($bytes)
$lf = ([regex]::Matches($t, "(?<!`r)`n")).Count
$cr = ([regex]::Matches($t, "`r(?!`n)")).Count
$lines = @($t -split "`r`n").Count
Write-Output ('FILE=' + (Split-Path $p -Leaf) + ' BOM=' + $bom + ' BYTES=' + $bytes.Length + ' CRLF_LINES=' + $lines + ' LONE_LF=' + $lf + ' LONE_CR=' + $cr)
