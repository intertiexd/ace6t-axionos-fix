#!/system/bin/sh


ui_print "**************************************************"
ui_print " OnePlus Ace 6T (PLR110) Full Camera Fix (v2.0.1) "
ui_print "**************************************************"


PRJ="$(getprop ro.boot.prjname)"
if [ "$PRJ" != "24855" ]; then
  abort "! Unsupported device (ro.boot.prjname=$PRJ). This module is strictly for OnePlus Ace 6T (PLR110 / 24855), NOT OnePlus 15R (24877)."
fi


if [ ! -d "$MODPATH/odm/lib64/camera" ] || [ ! -d "$MODPATH/odm/etc/camera" ]; then
  abort "! Missing PLR110 camera payload (odm/). Please flash the full release zip from GitHub Releases."
fi


# Clean up legacy v1.x ultrawide-only module to avoid mount conflicts
if [ -d "/data/adb/modules/ace6t_uw_fix" ]; then
  ui_print "- Upgrading from legacy ace6t_uw_fix (v1.x): scheduling removal..."
  touch "/data/adb/modules/ace6t_uw_fix/remove"
fi


ui_print "- Setting permissions on PLR110 camera payload..."
find "$MODPATH/odm" -type d -exec chmod 0755 {} +
find "$MODPATH/odm" -type f -exec chmod 0644 {} +
chmod 0755 "$MODPATH/post-fs-data.sh"


ui_print "- Installed! Fixes 1x shutter, 2x zoom, 0.6x ultrawide, and 16MP front cam."
ui_print "- Reboot to apply."

