# SM-F415F HyperOS 4 (`HyOS990`) Baseline Snapshot

Captured from TWRP (`4.14.357-Everline-AOSP`) on `2027-01-02` (`public/assets/aistudio/f41_hyos_baseline_ba537c00.txt`).

## Verified Hardware Values

| Field | Measured Value (`SM-F415F`) | Upstream `HyOS990` (`f41` / M21s) | Status |
| --- | --- | --- | --- |
| Model / Device | `SM-F415F` / `f41` | `SM-F415F` / `f41` | Match |
| Bootloader / Rollback | `F415FXXS3CXD1` (`rp=3`) | `F415FUBS3CWK2` (M21s) | Both rev 3 |
| Carrier / Region | `INS` (`sales_code=INS`, `SWA`/`OPEN`) | `ZTO` (Brazil) | **Diff — check APN/radio in Phase 4** |
| RAM | `5706604 kB` (`lpddr4_size=6`, `01,06,01,6G`) | 4 GB (M21s) | **Diff — tune LMK/zram/Lite in Phase 5** |
| `super` (`sda25`) | **`6539968512` bytes** | `SUPER_SIZE=6539968512`, `SUPER_GROUP_SIZE=6535774208` | **Exact match — no edit needed** |
| `userdata` (`sda32`) | `120103895040` bytes (~111.86 GiB / 128 GB UFS) | 64 GB (56.1 GB userdata) | Larger (dynamic, OK) |
| `metadata` (`sda24`) | `33554432` bytes (32 MiB) | 32 MiB | Match |
| `prism` (`sda26`) | Present (spare partition) | `RESCUE_PARTITION=prism` | Match |
| `lcdtype` / `dtbo_idx` | `9457731` / `0` | Exynos 9611 F41 panel | Note for display checks |
| Verified boot state | `orange`, `veritymode=disabled`, `vbmeta.device_state=unlocked` | Unlocked + disabled vbmeta | Ready |
| Hardware flags | `androidboot.hardware=exynos9611`, `revision=0`, `subpcb=0` | `exynos9611` | Match |

> **Note:** Both local `twrp/device/samsung/f41/BoardConfig.mk` and upstream `OrangeFox_f41/BoardConfig.mk` list `BOARD_SUPER_PARTITION_SIZE := 6836715520`, which is `+296 MiB` larger than the real hardware `sda25` (`6539968512`). `HyOS990/devices/f41/device.conf` already uses the exact hardware value (`6539968512`), so **no `SUPER_SIZE` change is needed** for the HyperOS build.

## Critical Partitions Map

- `efs`: `/dev/block/sda1` | `sec_efs`: `/dev/block/sda2` | `cpefs`: `/dev/block/sdd1`
- `dtbo`: `/dev/block/sda10` | `boot`: `/dev/block/sda12` | `recovery`: `/dev/block/sda13`
- `radio`: `/dev/block/sda14` | `misc`: `/dev/block/sda18` | `vbmeta`: `/dev/block/sda22` | `vbmeta_samsung`: `/dev/block/sda23`
- `metadata`: `/dev/block/sda24` | `super`: `/dev/block/sda25` | `prism`: `/dev/block/sda26` | `cache`: `/dev/block/sda28` | `userdata`: `/dev/block/sda32`

## Phase 1 & 2 Build Parameters

1. **`OrangeFox_f41`** (fork as-is): Actions → **Build OrangeFox** → Run workflow → artifact `OrangeFox_f41` (`OrangeFox_f41_recovery.img`).
2. **`HyOS990`** (fork as-is, AOSP testkeys fallback): Actions → **Build** → Run workflow:
   - `device`: `f41`
   - `sbl_ref`: `main`
   - `ota_base`: `none`
3. Upstream `HYOS_LINEAGE_VENDOR_F41_URL` (`lineage-24.0-20261024-UNOFFICIAL-f41.zip`) verified live (HTTP `200`) on `2027-01-02`.
4. Android 17 TWRP config (`twrp/device/samsung/f41/`) remains untouched.
