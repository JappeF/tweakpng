# Thumbnails in the overview: every row shows the color of its own image.
. $PSScriptRoot\lib.ps1
function Colors { $o=New-Object W+R; [void][W]::ClientToScreen($lv,[ref]$o); $b=New-Object Drawing.Bitmap 1,1; $g=[Drawing.Graphics]::FromImage($b); $res=@()
  $w=New-Object W+R; [void][W]::GetWindowRect($lv,[ref]$w); $c=Count; $top=[int][W]::Send($lv,0x1027,$Z,$Z)
  for($i=$top;$i -lt $c;$i++){ $q=[W]::Rect($lv,$i,1); $y=$o.t+[int](($q.t+$q.b)/2); if($y -gt $w.b-30){ break }; $g.CopyFromScreen($o.l+[int](($q.l+$q.r)/2),$y,0,0,$b.Size); $p=$b.GetPixel(0,0); $k=$cols[[array]::IndexOf($files,[W]::Cell($lv,$i,0))]
    $res+=([Math]::Abs($p.R-(($k -shr 16) -band 255))+[Math]::Abs($p.G-(($k -shr 8) -band 255))+[Math]::Abs($p.B-($k -band 255))) -lt 24 }
  $g.Dispose(); $b.Dispose(); ,$res }
function Settle { $sw=[Diagnostics.Stopwatch]::StartNew(); [void][W]::SetCursorPos(1300,800); do { Start-Sleep -Milliseconds 200; $r=Colors } while($r -contains $false -and $sw.Elapsed.TotalSeconds -lt 12); $script:ms=$sw.ElapsedMilliseconds; ,$r }
try {
  Reset-Prefs; New-Data "$root\data"; Start-App "$root\data\fox_01.png"; Open-Folder; $q=[W]::Rect($lv,0,0); $h0=$q.b-$q.t; Snap $f 'off.png'
  Click-Ctl 1147; $r=Settle; $q=[W]::Rect($lv,0,0); Ck 'on: higher rows' ($q.b-$q.t -gt 70) "$h0 -> $($q.b-$q.t)"; Ck 'colors match the files' ($r.Count -gt 4 -and $r -notcontains $false) "$($r.Count) rows, $ms ms"; Snap $f 'on.png'
  Header 420; $r=Settle; Ck 'after sorting' ($r -notcontains $false) "$($r.Count) rows"
  [void][W]::Send($lv,0x115,[IntPtr]7,$Z); $r=Settle; Ck 'after scrolling down' ($r.Count -gt 2 -and $r -notcontains $false) "$($r.Count) rows"
  Search 'v2'; $r=Settle; Ck 'with a search' ($r.Count -eq 5 -and $r -notcontains $false) "$($r.Count) rows"
  RowClick 1 'box'; Ck 'checkbox works' (((Marked) -split ',').Count -eq 1 -and (Marked)) (Marked); RowClick 2 'txt'; Ck 'selecting works' ((Sel) -eq (Rows)[2]) (Sel); Snap $f 'sel.png'
  Click-Ctl 1147; $q=[W]::Rect($lv,0,0); Ck 'off: rows back to normal' ($q.b-$q.t -eq $h0) "$($q.b-$q.t)"; Snap $f 'off2.png'
} catch { Ck 'ran to the end' $false "$_ $($_.ScriptStackTrace)" }
Stop-App
