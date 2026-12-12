$repo= 'prashannaa223/system-health-cmd'
$branch= 'main'

$dir= Join-Path $env:LOCALAPPDATA 'syshealth'
New-Item -Itemtype Directory -Force $dir | Out-Null
foreach ($f in 'syshealth.ps1', 'syshealth.cmd') {
  Invoke-WebRequest -UserBasicParsing "https://raw.githubusercontent.com/$repo/$branch/$f" -OutFile  (Join-Path $dir $f)
}
$p = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($p -split ';') -notcontains $dir) {
    [Environment]::SetEnvironmentVariable('Path', "$p;$dir", 'User')
}

Write-Host "Installed to $dir" -ForegroundColor Green
Write-Host 'Open a NEW terminal and type: syshealth'
