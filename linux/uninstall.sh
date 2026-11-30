#!/bin/sh
# Removes what install.sh set up. The PawPaint plugin stays in PawPaint's
# scripts folder (delete spp_importer.lua there, and our line in autoload.lua,
# to remove it too). Converted folders are never touched.
set -u
data="${XDG_DATA_HOME:-$HOME/.local/share}"
deskdir=$(xdg-user-dir DESKTOP 2>/dev/null || true)
[ -n "$deskdir" ] || deskdir="$HOME/Desktop"

rm -f "$data/applications/spptopawpaint.desktop" \
      "$data/kio/servicemenus/spptopawpaint.desktop" \
      "$data/kservices5/ServiceMenus/spptopawpaint.desktop" \
      "$data/nautilus/scripts/Convert to PawPaint" \
      "$data/mime/packages/spptopawpaint.xml" \
      "$data/icons/hicolor/scalable/apps/spptopawpaint.svg" \
      "$deskdir/SppToPawPaint.desktop"
[ -L "$HOME/.local/bin/spptopawpaint" ] && rm -f "$HOME/.local/bin/spptopawpaint"
rm -rf "$data/SppToPawPaint"

command -v update-mime-database >/dev/null 2>&1 && update-mime-database "$data/mime" >/dev/null 2>&1 || true
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$data/applications" >/dev/null 2>&1 || true
command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1 || true
echo "SppToPawPaint was removed. (Its saved settings and the PawPaint plugin were left in place.)"
