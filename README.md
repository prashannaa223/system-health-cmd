# system-health-cmd
syshealth

A live system health dashboard for Windows, run from cmd or PowerShell. Written in PowerShell.

 What it shows

- CPU and RAM usage
- Free space on each drive
- Network download and upload speed
- Battery level (on laptops)
- Top 5 processes
- Warnings when CPU, RAM or a drive is nearly full

Install

Needs Windows 10 or 11. Open PowerShell and run:

```powershell
irm https://raw.githubusercontent.com/prashannaa223/system-health-cmd/main/install.ps1 | iex
```

This downloads the files to `%LOCALAPPDATA%\syshealth` and adds that folder to your user PATH. You can read [install.ps1](install.ps1) first.


 Use

Open a new terminal and type: 
'''syshealth'''

```
