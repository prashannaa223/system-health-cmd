<# sys-health is live system health check cmd#>

param([int]$Refresh = 2, [switch]$Once, [switch]$Install)

if ($Install){
    $p = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($p -split ';') -notcontains $PSScriptRoot) {
        [Environment]::SetEnvironmentVariable('Path', "$p;$PSScriptRoot", 'User')}
        Write-Host 'Done open a new terminal and type: syshealth'
        return
    }

try {[Console]::OutputEncoding = [Text.Encoding]::UTF8} catch {}
$F = [string][char]0x2588; $E= [string][char]0x2591
$script:prev= @{}; $script:prevT= $null

function Line($t, $c='Gray') { Write-Host $t.PadRight(64)-ForegroundColor $c }
function Head($t) { Write-Host ''; Line ("== $t".PadRight(64, '=')) 'DarkGray' }
function Rate($b) { if ($b -ge 1MB) { '{0:N1}' -f ($b/1MB) } else { '{0:N0} KB/s' -f($b / 1KB) } }

function Bar($label, $pct, $info, $inv = $false) {
    $pct = [Math]::Max(0, [Math]::Min(100, [double]$pct))
    $n= [int]($pct / 100* 30)
    $x= if ($inv) {100- $pct} else{$pct }
    $c= if ($x -ge 85) {'Red'} elseif ($x -ge 60) {'Yellow'} else {'Green'}
    Write-Host $label.PadRight(6) -NoNewline
    Write-Host ($F* $n) -NoNewline -ForegroundColor $c
    Write-Host ($E* (30-$n)) -NoNewline -ForegroundColor DarkGray
    Write-Host (('{0,5:N1}% {1}' -f $pct, $info).PadLeft(28))

}

function Draw {
    $os    = Get-CimInstance Win32_OperatingSystem
    $cpu   = (Get-CimInstance Win32_Processor | Measure-Object LoadPercentage -Average).Average
    $cores = [Environment]::ProcessorCount
    $tot   = $os.TotalVisibleMemorySize / 1MB
    $used  = $tot - $os.FreePhysicalMemory / 1MB
    $ram   = 100 * $used / $tot
    $disks = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Where-Object Size)
    $up    = (Get-Date) - $os.LastBootUpTime

    $warn = @()
    if ($cpu -ge 90) { $warn += 'CPU very high' }
    if ($ram -ge 85) { $warn += 'RAM almost full' }
    foreach ($d in $disks) { if (100 * (1 - $d.FreeSpace / $d.Size) -ge 90) { $warn += "Drive $($d.DeviceID) almost full" } }

    Line ('SYSHEALTH  {0}  {1}  up {2}d {3}h {4}m' -f $env:COMPUTERNAME, (Get-Date -Format 'HH:mm:ss'), $up.Days, $up.Hours, $up.Minutes) White
    if ($warn) { Line ('! ' + ($warn -join ', ')) Red } else { Line 'Status: all good' Green }

    Head 'CPU & Memory'
    Bar 'CPU' $cpu "$cores cores"
    Bar 'RAM' $ram ('{0:N1}/{1:N1} GB' -f $used, $tot)

    Head 'Disks'
    foreach ($d in $disks) { Bar $d.DeviceID (100 * (1 - $d.FreeSpace / $d.Size)) ('{0:N0} GB free' -f ($d.FreeSpace / 1GB)) }

    Head 'Network'
    $n = Get-CimInstance Win32_PerfFormattedData_Tcpip_NetworkInterface | Where-Object Name -notmatch 'Loopback|isatap|Teredo'
    $dn = ($n | Measure-Object BytesReceivedPersec -Sum).Sum
    $ul = ($n | Measure-Object BytesSentPersec -Sum).Sum
    Line ('Down {0,-12}  Up {1}' -f (Rate $dn), (Rate $ul))

    $b = Get-CimInstance Win32_Battery | Select-Object -First 1
    if ($b) {
        Head 'Battery'
        Bar 'BATT' $b.EstimatedChargeRemaining $(if ($b.BatteryStatus -eq 2) { 'plugged in' } else { 'on battery' }) $true
    }


    Head 'Top processes'
    $now = Get-Date
    $dt  = if ($script:prevT) { ($now - $script:prevT).TotalSeconds } else { 0 }
    $cur = @{}
    $rows = Get-Process | ForEach-Object {
        $t = [double]$_.CPU; $cur[$_.Id] = $t
        $c = if ($dt -gt 0 -and $script:prev.ContainsKey($_.Id)) { ($t - $script:prev[$_.Id]) / $dt / $cores * 100 } else { 0 }
        [pscustomobject]@{ N = $_.ProcessName; P = $_.Id; C = [math]::Max(0, $c); M = $_.WorkingSet64 / 1MB }
    }
    $script:prev = $cur; $script:prevT = $now
    Line ('{0,-24}{1,8}{2,9}{3,12}' -f 'NAME', 'PID', 'CPU %', 'MEM MB') DarkGray
    $rows | Sort-Object C, M -Descending | Select-Object -First 5 | ForEach-Object {
        Line ('{0,-24}{1,8}{2,9:N1}{3,12:N0}' -f $_.N, $_.P, $_.C, $_.M)
    }
}

if($Once) {
    Draw
    Start-Sleep -Seconds 1
    Draw
    return
}

try {
    [Console]::CursorVisible = $false
    Clear-Host
    while ($true) {
        [Console]::SetCursorPosition(0, 0)
        Draw
        Write-Host ''
        Line'q = quit' DarkGray
        line ''
        $end = (Get-Date).AddSeconds($Refresh)
        while ((Get-Date) -lt $end) {
            if ([Console]::KeyAvailable -and [Console]::ReadKey($true).KeyChar -eq 'q') { return }
            Start-Sleep -Milliseconds 100

        }
    }
}
finally {
    [Console]::CursorVisible = $true
}