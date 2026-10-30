---
name: usb-repair-boot-drive
description: "Build a bootable USB or Ventoy multi-boot repair stick."
---

# Bootable USB Repair Drive

## When to use
- A Windows PC will not boot, or boots to a black screen / recovery loop, and
  you need an out-of-band environment on physical media.
- A network/PXE path is unavailable, refused, or is itself the suspect (see the
  PXE skills first — PXE is faster than physical media when it works).
- You need a portable toolkit for offline driver work, disk repair, or imaging.

## Choose the image by what you are actually fixing

| Symptom | Right image |
|---|---|
| Won't boot, disk/FS errors, need to inspect or copy data | **SystemRescue** (Linux) |
| Windows needs in-place repair / dism / sfc / bcdboot | **Windows install ISO** (has its own WinRE) |
| Hardware diagnostics, memory/disk testing | SystemRescue (memtest, smartctl) |
| Bare-metal install onto a new disk | Windows install ISO |

Do not use a Linux rescue image to "repair Windows" — it can fix a filesystem
and copy data, but it cannot run `dism` or `sfc`. Match the tool to the job.

## Procedure (Windows host, no extra software)

1. **Confirm the target disk.** `Get-Disk` then match by SIZE and bus. Writing to
   the wrong disk destroys it — state the disk number out loud before proceeding
off. Never infer the disk from drive letter.
2. **Partition as GPT + FAT32 for UEFI**, MBR + NTFS only for legacy BIOS.
   Most modern machines are UEFI; a FAT32 partition also keeps the drive usable
   for small files.
   - FAT32 caps a single file at **4GB**. A full Windows ISO (`install.wim` is
     frequently >4GB) will NOT fit — you must either split the image or use a
     tool that handles it. This is the #1 silent failure: the copy fails
     partway and the resulting drive looks bootable but is not.
3. **Write the image** with the appropriate tool:
   - ISO → USB, byte-for-byte: `dd` (Linux) or Rufus/`dd` mode. Do NOT just
     unzip an ISO onto a FAT32 drive.
   - Windows ISO >4GB: use Rufus (handles the split) or split `install.wim`
     with `dism /Split-Image`.
4. **Verify the write**, do not assume it:
   - Compare the first and last megabytes against the source ISO
     (`dd` + `sha256sum` on the extracted range), or
   - Mount the drive and confirm the expected directories exist
     (`sources/`, `boot/`, `EFI/`), AND
   - Boot it on the target machine. A drive that "finished copying" is not a
     drive that boots.
5. **Eject cleanly** and label the physical stick.

## Multi-boot stick with Ventoy (several ISOs, one stick)

When one stick must carry more than one tool — a RAM test, a Linux rescue image,
AND a Windows installer — use **Ventoy** instead of imaging per-ISO. Install
Ventoy once, then just copy ISO files onto its data partition; each ISO becomes
a boot entry. No re-imaging to swap tools, and you can add/drop an ISO later
without touching the rest.

**Layout that fits an 8 GB stick (~5.5 GB used):**
- Windows 10 IoT LTSC 2021 x64 (~4.6 GB) — clean-install target; IoT LTSC has
  no Store/telemetry/bloat, supported to 2032.
- SystemRescue (~870 MB) — gparted, testdisk, smartmontools, ddrescue, photorec,
  ntfsfix, plus ip/ping/nmap/tcpdump/ssh for network work.
- MemTest86+ (~6 MB) — standalone RAM test; boots in seconds.

Leaves ~2 GB scratch on the data partition for pulling files off a dying drive.
Win11 (~5.4 GB) will NOT fit alongside Win10 on 8 GB.

**Install:** run `Ventoy2Disk.exe -i <disk_number>` (disk number from
`Get-Disk`). Then copy ISOs to the data partition (E:) and verify with
`Get-ChildItem E:\` + `Get-Volume -DriveLetter E`.

**Repair order:** MemTest86+ first (4+ passes, 30-60 min — bad RAM wastes every
later step) → SystemRescue (`smartctl -a /dev/sda`; ddrescue data off BEFORE
any repair if the disk is dying) → Win10 clean install or Setup's "Repair your
computer" (bootrec / sfc / DISM).

**Ventoy-specific pitfalls:**
- `Ventoy2Disk.exe` is a **GUI app** — run headless it hangs silently waiting for
  a click (looks like a timeout, not an error). Pipe-tricks (`echo y |`,
  `Start-Process -Wait`) do NOT work. Run it interactively, or partition by hand:
  `diskpart` → `select disk N` / `clean` / `create partition efi size=100` /
  `format fs=fat32 quick label=VENTOY` / `assign letter=F` / `create partition
  primary` / `format fs=fat32 quick label=DATA` / `assign letter=E`, then copy the
  Ventoy EFI files to F: and data files to E:.
- After Ventoy repartitions the stick, **WSL loses the E: mount** — remount with
  `mkdir -p /mnt/e && mount -t drvfs E: /mnt/e`, and kill any `cp` still writing
  to the stale mount.
- **WSL `cp` to a cheap USB stick is 1-2 MB/s.** Copy from Windows instead:
  `cmd /c copy /Y <src> E:\<name>.iso` — 3-5x faster (a 4.6 GB ISO is 15-30 min
  on an ADATA/Kingston stick).
- **Verify downloads are real.** GitHub/SourceForge redirect pages sometimes save
  as a few-hundred-byte text file. `file <iso>` must say
  "ISO 9660 CD-ROM filesystem data (bootable)" and the size must match.

## Pitfalls
- **The 4GB FAT32 ceiling** — the single most common cause of a drive that
  seems fine and will not boot.
- **Wrong disk** — always verify by size + bus, never by letter.
- **Secure Boot**: a custom Linux rescue image may need Secure Boot disabled,
  or must be signed. Note this before travelling to the machine.
- **USB 2.0 is more reliable than 3.0 for older firmware** — if a board will
  not see the drive, try a USB 2.0 port and a USB 2.0 stick.
- **NTFS on the USB**: many UEFI implementations only read FAT32. If the board
  ignores the drive, check the firmware's supported filesystem before rebuilding.
- **Verify by booting.** Writing can report success while the bootloader is
  absent.

## Related
- Network boot alternative: `pxe-network-repair` / `pxe-windows-repair`
- Diagnosing the unbootable machine itself: `pc-repair-triage`
