#!/bin/sh
# Build the Linux SppToPawPaint binary and its release tarball.
#   ./build_linux.sh
# Needs: Python 3.10+ with Tk (python3-tk / python3-tkinter) and
#   pip install -r converter/requirements.txt pyinstaller
# Build on an old distribution (e.g. Ubuntu 22.04) so the binary runs on newer ones;
# .github/workflows/build-linux.yml does that.
set -eu
root=$(cd "$(dirname "$0")" && pwd)
py=${PYTHON:-python3}
version=$(sed -n 's/^__version__ = "\(.*\)"/\1/p' "$root/converter/spp2pawpaint/__init__.py")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

"$py" -c "import tkinter" || { echo "Python has no Tk; install python3-tk (Debian/Ubuntu) or python3-tkinter (Fedora)." >&2; exit 1; }

cd "$root/converter"
"$py" -m PyInstaller --noconfirm --onefile --console --name SppToPawPaint \
    --distpath dist --workpath "$work" --specpath "$work" \
    --collect-submodules h5py \
    --collect-all moderngl --collect-all glcontext --collect-submodules numexpr \
    --hidden-import tkinter --hidden-import tkinter.ttk --hidden-import tkinter.filedialog --hidden-import tkinter.messagebox \
    --add-data "$root/plugin/scripts:plugin_scripts" \
    --exclude-module matplotlib --exclude-module scipy --exclude-module pandas \
    --exclude-module zstandard --exclude-module xxhash --exclude-module pytest --exclude-module lupa \
    SppToPawPaint.py

name="SppToPawPaint-$version-linux-x86_64"
rel="$root/release/$name"
rm -rf "$rel"
mkdir -p "$rel/PawPaint scripts" "$rel/Substance plugin (optional)"
install -m 755 "$root/converter/dist/SppToPawPaint" "$rel/"
install -m 755 "$root/linux/install.sh" "$root/linux/uninstall.sh" "$rel/"
cp "$root/linux/spptopawpaint.svg" "$rel/"
cp "$root/plugin/scripts/spp_importer.lua" "$root/plugin/scripts/autoload.lua" "$rel/PawPaint scripts/"
cp "$root/substance_plugin/pawpaint_exporter.py" "$root/substance_plugin/README.md" "$rel/Substance plugin (optional)/"
cp "$root/linux/release_readme_linux.txt" "$rel/READ ME FIRST.txt"
cp "$root/LICENSE" "$root/THIRD_PARTY_NOTICES.txt" "$rel/"

cd "$root/release"
tar -czf "$name.tar.gz" "$name"
sha256sum "$name.tar.gz" > "$name.tar.gz.sha256"
echo "Built $root/release/$name.tar.gz"
