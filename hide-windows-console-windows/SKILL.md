---
name: hide-windows-console-windows
description: Stop visible Command Prompt / PowerShell / Python terminal windows from popping up on the Windows desktop when a headless process (WSL Python, a Scheduled Task, or a background service) launches a Windows console executable. Use when the user reports "random terminals spawning", "ghost console windows", or a window flashing on a timer. Covers diagnosis + the two proven silent-launch techniques (wscript hidden host + CREATE_NO_WINDOW) and the Task Scheduler pitfalls.
---

# Hide Windows Console Windows spawned by headless processes

## Symptom
A Command Prompt / PowerShell / Python window flashes on the desktop on a timer (every
few seconds, every 5/10/15 min, etc.) even though no one opened it. Root cause: a Windows
console-subsystem executable (`cmd.exe`, `powershell.exe`, `python.exe`, `py.exe`) is being
started by a process that has NO Windows console attached (a headless WSL bash, a Scheduled
Task set to "run only when user is logged on", a background service). Windows allocates a
NEW visible console for it -> the pop.

## Diagnosis (find the spawner)
1. Enumerate Scheduled Tasks with a repeating minute interval (the usual culprit):
   Write a .ps1 and run `powershell.exe -NoProfile -File x.ps1` (inline PowerShell via bash
   mangles `$` — always use a file):
   ```powershell
   Get-ScheduledTask | ForEach-Object {
     $t=$_; $t.Triggers | ForEach-Object {
       if ($_.Repetition -and $_.Repetition.Interval -and $_.Repetition.Interval -ne 'PT0S') {
         [PSCustomObject]@{Task=$t.TaskName; State=$t.State; Interval=$_.Repetition.Interval}
       }
     }
   } | Format-Table -AutoSize
   ```
   `PT10M` = every 10 min. Cross-check the user's reported cadence (e.g. "7-15 min" -> PT10M).
2. For each candidate task, dump its action + principal:
   ```powershell
   $t=Get-ScheduledTask -TaskName 'NAME'
   $t.Actions | Format-List Execute,Arguments
   $t.Principal | Format-List LogonType,UserId
   ```
   `LogonType: Interactive` + a `.bat`/`.exe` action => visible window every run.
3. Confirm the action file actually EXISTS (a DELETED action file is itself the bug — the
   task errors every interval and flashes a window, and the underlying logic NEVER runs):
   `cmd.exe /c dir C:\path\to\scripts`  (use `cmd.exe /c 'dir C:\...'` from bash — single
   quotes preserve backslashes; Windows-native `Get-Item`/`dir` are authoritative, the WSL
   /mnt/c (9P) view is often stale/inconsistent for this).
4. If it's a Python script, grep it for `subprocess.run([... "powershell.exe" ...])` or
   `subprocess.run(["cmd.exe", ...])` — those child consoles pop too.

## Fix A — Scheduled Task running a .bat / .exe (OUTER window)
Repoint the task action at a `wscript.exe` hidden launcher instead of the .bat/.exe.

1. Create the VBS (style `0` = hidden):
   ```vbs
   Set sh = CreateObject("WScript.Shell")
   sh.Run "cmd.exe /c C:\path\to\thing.bat", 0, True
   ```
   For Python use `pythonw.exe` (windowless Python) not `python.exe`:
   ```vbs
   Set sh = CreateObject("WScript.Shell")
   py = "C:\Users\Admin\AppData\Local\Python\pythoncore-3.14-64\pythonw.exe"
   script = "C:\path\to\script.py"
   cmd = Chr(34) & py & Chr(34) & " -u " & Chr(34) & script & Chr(34)
   sh.Run cmd, 0, True
   ```
2. Change the task action (PowerShell object model — `schtasks /TR` quoting for
   paths-with-spaces is a nightmare; avoid it):
   ```powershell
   $a = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument 'C:\path\to\hidden.vbs'
   Set-ScheduledTask -TaskName 'NAME' -Action $a
   ```
3. **`Set-ScheduledTask -Action` can flip the task to Disabled** — re-enable after:
   `cmd.exe /c 'schtasks /Change /TN NAME /ENABLE'`  (no inner quotes; task names here
   have no spaces) or `Enable-ScheduledTask -TaskName 'NAME'`.

## Fix B — Python subprocess.run launching a Windows console exe (INNER window)
The child `powershell.exe`/`cmd.exe` still pops even if the parent is hidden, because a
console-less parent makes Windows give the child a new console. Hide it explicitly:
```python
import subprocess
_CREATE_NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)  # Windows-only; 0 elsewhere
subprocess.run(["powershell.exe", "-NoProfile", "-Command", "..."],
               capture_output=True, text=True, timeout=30,
               creationflags=_CREATE_NO_WINDOW)
```
Must run under **Windows** python (the constant exists there). If the script runs under WSL
python3, `CREATE_NO_WINDOW` doesn't exist — route the call through a `wscript.exe` hidden
VBS instead (same as Fix A).

## Fix C — make the whole task run in session 0 (alternative)
Set the task to "Run whether user is logged on or not". Console windows then render in
session 0 (invisible on the desktop) with NO script edits. Caveats: needs stored creds or
run-as `NT AUTHORITY\SYSTEM`; only safe if the task does not need desktop interaction.

## Verification (must prove NO visible window)
```powershell
# trigger it
Start-Process -FilePath schtasks.exe -ArgumentList '/Run','/TN','NAME' -WindowStyle Hidden
Start-Sleep -Seconds 8
# proof 1: no visible console window
$cons = Get-Process conhost -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -ne '' }
if (-not $cons) { "NO visible terminal windows" }
# proof 2: the underlying logic actually ran (check its log / side effect)
```
A log entry written by the now-running script is the best proof the spawner is both silent
AND functional (a missing-action-file bug hides as "window every interval but nothing works").

## Gotchas
- **WSL /mnt/c (9P) file reads are flaky** for Windows paths — `read_file`/grep can report
  "File not found" for files that exist. Verify with `cmd.exe /c dir` or PowerShell
  `Get-Content`/`Get-Item` (Windows-native path resolution is truth).
- **`schtasks /TR "path with spaces"`** double-quotes get mangled by the WSL->cmd wrapper.
  Use PowerShell `Set-ScheduledTask -TaskName -Action` instead.
- **`Set-ScheduledTask -Action` may disable the task** — always re-enable and re-verify State.
- If the spawner is a Scheduled Task whose target is a DELETED file, fixing the window also
  RESTORES the task's real function — which may conflict with an intentional halt (e.g. a
  watchdog that revives a service the user deliberately stopped). Flag this to the user.
- pythonw.exe lives next to python.exe in the same Python install dir.

## Support files (in this skill's directory)
- `templates/hidden_launcher.vbs` — copy-modify wscript hidden launcher (style 0) for a
  `.bat`/command or a windowless `pythonw.exe` script. Point the task Action at
  `wscript.exe "C:\path\to\this.vbs"`.
- `scripts/find_console_spawners.ps1` — diagnostic: lists minute-repeating Scheduled Tasks,
  flags any whose action file is MISSING on disk (the classic cause), and shows currently
  visible console windows. Run via `powershell.exe -NoProfile -File ...`.
- `scripts/verify_no_window.ps1` — pass `-TaskName X`; triggers the task and asserts no
  visible `conhost` window appears (PASS/FAIL). Run via `powershell.exe -NoProfile -File ...`.
