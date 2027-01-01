# Tester Flashing & Log Collection Guide (Exynos 9611)

This guide is for testing **unverified** TWRP 12.1 builds on **Galaxy M31 / M31 Prime (`SM-M315F`)**, **Galaxy M21 (`SM-M215F`)**, **Galaxy M21s (`SM-F415F` Brazil/ZTO rebrand)**, **Galaxy M31s (`SM-M317F`)**, and **Galaxy A51 (`SM-A515F`)** — and for grabbing crash logs when testing the experimental **6.12 kernel** on **Galaxy F41 (`SM-F415F`)**.

| Device | Model | Package Prefix | Status |
| --- | --- | --- | --- |
| Galaxy F41 | `SM-F415F` | `twrp_f41` | **Verified on hardware** |
| Galaxy M31 / M31 Prime | `SM-M315F` | `twrp_m31` | **Untested — needs tester** |
| Galaxy M21 | `SM-M215F` | `twrp_m21` | **Untested — needs tester** |
| Galaxy M21s (Brazil/ZTO) | `SM-F415F` | `twrp_m21s` | **Untested on M21s firmware** (same hardware as F41) |
| Galaxy M31s | `SM-M317F` | `twrp_m31s` | **Untested — needs tester** |
| Galaxy A51 | `SM-A515F` | `twrp_a51` | **Untested — needs tester** |

---

## 1. Before You Flash (Required)

1. Confirm your exact model number in **Settings → About phone** (`SM-F415F`, `SM-M315F`, `SM-M215F`, `SM-M317F`, or `SM-A515F`).
   - Do **not** flash `twrp_m21` on `SM-M215G` (M21 2021) — it has not been verified yet.
   - Do **not** flash any of these on `SM-M307F` (Galaxy M30s) — it uses Boot Header v1 and legacy non-dynamic partitions (no stock `super`), so it is not compatible with these thin overlays.
   - Do **not** flash any of these on `SM-A217F` (Galaxy A21s / Exynos 850).
2. Confirm your **bootloader is unlocked**.
3. Keep your **stock firmware (`AP` tar.md5)** downloaded on your PC so you can recover via Odin if a test build fails to boot.
4. Pick the right tar file:
   - **`twrp_<device>.tar.md5`** *(safest if you already have disabled `vbmeta` flashed)* — flashes **recovery only**.
   - **`twrp_<device>_with_vbmeta.tar.md5`** — flashes recovery + a generic 256-byte disabled `vbmeta.img` (`AVB0`, `rollback_index=0`, no device-specific keys):
     - **`flags=1`** *(default, verified on F41 — `HASHTREE_DISABLED`)*: SHA-256 `aafca00ca6b2d917854d6240a2e20dbb6b9dbbe09edb39d4fe2b04a7d50ee67a`.
     - **`flags=3`** *(optional fallback if a bootloader rejects `flags=1` — `HASHTREE_DISABLED | VERIFICATION_DISABLED`)*: SHA-256 `180f57b63f4cf9ec577b346e3969b258af3d61fb14d119afe03290c4e44ab042`.
     - **Important warning:** Switching from stock enforcing `vbmeta` to disabled `vbmeta` changes Keymaster's `vendor_patchlevel` (causing `swd_key_upgrade() returns -38`). If that happens, you must wipe **Metadata** and run **Format Data (`yes`)** once.

---

## 2. Flash with Odin

1. Boot the phone into **Download Mode**.
2. Open **Odin** on Windows and load `twrp_<device>.tar.md5` (or `twrp_<device>_with_vbmeta.tar.md5`) into the **AP** slot.
3. Open **Options** and **uncheck Auto Reboot**.
4. Click **Start** and wait for **PASS!**.
5. Hold **Power + Volume Down** until the screen goes black, then **immediately** hold **Power + Volume Up** to boot directly into TWRP.

---

## 3. What to Test

Check each item and report pass/fail:

- [ ] Boots to TWRP (does not reboot to Download Mode or black-screen)
- [ ] Display alignment around the notch/camera cutout (`TW_Y_OFFSET` / `TW_H_OFFSET`)
- [ ] Touchscreen works across the full screen
- [ ] Screen lock PIN prompt appears and decrypts Internal Storage (if using `enable_crypto=true`)
- [ ] Rebooting back to Android still unlocks with your **same PIN** (no `"password already set"` error)
- [ ] **Mount → Enable MTP** shows Internal Storage in Windows File Explorer
- [ ] **Backup** screen shows `EFS` and `CPEFS` cleanly with no duplicate entries

---

## 4. Collect Logs (Windows PowerShell)

Connect the phone in **TWRP** (unlock your PIN first if encrypted), then run both commands:

```powershell
adb pull /tmp/recovery.log recovery.log
```

```powershell
@'
echo === DEVICE ===
getprop ro.product.model
getprop ro.product.device
getprop ro.twrp.version
getprop ro.boot.bootloader
getprop ro.boot.revision
getprop ro.boot.dtbo_idx
getprop ro.boot.vbmeta.size
getprop ro.boot.veritymode
cat /sys/class/backlight/panel/max_brightness

echo === DMCTL ===
ls -l /system/bin/dmctl
/system/bin/dmctl list devices

echo === EFS_FSTAB ===
grep -E "efs|cpefs" /etc/recovery.fstab
grep -E "efs|cpefs" /etc/twrp.flags
grep -iE "parent partition|busy|efs|cpefs" /tmp/recovery.log

echo === CRYPTO_TEE ===
ps -A -o USER,PID,NAME | grep -E "tz|keymaster|gatekeeper"
ls -laZ /mnt/vendor/efs/tee/srt/
getprop keystore.crash_count
getprop twrp.crash_counter

echo === MTP_USB ===
getprop sys.usb.config
getprop sys.usb.state
cat /config/usb_gadget/g1/idVendor
cat /config/usb_gadget/g1/idProduct
ls -la /dev/usb-ffs/mtp/

echo === PARTITIONS ===
blockdev --getsize64 /dev/block/by-name/super
blockdev --getsize64 /dev/block/by-name/recovery
'@ -replace "`r","" | adb shell | Out-File -Encoding utf8 twrp_diag.txt
```

Send back **`recovery.log`**, **`twrp_diag.txt`**, and your exact **model + ROM/Android version**.

---

## 5. Collecting Crash Logs for Experimental 6.12 Kernel Tests (F41)

Always keep your working **4.14 boot.img** backed up inside TWRP before flashing any 6.12 test zip.

If a 6.12 test boot crashes or loops back to bootloader, force-boot into your working **4.14 TWRP** (**Power + Vol Down** → **Power + Vol Up**) and pull `pstore` logs before booting Android:

```powershell
@'
echo === PSTORE ===
ls -lh /sys/fs/pstore/
cat /sys/fs/pstore/console-ramoops-0
'@ -replace "`r","" | adb shell | Out-File -Encoding utf8 k612_ramoops.txt
```

If it stops booting completely, restore your backed-up **4.14 `boot.img` + `dtbo.img`** in TWRP (or flash stock `AP` in Odin).

---

## 6. If a Test Build Does Not Boot

1. Hold **Power + Volume Down** for ~8 seconds, then enter **Download Mode**.
2. Flash your saved **stock `recovery.img`** (packed as `.tar`) or full stock **`AP`** package in Odin **AP** slot (keep `HOME_CSC` if you want to avoid wiping data on stock).
3. Report the exact behavior (stuck on logo, instant reboot to Download Mode, black screen with vibration, or shifted screen/dead touch).
