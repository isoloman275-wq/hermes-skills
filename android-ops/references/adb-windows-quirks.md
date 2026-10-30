# Driving adb.exe (Windows) from WSL — traps, rituals, diagnosis ladder

## adb lives on Windows, not WSL

- Find it: `/mnt/c/Windows/System32/cmd.exe /c "where adb"`. On this box it
  ships inside the Allwinner flash tool
  (`C:\Users\Admin\Downloads\PhoenixSuit_V1.19\...\adb.exe` — PhoenixSuit on
  disk is itself a signal someone flashes these boxes). Fallbacks:
  `/mnt/c/platform-tools/adb.exe`, Android SDK platform-tools.
- Call the .exe straight from bash; first call starts the daemon (tcp:5037).
  Wedged daemon: `adb kill-server && adb start-server`.
- `adb install` needs WINDOWS paths → `wslpath -w <apk>` on every APK.
- Wrapper: `scripts/h96_adb.sh` (devices/connect/install/shell,
  auto-discovers the Windows adb.exe, includes the PnP probe).

## CRLF output

`adb.exe` emits Windows line endings. Every bash-side parse must
`tr -d '\r'` before matching line ends:
```bash
adb shell pm list packages | tr -d '\r' | grep -q "^package:$p\$"
```
Without the CR strip the `$` anchor never matches and every app looks
"missing" — which once sent a session hunting for apps installed all along.

## Idle-drop ritual

Boxes drop ADB when idle (`error: closed`); installs then land on a zombie
session reporting local Success while pushing nothing. Before EVERY command
batch:
```
adb kill-server; adb start-server; adb connect <ip>:5555; adb devices
```
(confirm the device line exists) and after every install verify it landed:
```
adb -s <ip>:5555 shell dumpsys package <pkg> | grep -E "versionName|lastUpdateTime"
```
Bump versionName per build so staleness is visible in one probe. Then
`am force-stop <pkg>` before dumping UI — the old task lingers otherwise.

## Device-not-showing diagnosis ladder (in order)

1. `adb devices` → USB list empty?
2. PnP probe — is the device enumerated AT ALL?
   `powershell.exe Get-PnpDevice -PresentOnly | Where-Object FriendlyName
   -match 'Android|ADB|Amlogic|Allwinner'` (VID filters: VID_18D1 Google,
   VID_1F3A Allwinner, VID_2207 Rockchip).
   - Empty PnP TOO ⇒ not an adb/debug-settings problem — no USB handshake.
     Cheapest fixes first: box-side dev unlock (Build ×7 → USB debugging), a
     known DATA cable (most random cables are charge-only), another USB-A
     port (box on its own power adapter), accept the RSA popup (Always allow).
3. PnP shows device but adb list empty ⇒ popup pending, stale daemon, or
   driver issue.
4. **Preferred path — skip USB entirely:** TV boxes expose Network ADB in
   Developer options; enable, read the box IP, `adb connect <ip>:5555`.
   Kills every cable/port/driver variable; needs same LAN.

## Foreground / launch ground truth

- What's on screen / who's foreground:
  `adb shell dumpsys activity activities | grep mResumedActivity`
- Launch an app like a user tap: `monkey -p <pkg> -c
  android.intent.category.LAUNCHER 1` (TV-native builds may need
  `-c android.intent.category.LEANBACK_LAUNCHER`).
- An app that launches-then-vanishes with NO crash-buffer entry = the app
  rejected itself server-side; don't chase logcat for a trace that
  doesn't exist.
- `am force-stop` on com.google.android.tv.remote.service kills it until
  `am start-service -n com.google.android.tv.remote.service/.RemoteService`
  revives it. Never reboot to fix — network ADB dies with no remote to
  re-enable it.

## uiautomator dump → programmatic taps

```bash
adb shell uiautomator dump /sdcard/ui.xml && adb shell cat /sdcard/ui.xml > ui.xml
```
Parse with Python (heredoc — inline `$(...)` quoting silently breaks):
```python
import re
for m in re.finditer(r'<node[^>]*>', xml):
    n = m.group(0)
    t = re.search(r'(?:text|content-desc)="([^"]{1,50})"', n)
    b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
    if t and b:
        x1,y1,x2,y2 = map(int,b.groups())
        print(t.group(1), (x1+x2)//2, (y1+y2)//2)   # label + tap center
```
Gotchas learned live:
- Bounds live on the node that owns them — always regex whole `<node>`
  elements, never split per line.
- The dump can come back empty/stale right after a screen change — sleep ~2s
  and re-dump.
- Graphics-drawn UIs (QR codes, some remote apps) show ZERO text nodes; find
  their server ports from the LAN instead (`netstat -tln` on box, curl each).
- Permission dialogs sit at fixed positions — find via dump, `input tap X Y`,
  loop until no known-button labels remain. Lockscreen dumps return mostly
  empty text nodes.
- MIUI: labels live in `text=`, buttons in `content-desc=` — grep both.

## Misc one-liners that earned their keep

- Fake-spec detection: trust `ro.build.version.sdk` (not `.release`),
  `wm size`, `dumpsys display` supportedModes.
- DRM/compat: `dumpsys media.drm` for Widevine level;
  `pm list features | grep leanback`.
- Timezone: boxes ship Asia/Shanghai —
  `setprop persist.sys.timezone Pacific/Auckland`.
- HOME ownership test is behavioral: `input keyevent KEYCODE_HOME` then read
  mResumedActivity. Resolver caches lie; behavior doesn't.
- `market://details` pages need ~10s to render on weak boxes; probing at 4s
  reads stale UI and misleads.
- Foreground shell loops can't background with `&`; use terminal(background=true).
