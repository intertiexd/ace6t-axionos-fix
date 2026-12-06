#!/system/bin/sh
MODDIR=${0%/*}

for f in mvg_sat_config.json CameraHWConfiguration.config; do
  SRC="$MODDIR/files/$f"
  DST="/odm/etc/camera/$f"
  if [ -f "$SRC" ] && [ -f "$DST" ]; then
    chmod 0644 "$SRC"
    chcon u:object_r:vendor_configs_file:s0 "$SRC" 2>/dev/null
    mount --bind "$SRC" "$DST"
  fi
done
