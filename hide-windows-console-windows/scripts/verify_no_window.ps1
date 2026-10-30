# hide-windows-console-windows :: verify a Scheduled Task runs with NO visible window
# Usage (from bash):
#   powershell.exe -NoProfile -File C:\path\to\verify_no_window.ps1 -TaskName "TikTokDaemonWatchdog"
param(
  [Parameter(Mandatory=$true)][string]$TaskName
)
Start-Process -FilePath schtasks.exe -ArgumentList '/Run','/TN',$TaskName -WindowStyle Hidden
Start-Sleep -Seconds 10
$vis = Get-Process conhost -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -ne '' }
if (-not $vis) {
  Write-Host "PASS: no visible terminal windows after running '$TaskName'"
} else {
  Write-Host "FAIL: visible windows detected:"
  $vis | Select-Object Id, MainWindowTitle | Format-Table -AutoSize
  exit 1
}
