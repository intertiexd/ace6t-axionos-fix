#!/system/bin/sh
MODDIR="${0%/*}"

# Safety guard: only activate on OnePlus Ace 6T (PLR110, prjname 24855)
PRJ="$(getprop ro.boot.prjname)"
[ "$PRJ" = "24855" ] || exit 0

# Atomically build a merged read-only tmpfs directory in STAGE (keeping unchanged
# stock files from DST, omitting *macanEx* / libafCustomParam_Cam1.bin, and binding
# all PLR110 files from SRC), then recursively bind STAGE onto DST.
magic_mount_dir() {
  SRC="$1"
  DST="$2"
  CTX="$3"
  TAG="$4"
  STAGE="/dev/.ace6t_cam_stage_$TAG"

  [ -d "$SRC" ] && [ -d "$DST" ] || return 0

  find "$SRC" -type d -exec chmod 0755 {} +
  find "$SRC" -type f -exec chmod 0644 {} +
  chcon -R "$CTX" "$SRC" 2>/dev/null

  rm -rf "$STAGE" 2>/dev/null
  mkdir -p "$STAGE"
  mount -t tmpfs -o mode=0755,size=2M tmpfs "$STAGE" || return 1
  mount --make-private "$STAGE" 2>/dev/null
  chcon "$CTX" "$STAGE" 2>/dev/null

  # 1) Bind unchanged stock entries from DST (skip macanEx*, libafCustomParam_Cam1.bin, and overridden files)
  for entry in "$DST"/*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    case "$name" in
      *macanEx*|libafCustomParam_Cam1.bin) continue ;;
    esac
    [ -e "$SRC/$name" ] && continue
    if [ -d "$entry" ]; then
      mkdir -p "$STAGE/$name"
      chmod 0755 "$STAGE/$name"
      chcon "$CTX" "$STAGE/$name" 2>/dev/null
      mount --bind "$entry" "$STAGE/$name"
    elif [ -f "$entry" ]; then
      : > "$STAGE/$name"
      chmod 0644 "$STAGE/$name"
      chcon "$CTX" "$STAGE/$name" 2>/dev/null
      mount --bind "$entry" "$STAGE/$name"
    fi
  done

  # 2) Bind all PLR110 files from SRC
  for entry in "$SRC"/*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    if [ -d "$entry" ]; then
      mkdir -p "$STAGE/$name"
      chmod 0755 "$STAGE/$name"
      chcon "$CTX" "$STAGE/$name" 2>/dev/null
      mount --bind "$entry" "$STAGE/$name"
    elif [ -f "$entry" ]; then
      : > "$STAGE/$name"
      chmod 0644 "$STAGE/$name"
      chcon "$CTX" "$STAGE/$name" 2>/dev/null
      mount --bind "$entry" "$STAGE/$name"
    fi
  done

  mount -o remount,ro "$STAGE" 2>/dev/null
  mount --rbind "$STAGE" "$DST"
  umount -l "$STAGE" 2>/dev/null
  rmdir "$STAGE" 2>/dev/null
}

# 1. Magic-mount /odm/lib64/camera (replaces macanEx* + tuning/AWB, keeps components/ + canoe default)
magic_mount_dir "$MODDIR/odm/lib64/camera" "/odm/lib64/camera" "u:object_r:vendor_file:s0" "lib"

# 2. Magic-mount /odm/etc/camera/config (replaces macanEx* + camera configs, keeps unchanged configs)
magic_mount_dir "$MODDIR/odm/etc/camera/config" "/odm/etc/camera/config" "u:object_r:vendor_configs_file:s0" "cfg"

# 3. Direct bind-mount /odm/etc/camera/dng (all 10 files are PLR110 DNG matrices/curves)
if [ -d "$MODDIR/odm/etc/camera/dng" ] && [ -d "/odm/etc/camera/dng" ]; then
  chmod 0755 "$MODDIR/odm/etc/camera/dng"
  chmod 0644 "$MODDIR/odm/etc/camera/dng"/*
  chcon -R u:object_r:vendor_configs_file:s0 "$MODDIR/odm/etc/camera/dng" 2>/dev/null
  mount --bind "$MODDIR/odm/etc/camera/dng" "/odm/etc/camera/dng"
fi

# 4. Direct 1-to-1 bind-mount for the remaining differing files in /odm/etc/camera
ETC_FILES="
CameraHWConfiguration.config
camera_engmode.xml
eis_camera.vcfg
fwk_config.json
oplus_eis_camera.vcfg
settings_fdc.txt
settings_fdc_lite.txt
vainr_cfg.json
Owl_Algo_model/Owl_Algo_F_FHD.bin
Owl_Algo_model/Owl_Algo_F_UHD.bin
facerestore/InitParams.json
facerestore/fr_models/F_SE_A.bin
facerestore/fr_models/F_SE_B.bin
facerestore/fr_models/F_SL_A.bin
facerestore/fr_models/F_SL_B.bin
"

for rel in $ETC_FILES; do
  SRC="$MODDIR/odm/etc/camera/$rel"
  DST="/odm/etc/camera/$rel"
  if [ -f "$SRC" ] && [ -f "$DST" ]; then
    chmod 0644 "$SRC"
    chcon u:object_r:vendor_configs_file:s0 "$SRC" 2>/dev/null
    mount --bind "$SRC" "$DST"
  fi
done
