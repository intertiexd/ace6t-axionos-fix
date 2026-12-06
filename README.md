# OnePlus Ace 6T (`PLR110`) — 0.6x Ultrawide Fix for AxionOS (`macan`)

A lightweight, systemless **KernelSU / ReSukiSU / Magisk / APatch** module that fixes the severely stretched/clamped `0.6x` ultrawide camera image on the **OnePlus Ace 6T (`PLR110`)** running **AxionOS (`macan`)** (and similar AOSP builds bundling OnePlus 15R `odm` camera configs + `OplusCamera`).

## Root Cause

On `PLR110` running `macan` (OnePlus 15R) camera configs, switching to `0.6x` in **PHOTO** mode causes OPlus's MVG SAT fusion engine (`com.oplus.node.mvgsat.so` / `OplusSATFusionOfflineReprocess`) to fail matrix inversion every frame:

```text
E MVG : feature_aid.cpp:534 optimize_intrinsic() optimization result, failed to lm_for_cammera
E MVG : maths.cpp:219 inv() sum is zero!
```

This corrupts the 33×25 SAT warp grid, shoving the valid `0.6x` image into the top-right corner and stretching/clamping the left and bottom edges (while **PRO** mode `0.6x`, which bypasses MVG SAT, remains completely normal).

## What This Module Does

No proprietary vendor files are redistributed — at install time (`customize.sh`), the module copies your ROM's own `/odm/etc/camera/` configs and applies two targeted patches, then bind-mounts them in `post-fs-data.sh` with the proper `u:object_r:vendor_configs_file:s0` SELinux context before `vendor.camera-provider` starts:

1. **`/odm/etc/camera/mvg_sat_config.json`**: Sets `warp_mode` to `0` and zeroes `align_strength_preview` / `align_strength_video` / `align_strength_fallback`.
2. **`/odm/etc/camera/CameraHWConfiguration.config`**: Switches `CustomFusionPipelineName` from `OplusSATFusionOfflineReprocess` to `OplusSATOfflineReprocess`.

## Installation

1. Download `Ace6T-UW-Fix-v1.1.0.zip` from **Releases**.
2. Flash in **ReSukiSU / KernelSU / Magisk / APatch**.
3. Reboot.

To revert, simply disable or uninstall the module and reboot.

## Credits

* Diagnosed and built with **Antigravity (Gemini)**.

