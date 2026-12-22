# Selecting and marking in the Folder Overview while a search is active.
. $PSScriptRoot\lib.ps1
try {
  Reset-Prefs; New-Data "$root\data"; Start-App "$root\data\fox_01.png"; Open-Folder
  Ck 'all files, viewer file selected' ((Count) -eq 12 -and (Sel) -eq 'fox_01.png')
  Search 'fox v2'; Ck 'search on names' (((Rows) -join ',') -eq 'fox_02_v2.png,fox_04_v2.png') ((Rows) -join ',')
  Search 'v2'; $v=@(Rows); Ck 'five v2 files' ($v.Count -eq 5) ($v -join ',')
  RowClick 0 'box'; RowClick 2 'box'; Ck 'click checkboxes' ((Marked) -eq "$($v[0]),$($v[2])") (Marked)
  RowClick 1 'txt'; Press 0x20; Ck 'Space marks the row' ((Marked) -eq "$($v[0]),$($v[1]),$($v[2])") (Marked)
  RowClick 3 'txt' 0x11; Ck 'Ctrl+click' ((Sel) -eq "$($v[1]),$($v[3])"); Press 0x20; Ck 'Space on a mixed selection marks all' ((Marked) -eq ($v[0..3] -join ',')) (Marked)
  Press 0x20; Ck 'Space again unmarks them' ((Marked) -eq "$($v[0]),$($v[2])") (Marked)
  RowClick 0 'txt'; RowClick 2 'txt' 0x10; Ck 'Shift+click' ((Sel) -eq ($v[0..2] -join ',')) (Sel)
  Search 'v2 fox'; Ck 'narrower search keeps what matches' ((Sel) -eq 'fox_02_v2.png,fox_04_v2.png' -or (Sel) -eq 'fox_02_v2.png') (Sel)
  Search ''; Ck 'and so does clearing it' ((Sel) -match 'fox_02_v2.png') (Sel); Ck 'marks stay' ((Marked) -eq "$($v[0]),$($v[2])") (Marked)
  Search 'v2'; RowClick 1 'txt'; Press 0x0D; Start-Sleep -Milliseconds 800; Ck 'Enter opens the row' ((Cur) -eq $v[1]) (Title)
  Header 14; Ck 'header checkbox marks the shown rows' ((Marked) -eq ($v -join ',')); Search ''; Ck 'only those' (((Marked) -split ',').Count -eq 5) (Marked)
  Snap $f 'end.png'
} catch { Ck 'ran to the end' $false "$_ $($_.ScriptStackTrace)" }
Stop-App
