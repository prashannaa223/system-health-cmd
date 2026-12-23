$ErrorActionPreference = 'Stop'
$repo= 'prashannaa223/system-health-cmd'    
$branch= 'main'
$dir= Join-Path $env:LOCALAPPDATA 'sys-health'
New-Item -ItemType Directory -Force $dir |Out-Null

foreach ($f in 'sys-health.ps1', 'sys-health.cmd') {
    Invoke-WebRequest -UseBasicParsing "https://raw.githubusercontent.com/$repo/$branch/sys-health/$f" -OutFile (Join-Path $dir $f)

}

$p= [Enviroment]::GetEnviromentVariable('Path', 'User')
if (($p -split ';') -notcontains $dir) { 
    [Enviroment]::SetEnviromentVariable('Path', "$p;$dir", 'User')
}

Write-Host "Installed to $dir" -ForegroundColor Green
Write-Host 'Open a New terminal and type: syshealth'

