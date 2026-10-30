# hide-windows-console-windows :: diagnostic
# Enumerates Scheduled Tasks that repeat on a minute interval (usual culprit),
# checks whether each task's action file actually EXISTS on disk (a DELETED
# action file = the bug: flashing window + task silently fails), and lists any
# VISIBLE console windows currently open. Run from bash via:
#   powershell.exe -NoProfile -File C:\path\to\find_console_spawners.ps1

$ErrorActionPreference = 'SilentlyContinue'

Write-Host "=== Scheduled tasks with minute-repetition triggers ==="
Get-ScheduledTask | ForEach-Object {
  $t = $_
  $t.Triggers | ForEach-Object {
    if ($_.Repetition -and $_.Repetition.Interval -and $_.Repetition.Interval -ne 'PT0S') {
      $act = ($t.Actions | Select-Object -First 1)
      [PSCustomObject]@{
        Task     = $t.TaskName
        State    = $t.State
        Interval = $_.Repetition.Interval
        Action   = ($act.Execute + ' ' + $act.Arguments).Trim()
        Logon    = $t.Principal.LogonType
      }
    }
  }
} | Format-Table -AutoSize

Write-Host "=== Action target files that are MISSING on disk (the bug) ==="
$any = $false
Get-ScheduledTask | ForEach-Object {
  $t = $_
  $t.Actions | ForEach-Object {
    $exe = $_.Execute
    if ($exe -match '\.(bat|ps1|vbs|py)$') {
      if (-not (Test-Path $exe)) {
        $any = $true
        [PSCustomObject]@{ Task = $t.TaskName; MissingFile = $exe }
      }
    }
  }
} | Format-Table -AutoSize
if (-not $any) { Write-Host "(none missing)" }

Write-Host "=== VISIBLE console windows right now (MainWindowTitle non-empty) ==="
$vis = Get-Process conhost -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -ne '' }
if (-not $vis) { Write-Host "(none visible)" }
else { $vis | Select-Object Id, MainWindowTitle, Path | Format-Table -AutoSize }
