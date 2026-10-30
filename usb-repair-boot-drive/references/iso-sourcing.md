# ISO Sourcing (live-verified URLs)

Verified 2026-09-18. Always re-check versions with the API/page commands below —
these move, and a stale version number wastes a download cycle.

## Ventoy (the multi-boot manager)

Get the current release + all asset URLs without guessing:

```bash
curl -s https://api.github.com/repos/ventoy/Ventoy/releases/latest \
  | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['tag_name']);[print(a['name']) for a in d['assets']]"
```

As of writing: **v1.1.17**

- Windows: `https://github.com/ventoy/Ventoy/releases/download/v1.1.17/ventoy-1.1.17-windows.zip`
- Linux: `https://github.com/ventoy/Ventoy/releases/download/v1.1.17/ventoy-1.1.17-linux.tar.gz`
- LiveCD: `https://github.com/ventoy/Ventoy/releases/download/v1.1.17/ventoy-1.1.17-livecd.iso`
- Checksums: `.../download/v1.1.17/sha256.txt`

URL pattern: `https://github.com/ventoy/Ventoy/releases/download/v<TAG>/ventoy-<TAG>-windows.zip`

## SystemRescue (Linux repair environment)

Download page (authoritative): `https://www.system-rescue.org/Download/`

Scrape the current ISO link:

```bash
curl -s https://www.system-rescue.org/Download/ | grep -oiE 'href="[^"]*\.iso"'
```

As of writing: **13.02**

- `https://fastly-cdn.system-rescue.org/releases/13.02/systemrescue-13.02-amd64.iso`
- Size: 1,381,629,952 bytes (~1.29 GiB / ~1.38 GB)

URL pattern: `https://fastly-cdn.system-rescue.org/releases/<VER>/systemrescue-<VER>-amd64.iso`

NOTE: 13.02 is **~500 MB bigger** than the 12.03 used previously (870 MB). On an
8 GB stick that costs part of the scratch space:

- With 12.03: 4.6 + 0.87 + 0.006 ≈ **5.5 GB** used → ~2.2 GB free
- With 13.02: 4.6 + 1.38 + 0.006 ≈ **6.0 GB** used → ~1.7 GB free

Both fit. If you want the bigger scratch partition, pin to an older release
(e.g. replace `<VER>` with `12.03` in the URL pattern above).

There is no `sha256sum.txt` or `/releases/latest/` endpoint on the CDN — compare
against the checksum published on the Download page.

## MemTest86+ (RAM test)

Page: `https://memtest.org/`

Scrape current links:

```bash
curl -s https://memtest.org/ | grep -oiE 'href="/download/[^"]*"'
```

As of writing: **v8.10**, path pattern `https://memtest.org/download/v<VER>/<file>`

- x86_64: `.../download/v8.10/mt86plus_8.10_x86_64.iso.zip` (233,712 bytes)
- i586 (32-bit): `.../download/v8.10/mt86plus_8.10_i586.iso.zip` (232,182 bytes)
- Grub variant: `.../download/v8.10/mt86plus_8.10_x86_64.grub.iso.zip`
- Windows USB installer: `.../download/v8.10/mt86plus_8.10_USB_Installer.exe`

The download is a **zip containing the ISO** — unzip it before putting it on the
stick, and use `mt86plus_..._x86_64.iso` (not the .zip) as the Ventoy payload.

## Windows 10 IoT LTSC 2021 (clean-install target)

Microsoft Eval Center: `https://www.microsoft.com/en-us/evalcenter/evaluate-windows-10-iot-enterprise`

This is a **login-gated** download — do not expect a curl-able direct link. Check
for a local copy first before touching the web:

```bash
find /mnt/c/Users -maxdepth 4 -iname '*iot*ltsc*.iso' -o -iname '*ltsc*.iso' 2>/dev/null
```

Known local copy: `/mnt/c/Users/Admin/pxe/win10_iot_ltsc.iso` (4.6 GB)

## The redirect-page trap

GitHub release pages and SourceForge mirrors frequently return an HTML/redirect
stub that saves as a tiny text file. **Always check the artifact before trusting
it:**

```bash
file <downloaded.iso>
# Must be: ISO 9660 CD-ROM filesystem data (bootable)
# A few-hundred-byte file saying "ASCII text" = a redirect page, not an ISO.

# size sanity check
ls -lh <downloaded.iso>
curl -sIL <url> | grep -i content-length   # compare against the file on disk
```

Ventoy/MemTest86+ come from GitHub/memtest.org (clean). SystemRescue from
SourceForge needs the **direct mirror** (`master.dl.sourceforge.net`), not the
download-page URL — or just use the fastly-CDN link above.
