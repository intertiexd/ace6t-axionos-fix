# Changelog

## v2.0.1 (2026-12-08)
- **Hotfix for cold-boot `OplusCamera` crash on ReSukiSU / KernelSU / Zygisk:**
  - Fixed `post-fs-data.sh` where `toybox mount --rbind` did not recursively preserve child bind-mounts under `/odm/lib64/camera`.
  - Copies the ~5 MB of small app-readable camera configs (`/odm/etc/camera/config`, `dng`, and 8 top-level configs) directly into read-only `tmpfs` so KernelSU / ReSukiSU `try_umount` of `/data/adb/modules` never leaves 0-byte stubs inside `com.oplus.camera`'s mount namespace.
  - Large HAL-only blobs (~172 MB) remain zero-RAM bind mounts.
- Added `updateJson` in `module.prop` for native in-app updates in ReSukiSU / KernelSU / Magisk.

## v2.0.0 (2026-12-08)
- **Complete root-cause fix:** Systemlessly mounts the 58 differing stock `PLR110_16.0.10.500 (CN01)` `/odm` camera sensor drivers, tuning bins, AWB parameters, DNG matrices, and configs over `macan` (OnePlus 15R) AxionOS builds.
- Fixes `1x` shutter freeze, `2x` zoom instant crash, `0.6x` ultrawide distortion natively, and 16MP front selfie camera (`IMX471`, `0x471`).
- Added `ro.boot.prjname=24855` safety guard and automatic removal of legacy `ace6t_uw_fix`.

## v1.1.0 (2026-12-06)
- Initial dynamic patcher workaround for `0.6x` ultrawide MVG SAT warp distortion.
