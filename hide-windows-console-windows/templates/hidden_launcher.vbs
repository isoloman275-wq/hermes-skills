' hide-windows-console-windows :: hidden launcher template
' Copy this file, edit the paths, point the Scheduled Task Action at:
'   wscript.exe "C:\path\to\this.vbs"
' style 0 = hidden (no window). True = wait for the command to finish.

Set sh = CreateObject("WScript.Shell")

' --- Variant A: run a .bat / command hidden ---
cmdA = "cmd.exe /c C:\path\to\thing.bat"
sh.Run cmdA, 0, True

' --- Variant B: run Python WINDOWLESS (pythonw.exe, NOT python.exe) ---
py     = "C:\Users\Admin\AppData\Local\Python\pythoncore-3.14-64\pythonw.exe"
script = "C:\path\to\script.py"
cmdB   = Chr(34) & py & Chr(34) & " -u " & Chr(34) & script & Chr(34)
sh.Run cmdB, 0, True
