$ErrorActionPreference = 'Stop'
$csv = 'D:\Adorable-heart-beta1\Adorable_heart_260901\CAN_FOCUS_260.csv'
$lines = [System.IO.File]::ReadAllLines($csv, [System.Text.Encoding]::UTF8)
$hdr = $lines[0].Split(',')
$rows = @()
for ($i = 1; $i -lt $lines.Length; $i++) {
  if ($lines[$i].Trim().Length -eq 0) { continue }
  $f = $lines[$i].Split(',')
  if ($f.Count -ne $hdr.Count) { Write-Output ('BADFIELDCOUNT L' + ($i+1) + ' got=' + $f.Count); continue }
  $o = @{}
  for ($k = 0; $k -lt $hdr.Count; $k++) { $o[$hdr[$k]] = $f[$k] }
  $o['line'] = $i + 1
  $rows += $o
}
Write-Output ('ROWS=' + $rows.Count)

# target allocation (22.2.3, bands = prologue/act1..act4 by depth 0/1-3/4-6/7-9/10+)
$TARGET = @{
  'A' = @(1,13,11,8,3); 'B' = @(0,1,14,11,5); 'C' = @(0,5,13,11,5); 'D' = @(0,13,12,9,4);
  'E' = @(0,10,10,10,3); 'F' = @(0,0,9,11,7); 'G' = @(0,0,7,8,5); 'R' = @(0,4,9,8,15); 'S' = @(0,0,2,2,1)
}

$byId = @{}
foreach ($r in $rows) {
  if ($byId.ContainsKey($r.id)) { Write-Output ('DUP_ID ' + $r.id) }
  $byId[$r.id] = $r
}

