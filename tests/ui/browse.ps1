# Prev/Next in the viewer follow the overview: sort order, search, marked only, deletes.
. $PSScriptRoot\lib.ps1
function Follow($t){ $all=@(Rows 100); $i=[array]::IndexOf($all,(Cur)); $ok=$true; $n=0
  while($i -lt $all.Count-1 -and $n -lt 4){ VKey 0x27; $i++; $n++; if((Cur) -ne $all[$i] -or (Sel) -ne $all[$i]){ $ok=$false } }
  Ck "$t, next" ($ok -and $n) "$n steps, $(Title)"; VKey 0x25; Ck "$t, prev" ((Cur) -eq $all[$i-1]) (Cur) }
try {
  Reset-Prefs; $dir="$root\data"; New-Data $dir; Start-App "$dir\fox_01.png"; Open-Folder
  Header 300; $want=(Get-ChildItem $dir | Sort-Object LastWriteTime -Descending | % Name) -join ','; Ck 'sorted newest first' (((Rows 100) -join ',') -eq $want)
  while((Title) -notmatch '\((\d)/'){ VKey 0x25 }
  Follow 'by date'; Header 300; while((Title) -notmatch '\(([1-6])/'){ VKey 0x25 }; Follow 'by date, oldest first'
  Search 'v2'; $all=@(Rows 100); VKey 0x25; Ck 'steps into the matches' ($all -contains (Cur)) (Title)
  while([array]::IndexOf($all,(Cur)) -gt 0){ VKey 0x25 }; Follow 'search and date'
  $c=Cur; VKey 0x53; VKey 0x25; $c2=Cur; VKey 0x53; Ck 'S marks shown rows' (((Marked) -split ',' | sort) -join ',' -eq ((@($c,$c2) | sort) -join ',')) (Marked)
  Click-Ctl 1142; Ck 'marked only' ((Count) -eq 2); VKey 0x53; Ck 'unmarking hides the row' ((Count) -eq 1) (Title); VKey 0x27; Ck 'then on to the other one' ((Cur) -eq $c) (Cur); Click-Ctl 1142
  $all=@(Rows 100); while([array]::IndexOf($all,(Cur)) -gt 1){ VKey 0x25 }; while([array]::IndexOf($all,(Cur)) -lt 1){ VKey 0x27 }; $c=Cur
  VKey 0x2E; Start-Sleep -Milliseconds 1200; Ck 'Delete goes on to the next match' ((Cur) -eq $all[2] -and -not (Test-Path "$dir\$c")) "$c -> $(Cur)"; Ck 'the row is gone' ((Count) -eq 4)
  Search 'zebra'; VKey 0x27; if((Cur) -ne 'zebra_09.png'){ VKey 0x25 }; VKey 0x2E; Start-Sleep -Milliseconds 1200; Ck 'last match deleted: a neighbor' ((Cur) -and (Test-Path "$dir\$(Cur)")) (Title)
  Search ''; Ck 'viewer file selected again' ((Sel) -eq (Cur))
  [void][W]::PostMessageW($f,0x10,$Z,$Z); Start-Sleep -Milliseconds 700; $f=$null; $n=@(Get-ChildItem $dir | % Name); $i=[array]::IndexOf($n,(Cur)); if($i -eq $n.Count-1){ VKey 0x25; $i-- }; VKey 0x27; Ck 'overview closed: name order' ((Cur) -eq $n[$i+1]) (Cur)
} catch { Ck 'ran to the end' $false "$_ $($_.ScriptStackTrace)" }
Stop-App
