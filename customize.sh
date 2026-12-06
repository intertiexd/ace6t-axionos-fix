#!/system/bin/sh

ui_print "*********************************************"
ui_print " OnePlus Ace 6T (PLR110) 0.6x Ultrawide Fix "
ui_print "*********************************************"

mkdir -p "$MODPATH/files"

SAT_SRC="/odm/etc/camera/mvg_sat_config.json"
HW_SRC="/odm/etc/camera/CameraHWConfiguration.config"

if [ ! -f "$SAT_SRC" ] || [ ! -f "$HW_SRC" ]; then
  abort "! Required /odm/etc/camera config files not found. Is this a macan/PLR110 ROM with OplusCamera?"
fi

ui_print "- Patching mvg_sat_config.json (disabling broken MVG SAT warp/alignment)..."
cp "$SAT_SRC" "$MODPATH/files/mvg_sat_config.json"
sed -i \
  -e 's/"warp_mode": 1/"warp_mode": 0/g' \
  -e 's/"align_strength_preview": \[[^]]*\]/"align_strength_preview": [0.0, 0.0, 0.0]/g' \
  -e 's/"align_strength_video": \[[^]]*\]/"align_strength_video": [0.0, 0.0, 0.0]/g' \
  -e 's/"align_strength_fallback": \[[^]]*\]/"align_strength_fallback": [0.0, 0.0, 0.0]/g' \
  "$MODPATH/files/mvg_sat_config.json"

ui_print "- Patching CameraHWConfiguration.config (OplusSATFusionOfflineReprocess -> OplusSATOfflineReprocess)..."
cp "$HW_SRC" "$MODPATH/files/CameraHWConfiguration.config"
sed -i \
  's/OplusSATFusionOfflineReprocess/OplusSATOfflineReprocess/g' \
  "$MODPATH/files/CameraHWConfiguration.config"

chmod 0644 "$MODPATH/files/mvg_sat_config.json" "$MODPATH/files/CameraHWConfiguration.config"
chmod 0755 "$MODPATH/post-fs-data.sh"

ui_print "- Done! Reboot to apply."
