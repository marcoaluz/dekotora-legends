# T-347: CPU cost of the exhaust bus effects. Runs game/tools_dev/bench_exhaust_fx.gd with and without the effects and
# reads the CPU time of the Godot process (the audio thread included). Usage (PowerShell, project root):
#   powershell -ExecutionPolicy Bypass -File tools/bench_t347_fx.ps1 [-Chains 24] [-Secs 30] [-Light] [-Tunnel]
param([int]$Chains = 24, [int]$Secs = 30, [switch]$Light, [switch]$Tunnel, [int]$Repeat = 2, [string]$Only = "")
$godot = "D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe"
$extra = @()
if ($Light) { $extra += "--light" }
if ($Tunnel) { $extra += "--tunnel" }
if ($Only -ne "") { $extra += "--only=$Only" }
$res = @{}
foreach ($fx in @("off", "on")) {
  $cpu = @()
  for ($r = 0; $r -lt $Repeat; $r++) {
    $args = @("--headless", "--path", "game", "--max-fps", "60", "-s", "res://tools_dev/bench_exhaust_fx.gd", "--", "--chains=$Chains", "--fx=$fx", "--secs=$Secs") + $extra
    $p = Start-Process -FilePath $godot -ArgumentList $args -PassThru -WindowStyle Minimized
    $p.WaitForExit()
    $cpu += $p.TotalProcessorTime.TotalMilliseconds
  }
  $res[$fx] = ($cpu | Measure-Object -Average).Average
  Write-Output ("fx={0}: CPU {1:N0} ms em {2} s (media de {3})" -f $fx, $res[$fx], $Secs, $Repeat)
}
$per = ($res["on"] - $res["off"]) / $Chains
$perFrame = $per / ($Secs * 60.0)
Write-Output ("custo de UMA cadeia: {0:N1} ms de CPU por {1} s = {2:N4} ms por quadro (60 fps); {3:N2}% de um nucleo" -f $per, $Secs, $perFrame, (100.0 * $per / ($Secs * 1000.0)))
