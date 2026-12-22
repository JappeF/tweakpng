# A first scan of a big folder: every file is listed and found by name straight away.
. $PSScriptRoot\lib.ps1
function Status { [W]::Txt([W]::GetDlgItem($f,1125)) }
try {
  Reset-Prefs; $dir="$root\big"; $n=4000; Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory -Force $dir | Out-Null
  $png=Solid ([Drawing.Color]::Navy); for($i=0;$i -lt $n;$i++){ [W]::WritePng("$dir\img_$i.png",$png,"a boat, number $i`nSteps: 20, Seed: $(($i*7919)%100003), Model: m$($i%3)") }
  Start-App "$dir\img_5.png"
  [void][W]::PostMessageW([W]::GetDlgItem($d,1141),0xF5,$Z,$Z); $f=Wait-Win '#32770' 'Folder Ov' 10; $lv=[W]::GetDlgItem($f,1127); [void][W]::SetWindowPos($f,$Z,0,0,850,700,0)
  $sw=[Diagnostics.Stopwatch]::StartNew(); while((Count) -lt $n -and $sw.Elapsed.TotalSeconds -lt 5){ Start-Sleep -Milliseconds 20 }
  Ck 'all files listed at once' ((Count) -eq $n) "$($sw.ElapsedMilliseconds) ms, $(Status)"
  Search-Fast 'img_3999'; $s=Status; $r=(Rows 3) -join ','; Ck 'found by name before it is read' ($r -eq 'img_3999.png' -and $s -match '^Read') "$r, $s"   # typing takes longer than the scan
  Snap $f 'scanning.png'; Ck 'viewer position' ((Title) -match 'overview|/') (Title)
  Search 'model:m1'; $a=Count; $s=Status; Start-Sleep -Milliseconds 2500; $b=Count; Ck 'matches on settings come in' ($b -gt $a -or $s -notmatch '^Read') "$a then $b, $s"
  $sw.Restart(); while((Status) -notmatch 'files,' -and $sw.Elapsed.TotalSeconds -lt 45){ Start-Sleep -Milliseconds 200 }
  Start-Sleep -Milliseconds 300; Ck 'complete at the end' ((Count) -eq 1333) "$(Count) of 1333, $(Status)"
  Search ''; Header 400; Ck 'sorted on seed' ([W]::Cell($lv,0,2) -eq '0' -and [int][W]::Cell($lv,1,2) -le [int][W]::Cell($lv,2,2)) "$([W]::Cell($lv,0,2)) $([W]::Cell($lv,1,2)) $([W]::Cell($lv,2,2))"
} catch { Ck 'ran to the end' $false "$_ $($_.ScriptStackTrace)" }
Stop-App; Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
