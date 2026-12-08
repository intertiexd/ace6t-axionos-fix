# Changelog

## v2.0.0 (2026-12-08)
- **Complete root-cause fix:** Systemlessly mounts the 58 differing stock `PLR110_16.0.10.500 (CN01)` `/odm` camera sensor drivers, tuning bins, AWB parameters, DNG matrices, and configs over `macan` (OnePlus 15R) AxionOS builds.
- **Fixes `1x` shutter freeze / unsaved photos** (`msm_cvp` / `GMEfusion` validation error).
- **Fixes `2x` zoom instant crash** (`vendor.qti.camera.provider-service_64` `SIGABRT`).
- **Fixes `0.6x` ultrawide distortion natively** with full lens distortion correction intact (supersedes v1.x).
- **Fixes 16MP front selfie camera (`IMX471`, `0x471`)** probe failure.
- Added `ro.boot.prjname=24855` safety guard and automatic removal of legacy `ace6t_uw_fix`.
- Added `updateJson` support for in-app updates in ReSukiSU / KernelSU / Magisk.

## v1.1.0 (2026-12-06)
- Initial dynamic patcher workaround for `0.6x` ultrawide MVG SAT warp distortion.