$err = 0
# 1) act band vs declared depth
foreach ($r in $rows) {
  $d = [int]$r.depth; $a = [int]$r.act
  $band = if ($d -le 0) { 0 } elseif ($d -le 3) { 1 } elseif ($d -le 6) { 2 } elseif ($d -le 9) { 3 } else { 4 }
  if ($band -ne $a) { Write-Output ('ACT_DEPTH_MISMATCH ' + $r.id + ' depth=' + $d + ' act=' + $a); $err++ }
}
# 2) prerequisite existence + depth = max(parent)+1
foreach ($r in $rows) {
  if ($r.prereq.Trim().Length -eq 0) { continue }
  $mx = -1
  foreach ($p in $r.prereq.Split(';')) {
    if ($p.Trim().Length -eq 0) { continue }
    if (-not $byId.ContainsKey($p)) { Write-Output ('MISSING_PREREQ ' + $r.id + ' -> ' + $p); $err++; continue }
    $pd = [int]$byId[$p].depth
    if ($pd -gt $mx) { $mx = $pd }
  }
  if ($mx -ge 0 -and ([int]$r.depth) -ne ($mx + 1)) { Write-Output ('DEPTH_NOT_MAXPLUS1 ' + $r.id + ' depth=' + $r.depth + ' parents_max=' + $mx); $err++ }
}
# 3) zero-cost must carry a flag
foreach ($r in $rows) {
  if ([double]$r.cost -eq 0 -and $r.flag.Trim().Length -eq 0) { Write-Output ('ZERO_COST_NO_FLAG ' + $r.id); $err++ }
}
# 4) roots must have relpos empty; non-roots must have relpos pointing at an existing id
foreach ($r in $rows) {
  $isRoot = ($r.prereq.Trim().Length -eq 0)
  if ($isRoot) {
    # OR-capstone pattern: a node with no prerequisite may still carry relpos (it is closed by `available`),
    # but the anchor must exist.
    if ($r.relpos.Trim().Length -gt 0 -and -not $byId.ContainsKey($r.relpos)) { Write-Output ('BAD_RELPOS ' + $r.id); $err++ }
    continue
  }
  if ($r.relpos.Trim().Length -eq 0) { Write-Output ('NO_RELPOS ' + $r.id); $err++ }
  elseif (-not $byId.ContainsKey($r.relpos)) { Write-Output ('BAD_RELPOS ' + $r.id + ' -> ' + $r.relpos); $err++ }
}
# 5) absolute coords + collisions (iterate until stable; independent of declared depth)
$cx = @{}; $cy = @{}
$pending = @($rows)
$guard = 0
while ($pending.Count -gt 0 -and $guard -lt 60) {
  $guard++
  $next = @()
  foreach ($r in $pending) {
    if ($r.relpos.Trim().Length -eq 0) {
      $cx[$r.id] = [double]$r.relx; $cy[$r.id] = [double]$r.rely
    } elseif ($cx.ContainsKey($r.relpos)) {
      $cx[$r.id] = $cx[$r.relpos] + [double]$r.relx
      $cy[$r.id] = $cy[$r.relpos] + [double]$r.rely
    } else { $next += $r; continue }
  }
  $pending = $next
}
foreach ($r in $pending) { Write-Output ('UNRESOLVED_RELPOS ' + $r.id + ' -> ' + $r.relpos); $err++ }
$seen = @{}
$xmin = 999; $xmax = -999; $ymin = 999; $ymax = -999
foreach ($r in $rows) {
  if (-not $cx.ContainsKey($r.id)) { continue }
  $key = $cx[$r.id].ToString() + ',' + $cy[$r.id].ToString()
  if ($seen.ContainsKey($key)) { Write-Output ('COORD_COLLISION ' + $r.id + ' and ' + $seen[$key] + ' at (' + $key + ')'); $err++ }
  else { $seen[$key] = $r.id }
  if ($cx[$r.id] -lt $xmin) { $xmin = $cx[$r.id] }
  if ($cx[$r.id] -gt $xmax) { $xmax = $cx[$r.id] }
  if ($cy[$r.id] -lt $ymin) { $ymin = $cy[$r.id] }
  if ($cy[$r.id] -gt $ymax) { $ymax = $cy[$r.id] }
}
Write-Output ('COORD_RANGE x=' + $xmin + '..' + $xmax + '  y=' + $ymin + '..' + $ymax + '  uniqueCells=' + $seen.Count)
# 6) lane x band counts vs target (band = 0 prologue, 1..4 acts; see check 1 for the mapping)
$lanes = $rows | ForEach-Object { $_.lane } | Select-Object -Unique
foreach ($L in ($lanes | Sort-Object)) {
  $cnt = @(0,0,0,0,0)
  foreach ($r in ($rows | Where-Object { $_.lane -eq $L })) { $cnt[[int]$r.act]++ }
  $tg = $TARGET[$L]
  $ok = $true
  for ($i = 0; $i -lt 5; $i++) { if ($cnt[$i] -gt $tg[$i]) { $ok = $false } }
  $tot = ($cnt | Measure-Object -Sum).Sum
  Write-Output ('LANE ' + $L + ' P/1-4=' + ($cnt -join '/') + ' target=' + ($tg -join '/') + ' total=' + $tot + '/' + (($tg | Measure-Object -Sum).Sum) + $(if ($ok) { '' } else { '   <<< OVER TARGET' }))
}
# 6b) prologue budget: depth 0 must be exactly the global root, 1 node / 5 points
$d0 = @($rows | Where-Object { [int]$_.depth -eq 0 })
foreach ($r in $d0) {
  if ($r.id -ne 'CAN_A1_01') { Write-Output ('ROOT_NOT_GLOBAL_START ' + $r.id); $err++ }
  if ($r.prereq.Trim().Length -gt 0) { Write-Output ('ROOT_HAS_PREREQ ' + $r.id); $err++ }
  if ([double]$r.cost -gt 5) { Write-Output ('PROLOGUE_COST_OVER ' + $r.id + ' cost=' + $r.cost); $err++ }
}
if ($d0.Count -gt 1) { Write-Output ('PROLOGUE_NODES ' + $d0.Count + ' > 1 (7-day budget allows only one)'); $err++ }
$prologuePoints = 0
foreach ($r in $d0) { $prologuePoints += [double]$r.cost }
if ($prologuePoints -gt 7) { Write-Output ('PROLOGUE_BUDGET ' + $prologuePoints + ' > 7 points'); $err++ }
Write-Output ('PROLOGUE nodes=' + $d0.Count + ' points=' + $prologuePoints + ' (budget 7)')
# 6c) per-band budget report (1 point = 7 days; anchors: 1936-02-21 / 1937-06-01 / 1939-09-01)
$bandPts = @(0,0,0,0,0); $bandNodes = @(0,0,0,0,0)
foreach ($r in $rows) {
  $b = [int]$r.act
  $bandNodes[$b]++
  $bandPts[$b] += [double]$r.cost
}
Write-Output ('BANDS nodes=' + ($bandNodes -join '/') + ' points=' + (($bandPts | ForEach-Object { [int]$_ }) -join '/'))
foreach ($g in ($rows | Where-Object { [double]$_.cost -eq 0 } | Sort-Object depth)) {
  $need = New-Object System.Collections.Generic.Queue[string]
  foreach ($p in $g.prereq.Split(';')) { if ($p.Trim().Length -gt 0) { $need.Enqueue($p.Trim()) } }
  $seenN = @{}
  while ($need.Count -gt 0) {
    $cur = $need.Dequeue()
    if ($seenN.ContainsKey($cur)) { continue }
    $seenN[$cur] = 1
    if (-not $byId.ContainsKey($cur)) { continue }
    foreach ($p in $byId[$cur].prereq.Split(';')) { if ($p.Trim().Length -gt 0) { $need.Enqueue($p.Trim()) } }
  }
  $c = [double]$g.cost
  foreach ($k in $seenN.Keys) { if ($byId.ContainsKey($k)) { $c += [double]$byId[$k].cost } }
  Write-Output ('  GATE ' + $g.id + ' d=' + $g.depth + ' mandatory_prereqs=' + $seenN.Count + ' min_cost_to_open=' + [int]$c + ' points = ' + ([int]$c * 7) + ' days')
}
# 7) cost stats + empty reward pattern / missing search_filters
$costs = $rows | ForEach-Object { [double]$_.cost }
$sum = ($costs | Measure-Object -Sum).Sum
Write-Output ('COST nodes=' + $costs.Count + ' sum=' + $sum + ' avg=' + [Math]::Round($sum/$costs.Count,2) + ' zero=' + (($costs | Where-Object { $_ -eq 0 }).Count) + ' totalDays=' + ($sum*7))
$noReward = @($rows | Where-Object { $_.reward.Trim().Length -eq 0 })
$noFilter = @($rows | Where-Object { $_.filter.Trim().Length -eq 0 })
Write-Output ('NO_REWARD_PATTERN=' + $noReward.Count + '  NO_SEARCH_FILTER=' + $noFilter.Count)
# 8) forward refs in excl (allowed, listed for tracking)
$fwd = @()
foreach ($r in $rows) {
  if ($r.excl.Trim().Length -eq 0) { continue }
  foreach ($e in $r.excl.Split(';')) { if ($e.Trim().Length -gt 0 -and -not $byId.ContainsKey($e)) { $fwd += ($r.id + ' -> ' + $e) } }
}
Write-Output ('FORWARD_EXCL_REFS=' + $fwd.Count)
$fwd | ForEach-Object { Write-Output ('   ' + $_) }
# 9) mutual_exclusive must be symmetric and siblings (vanilla writes both directions)
$asym = @()
foreach ($r in $rows) {
  if ($r.excl.Trim().Length -eq 0) { continue }
  foreach ($e in $r.excl.Split(';')) {
    $t = $e.Trim()
    if ($t.Length -eq 0 -or -not $byId.ContainsKey($t)) { continue }
    $back = @($byId[$t].excl.Split(';') | ForEach-Object { $_.Trim() })
    if ($back -notcontains $r.id) { $asym += ($r.id + ' -> ' + $t + ' but not back') }
    if ([int]$byId[$t].depth -ne [int]$r.depth) { $asym += ($r.id + ' d' + $r.depth + ' vs ' + $t + ' d' + $byId[$t].depth + ' NOT SIBLINGS') }
  }
}
if ($asym.Count -gt 0) { $err += $asym.Count }
Write-Output ('EXCL_ASYMMETRY=' + $asym.Count)
$asym | ForEach-Object { Write-Output ('   ' + $_) }
Write-Output ('ERRORS=' + $err)
Write-Output 'ALLDONE'
