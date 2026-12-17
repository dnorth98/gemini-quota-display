param(
    [string]$Port = "auto",
    [switch]$Used,
    [switch]$OnlyWhenRunning,
    [int]$Interval = 30,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"
$TaskName = "AntigravityQuotaDisplay"

function Stop-StreamerProcesses {
    Get-CimInstance Win32_Process -Filter "Name = 'pythonw.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like "*quota_streamer.py*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
}

if ($Uninstall) {
    $existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($existing) {
        Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        Stop-StreamerProcesses
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        Write-Host "Removed scheduled task '$TaskName'."
    } else {
        Write-Host "Scheduled task '$TaskName' is not installed."
    }
    exit 0
}

$pythonCmd = Get-Command python -ErrorAction SilentlyContinue
$pythonwPath = $null
if ($pythonCmd) {
    $candidate = Join-Path (Split-Path -Parent $pythonCmd.Source) "pythonw.exe"
    if (Test-Path $candidate) {
        $pythonwPath = $candidate
    }
}
if (-not $pythonwPath) {
    $pythonwCmd = Get-Command pythonw -ErrorAction SilentlyContinue
    if ($pythonwCmd) {
        $pythonwPath = $pythonwCmd.Source
    }
}
if (-not $pythonwPath) {
    throw "Could not locate pythonw.exe. Ensure Python is installed and on PATH."
}

$RepoRoot = Split-Path -Parent $PSScriptRoot
$ScriptPath = Join-Path $PSScriptRoot "quota_streamer.py"
$LogDir = Join-Path $env:LOCALAPPDATA "AntigravityQuotaDisplay"
$LogFile = Join-Path $LogDir "streamer.log"

$argList = @(
    "`"$ScriptPath`"",
    "--port", $Port,
    "--interval", $Interval,
    "--log-file", "`"$LogFile`""
)
if ($Used) {
    $argList += "--used"
}
if ($OnlyWhenRunning) {
    $argList += "--only-when-running"
}
$argString = $argList -join " "

$action = New-ScheduledTaskAction -Execute $pythonwPath -Argument $argString -WorkingDirectory $RepoRoot
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -MultipleInstances IgnoreNew

Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
Stop-StreamerProcesses
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName $TaskName

Write-Host "Installed and started '$TaskName' (running silently via pythonw.exe)."
Write-Host "Log file : $LogFile"
Write-Host "Stop     : Stop-ScheduledTask -TaskName $TaskName"
Write-Host "Uninstall: powershell -ExecutionPolicy Bypass -File host/setup_autostart.ps1 -Uninstall"
