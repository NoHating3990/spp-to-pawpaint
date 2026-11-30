#!/bin/sh
# Installs SppToPawPaint for the current user (no root needed) so it works
# like the Windows exe: drop a .spp on it and it converts.
#
#   ./install.sh            install / update
#   ./install.sh --no-desktop-icon   skip the launcher on the desktop
#
# What it sets up:
#   - the converter in ~/.local/share/SppToPawPaint/
#   - "SppToPawPaint" in the application menu, which .spp files open with
#   - a launcher on the desktop you can drag .spp files onto
#   - "Convert to PawPaint" in the right-click menu of Dolphin (KDE) and
#     Nautilus/Files (GNOME); Thunar, Nemo and Caja list it under "Open With"
#   - the `spptopawpaint` command in ~/.local/bin
#   - the PawPaint plugin, if PawPaint is found through Steam
set -eu

here=$(cd "$(dirname "$0")" && pwd)
desktop_icon=1
for a in "$@"; do
    case "$a" in
        --no-desktop-icon) desktop_icon=0 ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *) echo "Unknown option: $a" >&2; exit 2 ;;
    esac
done

bin_src="$here/SppToPawPaint"
if [ ! -f "$bin_src" ]; then
    echo "SppToPawPaint was not found next to install.sh ($here)." >&2
    echo "Download the Linux release (SppToPawPaint-*-linux-x86_64.tar.gz) and run install.sh from inside it." >&2
    exit 1
fi

data="${XDG_DATA_HOME:-$HOME/.local/share}"
app="$data/SppToPawPaint"
bindir="$HOME/.local/bin"
apps="$data/applications"
mkdir -p "$app" "$bindir" "$apps" "$data/mime/packages" "$data/icons/hicolor/scalable/apps"

# the converter itself
install -m 755 "$bin_src" "$app/SppToPawPaint"
[ -f "$here/uninstall.sh" ] && install -m 755 "$here/uninstall.sh" "$app/uninstall.sh"
[ -f "$here/spptopawpaint.svg" ] && install -m 644 "$here/spptopawpaint.svg" "$data/icons/hicolor/scalable/apps/spptopawpaint.svg"
ln -sf "$app/SppToPawPaint" "$bindir/spptopawpaint"
exe="$app/SppToPawPaint"

# .spp files get their own type, so file managers can offer this app for them
cat > "$data/mime/packages/spptopawpaint.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-substance-painter-project">
    <comment>Substance 3D Painter project</comment>
    <glob pattern="*.spp"/>
    <glob pattern="*.SPP"/>
  </mime-type>
</mime-info>
EOF

# The application entry. %f starts one window per dropped file, exactly like
# dropping a file onto the exe on Windows.
launcher="$apps/spptopawpaint.desktop"
cat > "$launcher" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=SppToPawPaint
GenericName=Substance to PawPaint converter
Comment=Convert a Substance 3D Painter project (.spp) for PawPaint. Drop a .spp file here.
Exec="$exe" %f
TryExec=$exe
Icon=spptopawpaint
Terminal=false
Categories=Graphics;3DGraphics;
MimeType=application/x-substance-painter-project;
Keywords=Substance;Painter;spp;PawPaint;convert;
StartupNotify=true
EOF
chmod 755 "$launcher"

# Dolphin (KDE Plasma 5 and 6) right-click menu
for d in "$data/kio/servicemenus" "$data/kservices5/ServiceMenus"; do
    mkdir -p "$d"
    cat > "$d/spptopawpaint.desktop" <<EOF
[Desktop Entry]
Type=Service
ServiceTypes=KonqPopupMenu/Plugin
MimeType=application/x-substance-painter-project;
X-KDE-ServiceTypes=KonqPopupMenu/Plugin
Actions=convert;

[Desktop Action convert]
Name=Convert to PawPaint
Icon=spptopawpaint
Exec="$exe" %f
EOF
    chmod 755 "$d/spptopawpaint.desktop"  # Plasma 6 only runs executable service menus
done

# Nautilus / GNOME Files right-click > Scripts
nscripts="$data/nautilus/scripts"
mkdir -p "$nscripts"
cat > "$nscripts/Convert to PawPaint" <<EOF
#!/bin/sh
# Converts every selected .spp, one window each.
printf '%s\n' "\$NAUTILUS_SCRIPT_SELECTED_FILE_PATHS" | while IFS= read -r f; do
    case "\$f" in *.spp|*.SPP) "$exe" "\$f" & ;; esac
done
wait
EOF
chmod 755 "$nscripts/Convert to PawPaint"

# a launcher on the desktop to drag .spp files onto
if [ "$desktop_icon" = 1 ]; then
    deskdir=$(xdg-user-dir DESKTOP 2>/dev/null || true)
    [ -n "$deskdir" ] || deskdir="$HOME/Desktop"
    if [ -d "$deskdir" ] && [ "$deskdir" != "$HOME" ]; then
        cp "$launcher" "$deskdir/SppToPawPaint.desktop"
        chmod 755 "$deskdir/SppToPawPaint.desktop"
        # GNOME's desktop icons only run launchers marked as trusted
        gio set "$deskdir/SppToPawPaint.desktop" metadata::trusted true 2>/dev/null || true
    fi
fi

# refresh the menus and file types
command -v update-mime-database >/dev/null 2>&1 && update-mime-database "$data/mime" >/dev/null 2>&1 || true
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$apps" >/dev/null 2>&1 || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$data/icons/hicolor" >/dev/null 2>&1 || true
command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 >/dev/null 2>&1 || \
    { command -v kbuildsycoca5 >/dev/null 2>&1 && kbuildsycoca5 >/dev/null 2>&1; } || true

# open .spp files with the converter on double-click, unless something else already does
if command -v xdg-mime >/dev/null 2>&1; then
    cur=$(xdg-mime query default application/x-substance-painter-project 2>/dev/null || true)
    [ -n "$cur" ] || xdg-mime default spptopawpaint.desktop application/x-substance-painter-project 2>/dev/null || true
fi

# the PawPaint plugin (found through Steam; never overwrites your own autoload.lua)
echo "Installing the PawPaint plugin..."
"$exe" --install-plugin || echo "  (PawPaint was not found. Run 'spptopawpaint --install-plugin --pawpaint-dir FOLDER' later.)"

cat <<EOF

SppToPawPaint is installed.

Convert a .spp any of these ways:
  - drag it onto the SppToPawPaint icon on your desktop
  - double-click it (or right-click > Open With > SppToPawPaint)
  - right-click > Convert to PawPaint (Dolphin, or Scripts in GNOME Files)
  - start SppToPawPaint from the application menu and pick the file
  - in a terminal: spptopawpaint project.spp

Then open PawPaint (restart it once after this first install) and use
Plugins > Substance Importer.

To remove it again: $app/uninstall.sh
EOF
case ":$PATH:" in *":$bindir:"*) ;; *) echo "(Note: $bindir is not on your PATH, so the 'spptopawpaint' command needs its full path.)" ;; esac
