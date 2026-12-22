# Helpers for the UI tests: they click and type in the real program with the real mouse and
# keyboard, so only run them on a desktop nobody is using (see README.md).
$name=[IO.Path]::GetFileNameWithoutExtension($MyInvocation.PSCommandPath)
$root='C:\test'; $out="$root\out"; $exe='C:\src\tweakpng\Release64\tweakpng.exe'
$log="$out\log.txt"
# run.ps1 reads the log meanwhile, which can lock it for a moment: a result must not get lost.
function L($t){ $m="{0:HH:mm:ss.f} {1,-7} {2}" -f (Get-Date),$name,$t; for($try=0;$try -lt 100;$try++){ try { Add-Content $log $m -ErrorAction Stop; return } catch { Start-Sleep -Milliseconds 20 } }; throw "cannot write $log" }
function Ck($t,$ok,$x){ L ("{0} {1} {2}" -f $(if($ok){'PASS'}else{'FAIL'}),$t,$(if($x){"[$x]"})) }
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System; using System.Text; using System.Runtime.InteropServices;
public static class W {
 public delegate bool P(IntPtr h, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
 [DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr h, out int pid);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern IntPtr SendMessageW(IntPtr h, int m, IntPtr w, StringBuilder s);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern IntPtr SendMessageW(IntPtr h, int m, IntPtr w, string s);
 public static IntPtr SetText(IntPtr h,string s){ return SendMessageW(h,0xC,IntPtr.Zero,s); }
 [DllImport("user32.dll",EntryPoint="SendMessageW")] public static extern IntPtr Send(IntPtr h, int m, IntPtr w, IntPtr l);
 [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, int m, IntPtr w, IntPtr l);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr h, int id);
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x,int y,int w,int hh,int f);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
 [DllImport("user32.dll")] public static extern void mouse_event(int f,int x,int y,int d,IntPtr e);
 [DllImport("user32.dll")] public static extern void keybd_event(byte vk,byte sc,int f,IntPtr e);
 [DllImport("user32.dll")] public static extern int MapVirtualKeyW(int c,int t);
 [DllImport("user32.dll")] public static extern short VkKeyScanW(char c);
 [StructLayout(LayoutKind.Sequential)] public struct R { public int l,t,r,b; }
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
 [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref R r);
 [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(int a,bool i,int p);
 [DllImport("kernel32.dll")] static extern IntPtr VirtualAllocEx(IntPtr p,IntPtr a,IntPtr s,int t,int pr);
 [DllImport("kernel32.dll")] static extern bool WriteProcessMemory(IntPtr p,IntPtr a,byte[] b,IntPtr n,IntPtr o);
 [DllImport("kernel32.dll")] static extern bool ReadProcessMemory(IntPtr p,IntPtr a,byte[] b,IntPtr n,IntPtr o);
 static IntPtr pr, mem;
 public static void Attach(int pid){ pr=OpenProcess(0x38,false,pid); mem=VirtualAllocEx(pr,IntPtr.Zero,(IntPtr)4096,0x3000,4); }
 static uint[] crc;
 static uint Crc(byte[] b,int from){ if(crc==null){ crc=new uint[256]; for(uint n=0;n<256;n++){ uint c=n; for(int k=0;k<8;k++) c=(c&1)!=0 ? 0xEDB88320^(c>>1) : c>>1; crc[n]=c; } } uint r=0xFFFFFFFF; for(int i=from;i<b.Length;i++) r=crc[(r^b[i])&255]^(r>>8); return ~r; }
 // A copy of the PNG in `png` with a "parameters" text chunk after its header.
 public static void WritePng(string file,byte[] png,string text){ byte[] d=Encoding.GetEncoding(28591).GetBytes("tEXtparameters\0"+text); uint c=Crc(d,0); int n=d.Length-4;
   using(var f=System.IO.File.Create(file)){ f.Write(png,0,33); f.Write(new byte[]{(byte)(n>>24),(byte)(n>>16),(byte)(n>>8),(byte)n},0,4); f.Write(d,0,d.Length); f.Write(new byte[]{(byte)(c>>24),(byte)(c>>16),(byte)(c>>8),(byte)c},0,4); f.Write(png,33,png.Length-33); } }
 public static string Cls(IntPtr h){ var s=new StringBuilder(64); GetClassNameW(h,s,64); return s.ToString(); }
 public static string Txt(IntPtr h){ var s=new StringBuilder(500); SendMessageW(h,0xD,(IntPtr)500,s); return s.ToString(); }
 public static IntPtr Top(int pid, string cls, string title){ IntPtr f=IntPtr.Zero; EnumWindows((h,l)=>{ int p; GetWindowThreadProcessId(h,out p); if(p==pid && IsWindowVisible(h) && Cls(h)==cls && Txt(h).StartsWith(title)){ f=h; return false;} return true; }, IntPtr.Zero); return f; }
 public static string Cell(IntPtr lv,int row,int col){ byte[] b=new byte[88]; BitConverter.GetBytes(col).CopyTo(b,8); BitConverter.GetBytes(mem.ToInt64()+512).CopyTo(b,24); BitConverter.GetBytes(260).CopyTo(b,32);
   WriteProcessMemory(pr,mem,b,(IntPtr)88,IntPtr.Zero); int n=(int)Send(lv,0x1073,(IntPtr)row,mem); byte[] o=new byte[n*2]; ReadProcessMemory(pr,(IntPtr)(mem.ToInt64()+512),o,(IntPtr)o.Length,IntPtr.Zero); return Encoding.Unicode.GetString(o); }
 public static R Rect(IntPtr lv,int row,int code){ byte[] b=new byte[16]; BitConverter.GetBytes(code).CopyTo(b,0); WriteProcessMemory(pr,mem,b,(IntPtr)16,IntPtr.Zero); Send(lv,0x100E,(IntPtr)row,mem); ReadProcessMemory(pr,mem,b,(IntPtr)16,IntPtr.Zero);
   R r; r.l=BitConverter.ToInt32(b,0); r.t=BitConverter.ToInt32(b,4); r.r=BitConverter.ToInt32(b,8); r.b=BitConverter.ToInt32(b,12); return r; }
}
'@
[void][W]::SetProcessDPIAware()
$Z=[IntPtr]::Zero
function Snap($h,$file){ $r=New-Object W+R; [void][W]::GetWindowRect($h,[ref]$r); $b=New-Object Drawing.Bitmap ($r.r-$r.l),($r.b-$r.t); $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.l,$r.t,0,0,$b.Size); $b.Save("$out\$name-$file"); $g.Dispose(); $b.Dispose() }
function KeyDn($vk){ [W]::keybd_event($vk,[W]::MapVirtualKeyW($vk,0),0,$Z) }
function KeyUp($vk){ [W]::keybd_event($vk,[W]::MapVirtualKeyW($vk,0),2,$Z) }
function Press($vk,$mod){ if($mod){KeyDn $mod}; KeyDn $vk; Start-Sleep -Milliseconds 25; KeyUp $vk; if($mod){KeyUp $mod}; Start-Sleep -Milliseconds 90 }
function TypeText($t){ foreach($c in $t.ToCharArray()){ $k=[W]::VkKeyScanW($c); if($k -band 0x100){ Press ($k -band 255) 0x10 } else { Press ($k -band 255) } } }
function ClickAt($x,$y,$mod){ [void][W]::SetCursorPos($x,$y); Start-Sleep -Milliseconds 40; if($mod){KeyDn $mod}; [W]::mouse_event(2,0,0,0,$Z); Start-Sleep -Milliseconds 25; [W]::mouse_event(4,0,0,0,$Z); if($mod){KeyUp $mod}; Start-Sleep -Milliseconds 120 }
function Wait-Win($cls,$title,$sec){ $sw=[Diagnostics.Stopwatch]::StartNew(); do { $h=[W]::Top($p.Id,$cls,$title); if($h -ne $Z){ return $h }; Start-Sleep -Milliseconds 100 } while($sw.Elapsed.TotalSeconds -lt $sec); return $Z }
function RowClick($row,$part,$mod){ $q=[W]::Rect($lv,$row,2); $s=New-Object W+R; $o=New-Object W+R; [void][W]::ClientToScreen($lv,[ref]$o); $x=if($part -eq 'box'){([W]::Rect($lv,$row,1)).l-10}else{$q.l+40}; ClickAt ($o.l+$x) ($o.t+[int](($q.t+$q.b)/2)) $mod }
function Count { [int][W]::Send($lv,0x1004,$Z,$Z) }
function Rows($n=8){ $c=Count; $a=@(); for($i=0;$i -lt [Math]::Min($c,$n);$i++){ $a+=[W]::Cell($lv,$i,0) }; $a }
function Sel { $a=@(); $i=-1; while(($i=[int][W]::Send($lv,0x100C,[IntPtr]$i,[IntPtr]2)) -ge 0){ $a+=[W]::Cell($lv,$i,0) }; $a -join ',' }
function Marked { $a=@(); $c=Count; for($i=0;$i -lt $c;$i++){ if((([int][W]::Send($lv,0x102C,[IntPtr]$i,[IntPtr]0xF000)) -band 0xF000) -eq 0x2000){ $a+=[W]::Cell($lv,$i,0) } }; $a -join ',' }
function State($t){ L ("{0}: rows {1} | sel [{2}] | marked [{3}] | '{4}'" -f $t,(Count),(Sel),(Marked),[W]::Txt([W]::GetDlgItem($f,1123))) }
function Search($t){ [void][W]::SetForegroundWindow($f); $e=[W]::GetDlgItem($f,1122); $r=New-Object W+R; [void][W]::GetWindowRect($e,[ref]$r); ClickAt ($r.l+60) ([int](($r.t+$r.b)/2)); Press 0x41 0x11; if($t){ TypeText $t } else { Press 0x2E }; Start-Sleep -Milliseconds 450 }
function Search-Fast($t){ [void][W]::SetText([W]::GetDlgItem($f,1122),$t); Start-Sleep -Milliseconds 400 }   # without the keyboard
function Start-App($file){ $si=New-Object Diagnostics.ProcessStartInfo $exe,"/aiparams `"$file`""; $si.UseShellExecute=$false; $script:p=[Diagnostics.Process]::Start($si); $script:d=Wait-Win '#32770' 'AI Gen' 15; [W]::Attach($p.Id); [void][W]::SetWindowPos($d,$Z,860,0,600,560,0) }
function Open-Folder { [void][W]::PostMessageW([W]::GetDlgItem($d,1141),0xF5,$Z,$Z); $script:f=Wait-Win '#32770' 'Folder Ov' 10; [void][W]::SetWindowPos($f,$Z,0,0,850,700,0); $script:lv=[W]::GetDlgItem($f,1127); for($i=0;$i -lt 100 -and [W]::Txt([W]::GetDlgItem($f,1125)) -notmatch 'files,';$i++){ Start-Sleep -Milliseconds 100 }; Start-Sleep -Milliseconds 300 }
function Title { [W]::Txt($d) }
function Cur { if((Title) -match ' - (\S+\.\w+)'){ $Matches[1] } }
function VKey($vk){ [void][W]::PostMessageW($d,0x100,[IntPtr]$vk,[IntPtr]1); [void][W]::PostMessageW($d,0x101,[IntPtr]$vk,[IntPtr]0xC0000001L); Start-Sleep -Milliseconds 350 }
function Click-Ctl($id){ [void][W]::SetForegroundWindow($f); $r=New-Object W+R; [void][W]::GetWindowRect([W]::GetDlgItem($f,$id),[ref]$r); ClickAt ($r.l+8) ([int](($r.t+$r.b)/2)); Start-Sleep -Milliseconds 300 }
function Header($x){ $r=New-Object W+R; [void][W]::GetWindowRect($lv,[ref]$r); [void][W]::SetForegroundWindow($f); ClickAt ($r.l+$x) ($r.t+12); Start-Sleep -Milliseconds 300 }
function Solid($c){ $b=New-Object Drawing.Bitmap 320,180; $g=[Drawing.Graphics]::FromImage($b); $g.Clear($c); $g.Dispose(); $m=New-Object IO.MemoryStream; $b.Save($m,[Drawing.Imaging.ImageFormat]::Png); $b.Dispose(); ,$m.ToArray() }
# 12 images with known parameters, each its own color, dates in another order than the names.
$cols=@(0xE02020,0x20C020,0x3050F0,0xE0C020,0x20C0C0,0xC030C0,0xF08020,0x80E060,0x8060E0,0xF080A0,0x608080,0xE0E0E0)
$files=@('castle_01.png','castle_02_v2.png','castle_03.png','fox_01.png','fox_02_v2.png','fox_03.png','fox_04_v2.png','robot_01.png','robot_02_v2.png','robot_03.png','robot_04_v2.png','zebra_09.png')
function New-Data($dir){
  Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory -Force $dir | Out-Null
  for($i=0;$i -lt 12;$i++){
    $what=($files[$i] -split '_')[0]
    $text="a $what in the snow, $(if($i%2){'red sky'}else{'blue sky'}) at night`nNegative prompt: $(if($i%3){'blurry'}else{'text, watermark'})`nSteps: $(if($i%2){20}else{2}), Sampler: Euler, CFG scale: $(if($i%4){'7.5'}else{'1.0'}), Seed: $(3150+$i*7), Size: 320x180, Model: $(if($i -lt 6){'alphaMix'}else{'betaReal'})$(if($i%5 -eq 0){', LoRAs: "glow:0.8, ink:0.5"'})"
    [W]::WritePng("$dir\$($files[$i])",(Solid ([Drawing.Color]::FromArgb(0xFF000000 -bor $cols[$i]))),$text)
    (Get-Item "$dir\$($files[$i])").LastWriteTime=(Get-Date '2026-01-01').AddHours(($i*7)%12)
  }
}
# Settings the tests depend on; the program saves them on exit.
function Reset-Prefs { $k='HKCU:\SOFTWARE\Generic\TweakPNG'; if(Test-Path $k){ foreach($n in 'aif_sort','aif_thumbs'){ Set-ItemProperty $k $n 0 -Type DWord } }; Remove-Item "$env:LOCALAPPDATA\TweakPNG\index\*.marks" -ErrorAction SilentlyContinue }
function Stop-App { [void][W]::PostMessageW($d,0x10,$Z,$Z); if($f){ [void][W]::PostMessageW($f,0x10,$Z,$Z) }; $x=$p.WaitForExit(8000); Ck 'closes normally' ($x -and $p.ExitCode -eq 0); if(-not $x){ $p.Kill() } }
