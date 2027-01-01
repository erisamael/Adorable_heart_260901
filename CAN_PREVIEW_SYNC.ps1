# Regenerates the layout data inside CAN_FOCUS_PREVIEW.html from CAN_FOCUS_260.csv.
# Structural JS lives in the HTML between /*XX-start*/ markers; this script only replaces marker contents.
# Run after editing the CSV:  powershell -NoProfile -ExecutionPolicy Bypass -File CAN_PREVIEW_SYNC.ps1
$ErrorActionPreference = 'Stop'
$dir  = 'D:\Adorable-heart-beta1\Adorable_heart_260901'
$csv  = Join-Path $dir 'CAN_FOCUS_260.csv'
$html = Join-Path $dir 'CAN_FOCUS_PREVIEW.html'
$enc  = New-Object System.Text.UTF8Encoding($false)

$rows = @(Import-Csv $csv | Where-Object { $_.id -and $_.id.Trim().Length -gt 0 -and $_.id -ne 'id' })
if ($rows.Count -eq 0) { Write-Output 'NO ROWS'; exit 1 }

# --- resolve relative coordinates (same algorithm as CAN_FOCUS_VALIDATE.ps1) ---
$cx = @{}; $cy = @{}
$pending = $rows; $guard = 0
while ($pending.Count -gt 0 -and $guard -lt 80) {
  $guard++
  $next = @()
  foreach ($r in $pending) {
    $rp = $r.relpos.Trim()
    if ($rp.Length -eq 0) { $cx[$r.id] = [double]$r.relx; $cy[$r.id] = [double]$r.rely }
    elseif ($cx.ContainsKey($rp)) { $cx[$r.id] = $cx[$rp] + [double]$r.relx; $cy[$r.id] = $cy[$rp] + [double]$r.rely }
    else { $next += $r }
  }
  $pending = $next
}
if ($pending.Count -gt 0) {
  foreach ($r in $pending) { Write-Output ('UNRESOLVED ' + $r.id + ' -> ' + $r.relpos) }
  Write-Output 'refusing to rewrite the preview'; exit 1
}

$xv = @($cx.Values); $yv = @($cy.Values)
$xmin = ($xv | Measure-Object -Minimum).Minimum
$xmax = ($xv | Measure-Object -Maximum).Maximum
$ymin = ($yv | Measure-Object -Minimum).Minimum
$ymax = ($yv | Measure-Object -Maximum).Maximum

function Band([int]$d) { if ($d -le 0) { 0 } elseif ($d -le 3) { 1 } elseif ($d -le 6) { 2 } elseif ($d -le 9) { 3 } else { 4 } }
function JsEsc([string]$s) {
  if ($null -eq $s) { return '' }
  $s = $s -replace '\\', '\\\\'
  $s = $s -replace "'", "\'"
  $s = $s -replace "`r", ''
  $s = $s -replace "`n", ' '
  return $s
}

$bandName = @(
  '序幕 · 旧秩序的裂缝 d0（→1936-02-21 黑色星期二）',
  '一幕 · 萧条与自救 d1-3（→北美战争点燃 / 1937-06 兜底）',
  '二幕 · 北美燃烧，晴空观望 d4-6（→自己决定介入）',
  '三幕 · 晴空介入北美 d7-9（→NA_has_been_united / 1939-09+）',
  '四幕 · 世界大战与晴空秩序 d10-13（≥1939-09-01）'
)
$bandRange = @( @(0,0), @(1,3), @(4,6), @(7,9), @(10,$ymax) )
$bandCount = @(0,0,0,0,0)
$depthProf = @{}
$laneBand  = @{}
foreach ($L in @('A','B','C','D','E','F','G','R','S')) { $laneBand[$L] = @(0,0,0,0,0) }

