# Cheap TV-box playbook (H96 / X96 / Tanix class) — verified patterns

Class depth behind `android-ops`. Reference box: H96 Max, Allwinner H313
quad-A53 — "Android 14" firmware on an SDK 29 core, renders 1280×720 @213dpi
ONLY (single display mode), 2GB RAM, GMS-certified Play, leanback present,
BT+BLE functional, HDMI-CEC handshakes, factory timezone Asia/Shanghai.
Treat every spec-sheet claim as unverified until probed.

## Verified package table (NZ free-TV class)

| Service | Package | Status on generic boxes |
|---|---|---|
| Tubi | `com.tubitv` | ✅ NOT com.tubi.tv (invented ID = store bounce loop) |
| Plex | `com.plexapp.android` | ✅ |
| ThreeNow | `com.mediaworks.android.tv` | ✅ TV-native. Mobile `com.mediaworks.android` self-exits ~5s after splash, NO crash — server-side device rejection. Never sideload the mobile one. |
| TVNZ+ | `nz.co.tvnz.ondemand.tv` | ❌ firmware STUB — package present, zero launchable activities (`cmd package resolve-activity --brief -p <pkg> -a MAIN -c LAUNCHER` → No activity found). `pm uninstall` works even on firmware pkgs. |
| Freeview | `nz.co.dishtv.FreeviewLiveTV` | Play-blocked; Aptoide v1.3.9 is the last TV-native build and effectively abandoned — suppress from tiles per user verdict. |
| MĀORI+ | `com.maoritelevision.newsapp` | mobile-only build, unreliable UX → stripped on user call. |
| YouTube TV | `com.google.android.youtube.tv` | ✅ |
| Kodi | `org.xbmc.kodi` | ✅ |
| Play Store | `com.android.vending` | finsky MainActivity not exported — SecurityException via `am start` is NORMAL, not failure. |

