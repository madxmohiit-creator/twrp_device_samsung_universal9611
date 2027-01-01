# Galaxy F41 (`SM-F415F`) — Isolated 6.12 Kernel Overlay

This folder lives inside the same repository as the TWRP trees **without touching `twrp/` or `.github/workflows/build.yml`**. You never need to disconnect this repository or create a separate GitHub repo.

The full Linux `6.12` source tree is **not** committed here. Instead, `.github/workflows/build-kernel-6.12.yml` checks out this repo, clones the upstream `android16-6.12` Exynos 9611 driver base on the GitHub runner, and applies your owned overlay from this directory at build time.

## Layout

```text
kernel_f41_612/
├── README.md                        # This guide
├── configs/
│   ├── f41_overrides.config         # F41-only Kconfig fragment merged on top of base defconfig
│   ├── dtb/exynos9611-f41.cfg       # mkdtboimg.py config for exynos9611-f41.dtb
│   └── dtbo/f41.cfg                 # mkdtboimg.py config for exynos9611-f41_swa_open_00.dtbo
├── dts/
│   └── exynos9611-f41_swa_open_00.dtso  # F41 DTBO overlay (drop custom exynos9611-f41.dts here anytime)
└── patches/
    └── .gitkeep                     # Drop ordered *.patch files here (applied cleanly with git apply)
```

## How to Take Full Control Gradually

1. **Baseline probe first (no flash required):** Run `Build 6.12 Kernel for Galaxy F41 (Experimental)` with defaults (`kernel_ref=release`, `builtin_mode=all_builtin`, `dtbo_hw_rev_end=0x000000ff`, `pack_ak3=true`). Download `config_audit.txt` and `kernel-6.12.config`.
2. **Override DTS:** Right now the workflow derives `exynos9611-f41.dts` from `exynos9611-m31.dts` (changing `model` and `compatible` to `f41`). When you want full ownership of the board DTS, save your own `exynos9611-f41.dts` under `kernel_f41_612/dts/` — the workflow detects and copies it automatically.
3. **Add isolated fixes as patches:** Put numbered patches (`0001-f41-deep-sleep.patch`, `0002-f41-dwc3-otg.patch`, `0003-f41-camera-fxt-v41.patch`, etc.) in `kernel_f41_612/patches/`. They are applied in alphabetical order on every build so every change stays auditable and reversible.
4. **Tune config cleanly:** Edit `kernel_f41_612/configs/f41_overrides.config` instead of mutating upstream defconfigs.

## Safety Before Any Hardware Flash

- Always keep a TWRP backup of your working **4.14 `boot.img` + `dtbo.img`** before flashing any experimental 6.12 zip.
- On a boot crash, force-boot back into working **4.14 TWRP** (**Power + Vol Down** → **Power + Vol Up**) and pull `/sys/fs/pstore/console-ramoops-0` before booting Android.
- `twrp/` and `.github/workflows/build.yml` are completely isolated — running or editing `kernel_f41_612/` never triggers or affects TWRP builds.