$nodes = New-Object System.Collections.Generic.List[string]
foreach ($r in $rows) {
  $d = [int]$r.depth
  $cost = [double]$r.cost
  $band = Band $d
  $bandCount[$band]++
  if ($depthProf.ContainsKey($d)) { $depthProf[$d] = $depthProf[$d] + 1 } else { $depthProf[$d] = 1 }
  $laneBand[$r.lane][$band]++

  $pr = @($r.prereq.Split(';') | ForEach-Object { $_.Trim() } | Where-Object { $_.Length -gt 0 })
  $kind = 'plain'
  if ($pr.Count -eq 0) { $kind = 'root' }
  elseif ($r.id -match '[A-Z]1_01$') { $kind = 'root' }
  elseif ($cost -eq 0) { $kind = 'act' }
  elseif ($cost -ge 12) { $kind = 'final' }
  elseif ($r.flag -match 'route' -and $r.excl.Trim().Length -gt 0) { $kind = 'route' }

  $bits = @()
  if ($r.filter.Trim().Length -gt 0) { $bits += ('筛选 ' + ($r.filter -replace 'FOCUS_FILTER_', '')) }
  if ($r.reward.Trim().Length -gt 0) { $bits += ('reward ' + $r.reward) }
  if ($r.flag.Trim().Length -gt 0)  { $bits += ('flag ' + $r.flag) }
  if ($r.note.Trim().Length -gt 0)  { $bits += $r.note.Trim() }
  $note = ($bits -join ' ｜ ')

  $o  = "{n:'" + (JsEsc $r.id) + "',t:'" + (JsEsc $r.title) + "',a:'" + (JsEsc $r.lane) + "'"
  $o += ',x:' + ([int]$cx[$r.id]) + ',y:' + ([int]$cy[$r.id])
  $o += ',c:' + ([int]($cx[$r.id] - $xmin)) + ',r:' + ([int]($cy[$r.id] - $ymin))
  $o += ',d:' + [int]($cost * 7) + ',cost:' + $cost + ',depth:' + $d + ',band:' + $band
  $o += ",kind:'" + $kind + "'"
  if ($pr.Count -gt 0) {
    $reqs = ($pr | ForEach-Object { "'" + (JsEsc $_) + "'" }) -join ','
    $o += ",req:'" + (JsEsc $pr[0]) + "',reqs:[" + $reqs + ']'
  }
  $rel = $r.relpos.Trim()
  if ($rel.Length -eq 0) { $rel = $r.id }
  $o += ",rel:'" + (JsEsc $rel) + "',ox:" + [double]$r.relx + ',oy:' + [double]$r.rely
  $ex = $r.excl.Split(';')[0].Trim()
  if ($ex.Length -gt 0) { $o += ",excl:'" + (JsEsc $ex) + "'" }
  $fl = $r.filter.Split(';')[0].Trim()
  if ($fl.Length -gt 0) { $o += ",filter:'" + (JsEsc $fl) + "'" }
  $o += ",note:'" + (JsEsc $note) + "'}"
  $nodes.Add('  ' + $o)
}

$acts = @()
for ($i = 0; $i -lt 5; $i++) {
  $r0 = $bandRange[$i][0] - $ymin
  $r1 = $bandRange[$i][1] - $ymin
  $acts += "{n:'" + (JsEsc ('[' + $i + '] ' + $bandName[$i])) + "',r0:$r0,r1:$r1,k:" + $bandCount[$i] + '}'
}

$maxDepth = ($depthProf.Keys | Measure-Object -Maximum).Maximum
$prof = @()
for ($i = 0; $i -le $maxDepth; $i++) {
  $v = 0; if ($depthProf.ContainsKey($i)) { $v = $depthProf[$i] }
  $prof += $v
}

$tg = @{ 'A'=@(1,13,11,8,3); 'B'=@(0,1,14,11,5); 'C'=@(0,5,13,11,5); 'D'=@(0,13,12,9,4);
         'E'=@(0,10,10,10,3); 'F'=@(0,0,9,11,7); 'G'=@(0,0,7,8,5); 'R'=@(0,4,9,8,15); 'S'=@(0,0,2,2,1) }