- On a user verdict that an app "doesn't work reliably": strip it the same
  turn (remove tile + uninstall, or suppress via the seeded exclusion set so
  it can't resurface as a stray button).
- **Patch discipline:** after excising a tile, `grep -n "Tile(
  MainActivity.java` before building — one patch removed two tiles but left a
  third's row intact because it sat at a different array position.

## Sideload sources

- Aptoide API: `https://ws75.aptoide.com/api/7/app/get/package_name=<id>` →
  `nodes.meta.data.file.path`. Check the signature owner in the JSON for
  legitimacy; verify filesize matches the catalog; `file` says APK;
  `aapt2 dump badging file.apk | grep -E "^package|sdkVersion|leanback"`
  BEFORE install.
- apkpure direct links are bot-walled (HTML block pages) — don't retry.

## Launcher (NZ1 Free TV — reproducible from zero)

Source `~/h96-tv/` on M1. Pure-Java single Activity, ZERO dependencies
(20KB APK, no dependency-resolution risk), programmatic UI (no layout XMLs),
minSdk 26 / targetSdk 33 (34 would demand the PLAY media-button service on
TV), versionName bump per iteration.

```bash
sudo apt-get install -y openjdk-17-jdk-headless unzip
mkdir -p ~/android-sdk/cmdline-tools
unzip commandlinetools-linux-*_latest.zip -d ~/android-sdk/cmdline-tools
mv ~/android-sdk/cmdline-tools/cmdline-tools ~/android-sdk/cmdline-tools/latest
yes | sdkmanager --licenses --sdk_root=$HOME/android-sdk
sdkmanager --sdk_root=$HOME/android-sdk "platforms;android-34" "build-tools;34.0.0" platform-tools
# gradle-wrapper.jar fetched from github.com/gradle/gradle raw @ v8.7.0 (not in git)
export ANDROID_HOME=~/android-sdk JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
./gradlew assembleRelease --no-daemon     # ~12s warm
keytool -genkeypair -keystore app/nz1.keystore -alias nz1freetv ...
./deploy.sh                               # install + set-home + inventory + launch, one shot
```
Pins that work together: AGP 8.5.2 + Gradle 8.7 + Java 17, compileSdk 34,
targetSdk 33, minSdk 26. Keystore pass nz1freetv2026.

Launcher internals worth keeping:
- TILES[] table drives everything (label, emoji, candidate pkgs, playId).
- Tile click → getLaunchIntentForPackage over candidates → market://details
  fallback with toast guidance.
- onBackPressed swallowed (we are HOME); immersive-sticky system-UI flags
  reapplied in onWindowFocusChanged.
- **Focus law:** returning Home leaves getCurrentFocus()==null → dead
  remote. Fix: `if (getCurrentFocus()==null) mHomeTile.requestFocus();`
- Auto-discovery: newest-2 non-seeded launchable apps appended each onCreate
  (firstInstallTime sort, SEEDED HashSet filter, skip com.android.*).
- Deploy protocol: bump versionCode+versionName EVERY deploy → install →
  `dumpsys package labs.nz1.freetv | grep -E "versionName|lastUpdateTime"`
  must show the new version → if stale, kill-server/start-server/connect,
  reinstall, re-verify → `am force-stop` before dumping UI.

## HOME takeover (what actually works)

```
adb install launcher.apk                          # HOME + LEANBACK_LAUNCHER + DEFAULT
cmd package set-home-activity <pkg>/.MainActivity  # Success BUT doesn't stick
cmd role add-role-holder android.app.role.HOME <pkg>  # silent no-op on SDK29 TV
# THE FIX:
pm disable-user --user 0 com.google.android.tvlauncher   # revert: pm enable
input keyevent KEYCODE_HOME                        # verify mResumedActivity is ours
```
Verify claims with `dumpsys activity activities | grep mResumedActivity`
after EVERY step — "Success" output lied twice in one session.

## Remote saga (ladder, with the failure modes)

1. HDMI-CEC live (`dumpsys hdmi_control`) — the TV remote may drive D-pad
   free; test before buying anything.
2. Google TV remote app: phone connects, service insta-drops within ~1s
   (`AtvRemote.ConnectedClients ... disconnected`), NO dialog ever appears.
   UNFIXABLE — replaced, not fixed.
3. **Zank Remote**: TV server `zank.remote` (Aptoide), phone client from
   Play Store, zero pairing, LAN discovery. UI draws address/QR as graphics
   (no text nodes) — find its server port via `netstat -tln` on-box or
   curl-probe from LAN (random per launch). First-run wizard automatable via
   dump → find-button(NEXT/ALLOW…) → tap loop (2.5s cadence, hard deadline).
4. BT air mouse (G20S PRO class, ~NZ$12–25, 2.4G dongle + BT5.0): BT usually
   genuinely works on these boxes. Verify listings ≥300 orders, ≥4.5★, photo
   reviews.
5. USB keyboard always works.

## 4K upgrade path (box-class knowledge)

Custom-ROM scene concentrates on Amlogic S905X3/S905X4 boxes (H96 Max X3,
X96 X4, Tanix TX3 — NZ$30–60): CoreELEC boots from microSD with zero
flashing for true 4K HDR; slimBOXtv is the maintained AOSP option; Amlogic
USB Burning Tool flash loop ≈ PhoenixSuit workflow. Realistic "own ROM" =
community base + our launcher baked as HOME. Cheap boxes ship Widevine L3
regardless of claims — DRM services cap at SD (Tubi/Freeview/YouTube
unaffected). Allwinner (H313) and Rockchip have far smaller ROM scenes —
avoid for hacking purposes.

## Store verdicts (read off-screen)

`market://details?id=X` works but needs ~10s to render on weak boxes.
Failure signatures via uiautomator text: "Item not found" = wrong ID/region;
"Your device isn't compatible with this version" = hardware allowlist;
Install/Open present = good. Distinguish blocked-listing from slow-load
before concluding anything.

## Layout overflow forensics

"Only 2 buttons visible" with all tiles present in dumps = rows painted
below the 720p bottom edge (fixed-height grid assumed 1080p). Diagnose: grep
all text nodes' bounds Y vs `wm size`. Fix: 96dp tiles + fit-to-smallest-
realistic-output; verify max Y < screen height post-fix.
