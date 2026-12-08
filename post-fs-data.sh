#!/system/bin/sh
MODDIR="${0%/*}"

# Safety guard: only activate on OnePlus Ace 6T (PLR110, prjname 24855)
PRJ="$(getprop ro.boot.prjname)"
[ "$PRJ" = "24855" ] || exit 0

# Simple, propagation-free Magic Mount for small directories:
#   1. Copy unchanged stock entries (excluding *macanEx*, libafCustomParam_Cam1.bin, and
#      files overridden by SRC) into a temporary directory under /dev.
#   2. Mount a fresh tmpfs directly on DST.
#   3. Move the preserved stock entries into DST.
#   4. Populate PLR110 files from SRC:
#      - MODE="copy": copy into tmpfs (for app-readable configs so KernelSU/ReSukiSU/Zygisk
#        try_umount of /data/adb/modules never leaves 0-byte stubs in com.oplus.camera).
#      - MODE="bind": bind-mount directly from MODDIR onto DST (zero RAM for large HAL blobs).
#   5. Apply exact SELinux contexts and remount DST read-only.
magic_mount_dir() {
  SRC="$1"
  DST="$2"
  CTX="$3"
  TAG="$4"
  MODE="$5"
  SIZE="$6"
  KEEP="/dev/.ace6t_keep_$TAG"

  [ -d "$SRC" ] && [ -d "$DST" ] || return 0

  find "$SRC" -type d -exec chmod 0755 {} +
  find "$SRC" -type f -exec chmod 0644 {} +
  chcon -R "$CTX" "$SRC" 2>/dev/null

  # 1) Save unchanged stock entries before covering DST with tmpfs
  rm -rf "$KEEP" 2>/dev/null
  mkdir -p "$KEEP"
  for entry in "$DST"/*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    case "$name" in
      *macanEx*|libafCustomParam_Cam1.bin) continue ;;
    esac
    [ -e "$SRC/$name" ] && continue
    cp -a "$entry" "$KEEP/$name"
  done

  # 2) Mount tmpfs directly on DST (no --rbind / --move / --make-private needed)
  if ! mount -t tmpfs -o "mode=0755,size=$SIZE" tmpfs "$DST"; then
    rm -rf "$KEEP" 2>/dev/null
    return 1
  fi

  # 3) Move preserved stock entries into DST
  for entry in "$KEEP"/*; do
    [ -e "$entry" ] || continue
    mv "$entry" "$DST/"
  done
  rm -rf "$KEEP" 2>/dev/null

  # 4) Populate PLR110 files from SRC directly on DST
  for entry in "$SRC"/*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    if [ -f "$entry" ]; then
      if [ "$MODE" = "copy" ]; then
        cp -f "$entry" "$DST/$name"
        chmod 0644 "$DST/$name"
      else
        : > "$DST/$name"
        chmod 0644 "$DST/$name"
        chcon "$CTX" "$DST/$name" 2>/dev/null
        mount --bind "$entry" "$DST/$name"
      fi
    fi
  done

  find "$DST" -type d -exec chmod 0755 {} +
  find "$DST" -type f -exec chmod 0644 {} +
  chcon -R "$CTX" "$DST" 2>/dev/null
  mount -o remount,ro "$DST" 2>/dev/null
}

# 1. /odm/lib64/camera (keeps ~4 MB components/ + default canoe in tmpfs; bind-mounts 137 MB HAL blobs)
magic_mount_dir "$MODDIR/odm/lib64/camera" "/odm/lib64/camera" "u:object_r:vendor_file:s0" "lib" "bind" "16M"

# 2. /odm/etc/camera/config (~680 KB app+HAL configs -> copied into tmpfs so OplusCamera always reads them)
magic_mount_dir "$MODDIR/odm/etc/camera/config" "/odm/etc/camera/config" "u:object_r:vendor_configs_file:s0" "cfg" "copy" "4M"

# 3. /odm/etc/camera/dng (~1.5 MB DNG matrices -> copied into tmpfs)
if [ -d "$MODDIR/odm/etc/camera/dng" ] && [ -d "/odm/etc/camera/dng" ]; then
  if mount -t tmpfs -o mode=0755,size=4M tmpfs "/odm/etc/camera/dng"; then
    cp -f "$MODDIR/odm/etc/camera/dng"/* "/odm/etc/camera/dng/"
    chmod 0644 "/odm/etc/camera/dng"/*
    chcon -R u:object_r:vendor_configs_file:s0 "/odm/etc/camera/dng" 2>/dev/null
    mount -o remount,ro "/odm/etc/camera/dng" 2>/dev/null
  fi
fi

# 4. Small app+HAL config files in /odm/etc/camera (~2.7 MB -> staged in tmpfs so try_umount never strips them)
SMALL_ETC_FILES="
CameraHWConfiguration.config
camera_engmode.xml
eis_camera.vcfg
fwk_config.json
oplus_eis_camera.vcfg
settings_fdc.txt
settings_fdc_lite.txt
vainr_cfg.json
"
ETC_TMP="/dev/.ace6t_cam_etc"
rm -rf "$ETC_TMP" 2>/dev/null
mkdir -p "$ETC_TMP"
if mount -t tmpfs -o mode=0755,size=8M tmpfs "$ETC_TMP"; then
  chcon u:object_r:vendor_configs_file:s0 "$ETC_TMP" 2>/dev/null
  for rel in $SMALL_ETC_FILES; do
    SRC="$MODDIR/odm/etc/camera/$rel"
    DST="/odm/etc/camera/$rel"
    if [ -f "$SRC" ] && [ -f "$DST" ]; then
      cp -f "$SRC" "$ETC_TMP/$rel"
      chmod 0644 "$ETC_TMP/$rel"
      chcon u:object_r:vendor_configs_file:s0 "$ETC_TMP/$rel" 2>/dev/null
      mount --bind "$ETC_TMP/$rel" "$DST"
    fi
  done
  mount -o remount,ro "$ETC_TMP" 2>/dev/null
fi

# 5. Large HAL-only model files (~35 MB -> direct bind-mount from MODDIR, 0 RAM)
LARGE_ETC_FILES="
Owl_Algo_model/Owl_Algo_F_FHD.bin
Owl_Algo_model/Owl_Algo_F_UHD.bin
facerestore/InitParams.json
facerestore/fr_models/F_SE_A.bin
facerestore/fr_models/F_SE_B.bin
facerestore/fr_models/F_SL_A.bin
facerestore/fr_models/F_SL_B.bin
"
for rel in $LARGE_ETC_FILES; do
  SRC="$MODDIR/odm/etc/camera/$rel"
  DST="/odm/etc/camera/$rel"
  if [ -f "$SRC" ] && [ -f "$DST" ]; then
    chmod 0644 "$SRC"
    chcon u:object_r:vendor_configs_file:s0 "$SRC" 2>/dev/null
    mount --bind "$SRC" "$DST"
  fi
done
