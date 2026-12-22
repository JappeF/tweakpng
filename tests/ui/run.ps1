<#
Builds TweakPNG in the Windows VM and runs the UI tests on its desktop. See README.md.
  pwsh tests\ui\run.ps1                    all tests
  pwsh tests\ui\run.ps1 search,thumbs      some of them
  pwsh tests\ui\run.ps1 -NoBuild
Screenshots and the log end up in -Out. The exit code is the number of failures.
#>
param([string[]]$Tests=@('select','browse','search','thumbs','scan','video'), [switch]$NoBuild,
  [string]$Out="$env:TEMP\tweakpng-ui", [string]$Key="$env:USERPROFILE\.ssh\win11-test_ed25519", [string]$Login='dev@127.0.0.1', [int]$Port=2222)
$Tests=$Tests -split ','   # pwsh -File passes a list as one string
$opt=@('-i',$Key,'-o','IdentitiesOnly=yes','-o','BatchMode=yes','-o','ConnectTimeout=10','-o','LogLevel=ERROR','-o',"UserKnownHostsFile=$env:USERPROFILE\.ssh\known_hosts_win11-test")
function Vm($code){ $e=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes('$ProgressPreference="SilentlyContinue";'+$code)); & ssh -n @opt -p $Port $Login powershell -NoProfile -NonInteractive -EncodedCommand $e }
Vm 'New-Item -ItemType Directory -Force C:\test\ui,C:\test\out | Out-Null; Remove-Item C:\test\out\* -Force -Recurse'
if($LASTEXITCODE){ throw "cannot reach the VM ($Login port $Port)" }
& scp -q @opt -P $Port (Get-ChildItem $PSScriptRoot -Filter *.ps1 | ForEach-Object FullName) "${Login}:C:/test/ui/"
if(-not $NoBuild){ $b=Vm '& powershell -NoProfile -ExecutionPolicy Bypass -File C:\src\build-tweakpng.ps1 2>&1 | Out-String -Width 300'; $b | Select-String 'error|BUILD'; if(-not ($b -match 'BUILD OK')){ throw 'build failed' } }
$run=($Tests | ForEach-Object { "& C:\test\ui\$_.ps1" }) -join '; '
$left=60+60*$Tests.Count
# SSH has no desktop, so a scheduled task runs the tests in the session that is logged on.
$log=Vm ('$c="'+$run+'; while(-not (Select-String -Quiet ALLDONE C:\test\out\log.txt)){ Add-Content C:\test\out\log.txt ALLDONE; Start-Sleep -Milliseconds 50 }"; $a=New-ScheduledTaskAction -Execute powershell.exe -Argument ("-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"$c`""); Register-ScheduledTask tweakpng-ui -Action $a -Principal (New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive) -Force | Out-Null; Start-ScheduledTask tweakpng-ui; $w=[Diagnostics.Stopwatch]::StartNew(); do { Start-Sleep -Milliseconds 500; $l=Get-Content C:\test\out\log.txt -ErrorAction SilentlyContinue } until ($l -contains "ALLDONE" -or $w.Elapsed.TotalSeconds -gt '+$left+'); $l; Unregister-ScheduledTask tweakpng-ui -Confirm:$false')
New-Item -ItemType Directory -Force $Out | Out-Null
& scp -q @opt -P $Port "${Login}:C:/test/out/*" $Out
$log | Where-Object { $_ -ne 'ALLDONE' }
$fail=@($log -match ' FAIL ').Count; $pass=@($log -match ' PASS ').Count
if($log -notcontains 'ALLDONE'){ $fail++; 'did not finish in time' }
"$pass passed, $fail failed. Screenshots: $Out"
exit $fail
