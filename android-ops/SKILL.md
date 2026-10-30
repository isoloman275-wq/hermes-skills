---
name: android-ops
description: "Use for Android phones or TV boxes over ADB from WSL."
---

# Android device operations over ADB (WSL)

Umbrella for driving Android PHONES and TV BOXES from WSL via the Windows
adb.exe: backup, inspection, sideloading, launcher/HOME takeover, bootloader
unlock, custom ROM. (Built-app AAB/EAS forensics is the separate
`android-app-forensics` skill — no device needed.)

## Golden rules (every device, every session)

1. **Verify the device live before anything.** `adb devices -l` + a getprop
   identity block (model, codename, `ro.build.version.sdk`, flash-lock state)
   + `wm size` / `dumpsys display` supportedModes. Spec sheets and firmware
   strings lie: "Android 14" marketing on an SDK 29 core, "4K" on a
   720p-only panel, RAM misstated.
2. **NEVER invent package IDs.** Verify against the vendor's own devices page
   or probe live; an invented ID costs a full debug cycle (Tubi is
   `com.tubitv`, not `com.tubi.tv`). Exact-match greps only (`^package:<id>$`)
   — substring matches lie, and `.tv` suffixed variants are DIFFERENT builds.
3. **uiautomator dump is your eyes** — better evidence than a vision model:
   `adb shell uiautomator dump /sdcard/ui.xml && adb shell cat /sdcard/ui.xml`.
   Parse whole `<node>` elements (grep-per-line decouples text from bounds);
   python heredocs, not inline `$(...)` (silent quoting loss); sleep ~2s and
   re-dump after screen changes; graphics-drawn UIs (QR codes) have zero text
   nodes — probe their HTTP ports from the LAN instead.
4. **Installs lie: `Success` ≠ landed.** Boxes drop idle ADB sessions and a
   zombie session reports local Success while pushing nothing. Reconnect
   before EVERY command batch; after every install verify
   `dumpsys package <pkg> | grep -E "versionName|lastUpdateTime"`; bump
   versionName on every build so staleness is visible in one probe.
5. **Mobile vs TV builds:** mobile builds often self-exit ~5s after splash on
   TV boxes with NO crash log (server-side device rejection inside the app).
   Prefer TV-native `.tv`/leanback variants. **Preinstalled ≠ working:** check
   `cmd package resolve-activity` before wiring a tile — firmware stubs ship
   with zero launchable activities.
6. **Never fight the user for the screen.** If taps stop landing or the shade
   won't collapse, the human may be holding the phone — ask. Pattern/PIN/
   fingerprint locks are a human gate: ask once, clearly, and wait.
7. **Success = specific on-screen evidence**, never tool output: the exact UI
   text, the resumed activity, the version stamp.

## Phones — backup, unlock, custom ROM

- **Backup FIRST, no-root, before any unlock/flash talk.** Everything
  reachable without root: `adb pull /sdcard/...` for media/Download/WhatsApp
  (`/sdcard/Android/media/com.whatsapp` incl. crypt14 DB) + `content query`
  dumps of sms / call_log / contacts. Verify file count + du before saying
  done; retry-wrap every pull (USB re-enumerates mid-transfer; a dropped pull
  is not a failed backup — resume).
- **Codename trap: model ≠ ROM-scene codename.** A Redmi 12 5G reports
  `river` but the custom-ROM scene calls it `sky`; `crdroid.net/river` is a
  Moto G7 — wrong device. `fastboot getvar product` from the phone is ground
  truth; cross-check the ROM device-tree README before downloading anything.
- **Vendor unlock gates are hostile by design — automate around them**, never
  fabricate success. MIUI/HyperOS order (each step verified live): settings
  put oem_unlock_allowed=1 → Mi account present (dumpsys account) → Xiaomi
  Community app installed → in-app unlock APPLY (quota resets 00:00 GMT+8;
  the failed apply itself arms the bind) → Settings → Mi Unlock status → Add
  account and device (silent no-op without a Community apply) → fastboot →
  Mi Unlock Tool → 72h wait. If apply/bind fails with account errors, CHECK
  ACCOUNT AGE (30+ days) before blaming the quota.
