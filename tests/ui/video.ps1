# Video playback, with the videos in C:\test\testmovies (skipped without them).
. $PSScriptRoot\lib.ps1
Add-Type 'using System; using System.Runtime.InteropServices; public static class V { [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowExW(IntPtr p,IntPtr a,string c,string t); }'
function Vid($top){ $v=[V]::FindWindowExW($top,$Z,'TWPNGVIDEO',[NullString]::Value); if($v -ne $Z -and [W]::IsWindowVisible($v)){ $v }else{ $Z } }
function WaitVid($top,$old){ $sw=[Diagnostics.Stopwatch]::StartNew(); do { $v=Vid $top; if($v -ne $Z -and $v -ne $old){ Start-Sleep -Milliseconds 400; return $v }; Start-Sleep -Milliseconds 20 } while($sw.Elapsed.TotalSeconds -lt 12); $Z }
function Shot($h){ $r=New-Object W+R; [void][W]::GetWindowRect($h,[ref]$r); $b=New-Object Drawing.Bitmap 200,120; $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen([int](($r.l+$r.r)/2)-100,[int](($r.t+$r.b)/2)-60,0,0,$b.Size); $g.Dispose(); $s=for($y=5;$y -lt 120;$y+=10){ for($x=5;$x -lt 200;$x+=10){ $b.GetPixel($x,$y).GetBrightness() } }; $b.Dispose(); ,$s }
function Moves($h){ $a=Shot $h; Start-Sleep -Milliseconds 500; $b=Shot $h; $n=0; for($i=0;$i -lt $a.Count;$i++){ if([Math]::Abs($a[$i]-$b[$i]) -gt 0.012){ $n++ } }; [int](100*$n/$a.Count) }
$mov=Get-ChildItem "$root\testmovies" -Recurse -Filter *.mp4 -ErrorAction SilentlyContinue | Sort-Object FullName | Select-Object -Skip 4 -First 1
if(-not $mov){ L 'SKIP no videos'; return }
try {
  Reset-Prefs; Start-App $mov.FullName; [void][W]::PostMessageW([W]::GetDlgItem($d,1137),0xF5,$Z,$Z); $v=WaitVid $d $Z
  Ck 'plays' ($v -ne $Z -and (Moves $v) -gt 2); VKey 0x20; Ck 'Space pauses' ((Moves $v) -eq 0); $a=Shot $v; 1..6 | % { VKey 0xBE }; Ck 'frame step' (Compare-Object $a (Shot $v)); VKey 0x20
  VKey 0x7A; $w=Wait-Win 'TWPNGFULLVIEW' '' 5; $v=WaitVid $w $Z; Ck 'full screen plays' ($v -ne $Z -and (Moves $v) -gt 2)
  $n=0; 1..3 | % { [void][W]::PostMessageW($w,0x100,[IntPtr]0x27,[IntPtr]1); $o=$v; $v=WaitVid $w $o; if($v -ne $Z){ $n++ } }; Ck 'next video plays' ($n -eq 3) "$n of 3"
  $p.Refresh(); Ck 'memory' ($p.PrivateMemorySize64 -lt 400MB) "$([int]($p.PrivateMemorySize64/1MB)) MB"
  [void][W]::PostMessageW($w,0x100,[IntPtr]0x1B,[IntPtr]1); $v=WaitVid $d $Z; Ck 'back in the viewer it plays on' ($v -ne $Z -and (Moves $v) -gt 2)
} catch { Ck 'ran to the end' $false "$_ $($_.ScriptStackTrace)" }
Stop-App
