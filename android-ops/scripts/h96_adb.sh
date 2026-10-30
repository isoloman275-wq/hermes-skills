#!/bin/bash
# Android device adb wrapper (phones / TV boxes: H96 Max, Amlogic, Allwinner)
# — run from WSL, drives the WINDOWS adb.exe (WSL has no adb by default).
# Part of the android-ops skill.
#
# Usage:
#   h96_adb.sh devices             # USB list + Windows PnP enumeration probe
#   h96_adb.sh connect <ip[:5555]> # network adb (preferred for TV boxes)
#   h96_adb.sh install <apk...>    # sideload (WSL paths auto-wslpath'd)
#   h96_adb.sh shell <cmd...>

# --- locate a usable Windows adb.exe ---------------------------------------
ADB=""
for c in \
  "/mnt/c/Users/Admin/Downloads/PhoenixSuit_V1.19/PhoenixSuit_V1.19/adb.exe" \
  "/mnt/c/platform-tools/adb.exe" \
  "/mnt/c/Users/Admin/AppData/Local/Android/Sdk/platform-tools/adb.exe"; do
  [ -x "$c" ] && ADB="$c" && break
done
if [ -z "$ADB" ]; then
  ADB=$(/mnt/c/Windows/System32/cmd.exe /c "where adb" 2>/dev/null | tr -d '\r' | head -1 | sed 's|^C:|/mnt/c|; s|\\\\|/|g')
fi
[ -z "$ADB" ] && { echo "No Windows adb.exe found. Install platform-tools or check PhoenixSuit dir."; exit 127; }

PS="/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"

case "$1" in
  devices|"")
    "$ADB" start-server >/dev/null 2>&1
    echo "== USB =="
    "$ADB" devices | tail -n +2 | grep -v '^\s*$'
    echo "== PnP (is the device enumerated at all?) =="
    "$PS" -NoProfile -Command \
      "Get-PnpDevice -PresentOnly | Where-Object { \$_.FriendlyName -match 'Android|ADB|Amlogic|Allwinner' } | Select-Object Status,FriendlyName | Format-Table -AutoSize" 2>/dev/null
    ;;
  connect)
    "$ADB" connect "$2"
    "$ADB" devices
    ;;
  install)
    shift
    rc=0
    for apk in "$@"; do
      w=$(wslpath -w "$apk")
      if "$ADB" install -r "$w"; then echo "OK: $apk"; else echo "FAIL: $apk"; rc=1; fi
    done
    exit $rc
    ;;
  shell)
    "$ADB" shell "${@:2}"
    ;;
  *)
    echo "usage: $0 devices | connect <ip[:port]> | install <apk...> | shell <cmd>"
    exit 64
    ;;
esac