- **ROM selection: live OTA updates are the user's non-negotiable filter** —
  drop candidates without them before comparing anything else. Flash order
  per the ROM wiki (recovery both slots → Format Data → sideload → GApps);
  remove Google accounts before a clean flash (FRP).
- **Driving loop:** wake → dismiss-keyguard → dump → grep bounds → input tap
  center → re-dump to verify.

## TV boxes (H96 / X96 / Tanix / T95 class)

- **Connect:** network ADB preferred (`adb connect <ip>:5555`, enable via
  Developer options; needs same LAN). Boxes drop idle ADB silently — the
  reconnect ritual is rule 4.
- **Inventory first:** full `pm list packages` sweep before claiming anything
  is missing (half the target apps are preinstalled). Grep by VENDOR prefix,
  not product name — sibling builds surface.
- **Sideload ladder** ("your device isn't compatible" = vendor allowlist,
  don't fight the store): check for a preinstalled `.tv` variant first →
  Aptoide API `ws75.aptoide.com/api/7/app/get/package_name=<id>` →
  `nodes.meta.data.file.path`, verify filesize + signature owner →
  `aapt2 dump badging` (minSdk, leanback) → install. apkpure direct links are
  bot-walled.
- **HOME override:** `cmd package set-home-activity` returns Success but does
  NOT stick; `cmd role add-role-holder android.app.role.HOME` silently
  no-ops on SDK-29 TV builds. What works: `pm disable-user --user 0
  <stock.launcher>` (reversible with `pm enable`). Verify with
  `mResumedActivity` after every step.
- **Custom launcher (proven pattern):** pure-Java single Activity, ZERO
  dependencies, programmatic UI; minSdk 26 / targetSdk 33 (34 forces the PLAY
  media-button service on TV). Toolchain pins: Java 17 + AGP 8.5.2 + Gradle
  8.7 + platforms;android-34, accept licenses before first build. TILES[]
  table drives everything; missing apps fall back to `market://details?id=`
  (~10s to render on weak boxes — don't test at 4s) with a toast.
- **Layout law: run `wm size` BEFORE designing any box UI.** Cheap "4K" boxes
  render 720p buffers; fixed grids sized for 1080p paint rows off-screen.
  Tile height ≤96dp, max 4 rows + header, side margins ≥46px (TV overscan),
  focus-highlight scale ≤1.03×. Verify by parsing bounds from a dump (max Y
  < screen height).
- **Focus law:** a HOME activity returning from an app can come back with NO
  view focused = remote feels dead. `if (getCurrentFocus()==null)
  firstTile.requestFocus()` in onWindowFocusChanged.
- **Timezone law:** these boxes ship `persist.sys.timezone=Asia/Shanghai`.
  Any "clock is wrong" report → `adb shell setprop persist.sys.timezone
  Pacific/Auckland` first, app code second.
- **Remote replacement ladder:** HDMI-CEC first (free — the TV remote may
  already drive the D-pad, `dumpsys hdmi_control`) → Google TV remote app is
  broken on much generic firmware (insta-drops clients, no dialog;
  force-stop needs `am start-service .../RemoteService` to revive; NEVER
  reboot to fix — network ADB dies with no remote to re-enable it) →
  **Zank Remote** (Aptoide server APK + phone client, no pairing; port found
  via `netstat -tln`) → BT air mouse (BT usually genuinely works; verify
  listings ≥300 orders, ≥4.5★) → USB keyboard always works.
- **4K upgrade path:** the custom-ROM scene concentrates on Amlogic
  S905X3/X4 boxes (CoreELEC boots from microSD with zero flashing; slimBOXtv
  as maintained AOSP). Allwinner/Rockchip scenes are thin — avoid for hacking.
  Widevine is L3 regardless of claims → DRM services cap at SD.

## WSL → Windows adb

- adb lives on Windows, not WSL: locate with
  `/mnt/c/Windows/System32/cmd.exe /c "where adb"` (here it ships inside the
  PhoenixSuit flash tool; fallbacks `/mnt/c/platform-tools/adb.exe`, SDK
  platform-tools). `adb install` needs WINDOWS paths → `wslpath -w` every APK.
- CRLF trap: adb.exe emits `\r\n` — `tr -d '\r'` before every grep anchor or
  exact-match inventory reports everything missing.
- USB-not-showing ladder: `adb devices` empty → PowerShell PnP probe
  (`Get-PnpDevice -PresentOnly`, VIDs: 18D1 Google / 1F3A Allwinner / 2207
  Rockchip) — empty PnP = no handshake at all (dev options, DATA cable, other
  port, RSA popup); PnP present + adb empty = popup pending or stale daemon.
  Then prefer network ADB.
- Wrapper: `scripts/h96_adb.sh` (devices/connect/install/shell with
  auto-discovery + PnP probe).

## Built-app forensics (AAB / EAS — no device needed)
Recovering config, content, and build intelligence from a compiled Android app when
source is lost (legitimate for your own apps):
- **AAB = zip.** Unzip; read `base/assets/app.config` FIRST — the FULL resolved Expo
  config as plain JSON (package name, versionCode, SDK, orientation, icon, and
  critically `extra.eas.projectId`). It survives even when every repo copy is gone.
- **JS bundle:** `base/assets/index.android.bundle`. Magic bytes `c6 1f bc 03` =
  Hermes BYTECODE, not plain JS — do not read as source. `strings -n 6` over it
  still recovers every string literal (all copy text, endpoint URLs, routes, colors,
  state/action names); for text-driven apps the string table recovers the entire
  written content verbatim. Logic is only semi-recoverable from bytecode (structure,
  not variable names) — enough to blueprint a faithful rebuild. Secrets-scan the
  string table (`api_key`, `bearer`, `token`) as part of any security review.
- **App art lives in `base/res/`, not `base/assets/`:** launcher icons in
  `res/mipmap-*/` (xxxhdpi highest density), splash in `res/drawable-*/`. Quality
  ceiling: the launcher icon is only ~192px at xxxhdpi — a 512×512 store listing
  icon would be an upscale; chase the source snapshot (usually 1024×1024
  `assets/icon.png`) first, and remember the splash is often the HIGHEST-resolution
  brand art present. **Most `res/` PNGs are NOT app art** (`abc_*`, `ic_call_*`,
  `notify_*` are library resources — several hundred lookalikes); confirm candidates
  against `app.config`'s icon/splash paths. A code-rendered UI ships no gameplay
  images — screenshots require RUNNING the app (AAB → APKs → install →
  `adb exec-out screencap`). **Prove a recovered asset is the shipped one before
  publishing:** downscale the candidate to the AAB icon's size and compare pixels
  (~85%+ match confirms identity); cross-check against the theme/palette file before
  calling a mark stale — confirm with the owner rather than silently "fixing".
- **Source snapshots: check completeness before trusting.** Grep a recovered zip
  for features the SHIPPED artifact has (endpoint names, component names, state
  keys) — a snapshot predating later work silently restores an older app; reconcile
  against the built artifact, then re-apply whatever is newer.
- **EAS build history (Expo):** token via the redirect pattern, never inline
  (`IFS= read -r TK < <secrets-file>`). `eas build:list` REFUSES outside a project
  dir — a minimal one is `package.json` + `app.json` with `expo.slug`/`expo.owner`/
  `expo.extra.eas.projectId` (get the ID from the AAB's app.config) + `eas.json`.
  Build records give status, profile, versionCode, log URL, and the **Application
  Archive URL** (the shipped AAB itself, re-downloadable). The `api.expo.dev/graphql`
  schema is nonstandard — introspect `__type` before querying; plain REST
  build-list endpoints 404.
- **Source-recovery priority:** (1) EAS web dashboard source archives; (2) Windows
  VSS shadow copies of the lost folder (needs ELEVATED PowerShell — non-admin
  GLOBALROOT reads return silently empty); (3) AAB reconstruction (string-table
  content + bytecode structure blueprint, rebuild on the same SDK).
- **Preservation rule:** the shipped AAB is a single point of failure while source
  is missing — copy it to at least three locations. A build that passed testing
  needs no rebuild; recovery work is for future versions only.

## References

- `references/adb-windows-quirks.md` — full quirk list: CRLF, idle-drop,
  diagnosis ladder, foreground/launch ground truth, uiautomator parser.
- `references/tv-box-playbook.md` — verified package-ID table, launcher
  build recipe + pins, HOME takeover, remote saga, store-verdict reading,
  4K path.
