# The search syntax. Expected files come from the same rules New-Data uses.
. $PSScriptRoot\lib.ps1
function Q($q,[scriptblock]$want){ $e=@(for($i=0;$i -lt 12;$i++){ if(& $want $i){ $files[$i] } }) -join ','; Search-Fast $q; $g=(Rows 20) -join ','; Ck "search  $q" ($g -eq $e) "$(@($g -split ',' | ? {$_}).Count) files$(if($g -ne $e){", want $e got $g"})" }
try {
  Reset-Prefs; New-Data "$root\data"; Start-App "$root\data\fox_01.png"; Open-Folder; Snap $f 'hint.png'
  Search '"red sky" -v2'; Ck 'typed in' (((Rows) -join ',') -eq 'fox_01.png,fox_03.png,robot_01.png,robot_03.png,zebra_09.png') ((Rows) -join ',')
  Q 'fox' { $files[$args[0]] -match 'fox' }
  Q 'red snow' { $args[0]%2 }
  Q '"red sky"' { $args[0]%2 }
  Q '"sky red"' { $false }
  Q '-fox' { $files[$args[0]] -notmatch 'fox' }
  Q 'v2 -robot' { $files[$args[0]] -match 'v2' -and $files[$args[0]] -notmatch 'robot' }
  Q 'seed:3157' { $args[0] -eq 1 }
  Q 'seed:315' { $args[0] -lt 2 }
  Q 'steps:2' { -not ($args[0]%2) }
  Q 'cfg:1' { -not ($args[0]%4) }
  Q 'model:beta' { $args[0] -ge 6 }
  Q '-model:beta fox' { $files[$args[0]] -match 'fox' -and $args[0] -lt 6 }
  Q 'lora:' { $args[0]%5 -eq 0 }
  Q 'lora:ink' { $args[0]%5 -eq 0 }
  Q '-lora:' { $args[0]%5 }
  Q 'neg:watermark' { -not ($args[0]%3) }
  Q 'prompt:watermark' { $false }
  Q 'file:v2' { $files[$args[0]] -match 'v2' }
  Q 'prompt:"blue sky at"' { -not ($args[0]%2) }
  Q 'size:320' { $true }
  Q 'fox|robot' { $files[$args[0]] -match 'fox|robot' }
  Q 'zebra | castle v2|09' { $files[$args[0]] -match 'zebra|castle_02' }
  Q '-fox|robot' { $files[$args[0]] -notmatch 'fox|robot' }
  Q 'seed:3150|3157' { $args[0] -lt 2 }
  Q '-seed:3150|3157' { $args[0] -ge 2 }
  Q 'model:alpha | zebra' { $args[0] -lt 6 -or $args[0] -eq 11 }
  Q '"red sky"|castle' { $args[0]%2 -or $args[0] -lt 3 }
  Q 'fox|' { $files[$args[0]] -match 'fox' }
  Q '|fox' { $files[$args[0]] -match 'fox' }
  Q '"fox|robot"' { $false }
  Q 'nokey:zzz' { $false }
  Q '' { $true }
} catch { Ck 'ran to the end' $false "$_ $($_.ScriptStackTrace)" }
Stop-App