$nm = @{ 'A'='A 国本'; 'B'='B 新英格兰'; 'C'='C 民生'; 'D'='D 工业'; 'E'='E 陆军'; 'F'='F 海空军'; 'G'='G 外交/终局'; 'R'='R 独立与战争'; 'S'='S 危机与侧枝' }
$mrows = New-Object System.Collections.Generic.List[string]
$sumTgt = @(0,0,0,0,0); $sumDone = @(0,0,0,0,0)
foreach ($L in @('A','B','C','D','E','F','G','R','S')) {
  $tot = 0; for ($i = 0; $i -lt 5; $i++) { $tot += $laneBand[$L][$i] }
  for ($i = 0; $i -lt 5; $i++) { $sumTgt[$i] += $tg[$L][$i]; $sumDone[$i] += $laneBand[$L][$i] }
  $mrows.Add("  ['" + (JsEsc $nm[$L]) + "'," + ($tg[$L] -join ',') + ",$tot,[" + ($laneBand[$L] -join ',') + ']]')
}

$txt = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes($html))
if ($txt.Length -gt 0 -and $txt[0] -eq [char]0xFEFF) { $txt = $txt.Substring(1) }
# keep the file uniformly CRLF: mixed endings break line-based edits (they merge LF-only runs into one "line")
$txt = $txt.Replace("`r`n", "`n").Replace("`n", "`r`n")
foreach ($m in @('DATA','ACTS','PROF','MROWS')) {
  if ($txt.IndexOf('/*' + $m + '-START*/') -lt 0) { Write-Output ('MARKER MISSING: ' + $m); exit 1 }
}
function InjectMarked([string]$content, [string]$mark, [string]$body) {
  $s = '/*' + $mark + '-START*/'
  $e = '/*' + $mark + '-END*/'
  $i = $content.IndexOf($s); $j = $content.IndexOf($e)
  if ($i -lt 0 -or $j -lt 0) { return $content }
  return $content.Substring(0, $i + $s.Length) + "`r`n" + $body + "`r`n" + $content.Substring($j)
}

$profBody = "const PROF={'JAP':[9,26,39,47,51,44,39,21,13,14,13,20,26,12,4,7,16,14,12,9,9,3],`r`n " +
  "'GER':[8,22,51,65,55,45,52,47,34,26,16,10,5,2],`r`n " +
  "'CZE':[5,21,41,40,40,46,34,24,16,7,1],`r`n " +
  "'AST':[9,14,19,20,13,9,5,5],`r`n " +
  "'CAN 旧':[12,27,35,36,25,13,10,4],`r`n " +
  "'CAN 已写':[" + ($prof -join ',') + "]};`r`n " +
  "const PCOL={'JAP':'#8fbf5a','GER':'#b9c2cc','CZE':'#4fb3d1','AST':'#a98fd1','CAN 旧':'#c96a5a','CAN 已写':'#e0b64a'};"

$txt = InjectMarked $txt 'DATA' ('const F = [' + "`r`n" + ($nodes -join ",`r`n") + "`r`n];")
$txt = InjectMarked $txt 'ACTS' ('const ACTS=[' + ($acts -join ',') + '];')
$txt = InjectMarked $txt 'PROF' $profBody
$txt = InjectMarked $txt 'MROWS' ('const MROWS=[' + ($mrows -join ",`r`n") + '];')

[System.IO.File]::WriteAllText($html, $txt, $enc)
Write-Output ('NODES=' + $nodes.Count + '/' + $rows.Count + '  x=' + $xmin + '..' + $xmax + '  y=' + $ymin + '..' + $ymax)
Write-Output ('BANDS P/1-4=' + ($bandCount -join '/') + '  target=' + ($sumTgt -join '/') + '  done=' + ($sumDone -join '/'))
Write-Output ('DEPTH_LAYERS=' + ($maxDepth + 1))
