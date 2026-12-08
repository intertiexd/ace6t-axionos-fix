# OnePlus Ace 6T (`PLR110` / `macanc`) — Full Camera Fix for AxionOS (`macan`)

A systemless **ReSukiSU / KernelSU / Magisk / APatch** module that fixes **all rear and front camera issues** when running **AxionOS (`macan`)** — or other AOSP ROMs built for the global **OnePlus 15R (`CPH2767`)** — on the Chinese **OnePlus Ace 6T (`PLR110`)**.

> **Upgrading from v1.x?** v1.x only patched two config files as a workaround for `0.6x` ultrawide distortion. **v2.x completely replaces v1.x** by solving the actual root cause natively across all lenses (and automatically removes legacy `ace6t_uw_fix` on install).

---

## Root Cause

Although the **OnePlus Ace 6T (`PLR110`, `ro.boot.prjname=24855`)** and global **OnePlus 15R (`CPH2767`, `OP612DL1`)** share the same Snapdragon 8 Gen 5 (`SM8845`) platform, their camera hardware profiles and `/odm` camera binaries are **not identical**:

* AxionOS (`macan`) ships `/odm` extracted from the global **OnePlus 15R (`macanEx`)**.
* Inside `/odm/lib64/camera/` and `/odm/etc/camera/`, **only `macanEx{Front,Main,Wide}`** sensor drivers, tuning binaries, AWB parameters, DNG matrices, and camera configs exist — **zero `macan{Front,Main,Wide}` (`PLR110`) files**.
* On top of main/ultrawide tuning and calibration differences, the **15R uses a 32MP front sensor with autofocus (`0x32e2`)**, while the **Ace 6T uses a fixed-focus 16MP Sony IMX471 (`0x471`)**.

---

## What It Appears Like (Symptoms on Stock AxionOS)

On an unpatched OnePlus Ace 6T running AxionOS (`macan`), the camera app exhibits all four of these symptoms:

1. **`1x` shutter freezes and never saves:** Pressing the shutter button hangs the capture pipeline and leaves `DCIM/Camera/` empty (`msm_cvp` / `GMEfusion` fails matrix validation: `ValidateTransformMatrix: actualVal 0.0`).
2. **`2x` zoom instantly crashes/quits the Camera app:** Switching to `2x` triggers a `SIGABRT` in `vendor.qti.camera.provider-service_64` (`Usecase::DumpSystemEvent` / `qsc setting write failed`).
3. **`0.6x` ultrawide looks severely stretched/warped:** In PHOTO mode, the image is shoved toward the corner with stretched/clamped edges (`MVG` logs `optimize_intrinsic() failed` and `inv() sum is zero!` every frame).
4. **Front selfie camera fails to open/probe:** Kernel logs show `macanExFront read id: 0x0 expected id 0x32e2`.

---

## What Our Module Fixes

This module packages **only the 58 differing camera files** (~32 MB compressed) from stock **`PLR110_16.0.10.500 (CN01)`** `odm.img` and mounts them systemlessly at early boot (`post-fs-data.sh`) before the camera HAL starts:

* **`1x` main camera (`macanMain`, `0x906`)** — shutter works cleanly and saves full-res photos with zero freeze.
* **`2x` in-sensor zoom (`SHDRINSENSORZOOM`)** — switches and captures with zero HAL crashes.
* **`0.6x` ultrawide (`macanWide`, `0x5608`)** — fixed natively with full lens distortion correction intact.
* **16MP front camera (`macanFront`, IMX471 `0x471`)** — probes and works cleanly.

### Why a Module Instead of Flashing `odm.img` in `fastbootd`?

Flashing the full ColorOS `PLR110` `odm.img` over AxionOS can **bootloop** the ROM because ColorOS `/odm` replaces AxionOS's SELinux policy (`odm_sepolicy.cil`), VINTF manifests, and hardware services (NFC, KeyMint, fingerprint, audio) — and gets wiped on every AxionOS OTA update anyway.

By contrast, this module:
* Uses a clean read-only Magic Mount (`tmpfs` + `mount --bind`) to hide the 15R `macanEx*` / `libafCustomParam_Cam1.bin` files while keeping stock `/odm` AI models and `components/` untouched, and remains fully compatible with ReSukiSU / KernelSU `try_umount`.
* Guards both installation (`customize.sh`) and boot (`post-fs-data.sh`) with `ro.boot.prjname == 24855` so it cannot accidentally activate on a real OnePlus 15R (`24877`).
* Survives AxionOS OTA updates, supports in-app updates via `updateJson`, and can be disabled in one tap.

---

## Installation

1. Download the latest **`Ace6T-Camera-Fix-v2.x.zip`** from **[Releases](https://github.com/intertiexd/ace6t-axionos-fix/releases)** *(do not download GitHub's "Source code" zip — the release zip contains the `PLR110` camera files)*.
2. Flash the zip in **ReSukiSU / KernelSU / Magisk / APatch**.
3. Reboot and enjoy all lenses (`0.6x`, `1x`, `2x`, and front camera).

To revert, simply disable or uninstall the module in your root manager and reboot.

---

## Credits

* Diagnosed, engineered, and built with **Antigravity (Gemini)**.
