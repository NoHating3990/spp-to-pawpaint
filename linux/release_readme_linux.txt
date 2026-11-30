Substance Painter (.spp) -> PawPaint importer, for Linux
========================================================

EARLY RELEASE - STILL BEING WORKED ON
  The picture in PawPaint matches Substance very closely, because every material gets
  an exact copy of Substance's result. The editable layers underneath are rebuilt, and
  not every layer comes out 100% perfect. report.txt lists what couldn't be converted
  exactly. Keep your original .spp.

INSTALL (once, no root needed)
  Open a terminal in this folder and run:
      ./install.sh
  (Or in your file manager: right-click install.sh > Run in Konsole / Run as a Program.)
  It puts SppToPawPaint on your desktop and in the application menu, makes .spp files
  open with it, adds "Convert to PawPaint" to the right-click menu, and installs the
  PawPaint plugin (PawPaint is found through Steam).

USE (no Substance needed)
  1. Drag your .spp file onto the SppToPawPaint icon on your desktop.
     Or: double-click the .spp, or right-click it > Convert to PawPaint
     (in GNOME Files: right-click > Scripts > Convert to PawPaint).
     A window shows the progress. The result is a folder named
     "<project> (PawPaint import)" next to the .spp.
  2. Open PawPaint (restart it if it was already open, the first time only).
     Plugins > Substance Importer: your conversion is already filled in. Click Import.
  3. When it says Done: File > Save As.

  In a terminal: spptopawpaint project.spp       (window)
                 spptopawpaint project.spp --cli (stays in the terminal; --help for options)

  If your desktop shows the launcher as an untrusted file the first time, right-click it
  and choose "Allow Launching" (GNOME) or confirm the prompt (KDE).

AFTER UPDATING TO A NEW VERSION
  Run ./install.sh from the new version, then convert the .spp again and import again.

UNINSTALL
  ~/.local/share/SppToPawPaint/uninstall.sh

MANUAL PLUGIN INSTALL (only if the automatic one can't find PawPaint)
  Steam > right-click PawPaint > Manage > Browse local files, then copy both files from
  "PawPaint scripts" into PawPaint's "scripts" folder. If scripts/autoload.lua already
  exists, add our dofile line to it instead of replacing it.
  Or: spptopawpaint --install-plugin --pawpaint-dir /path/to/PawPaint

DISCLAIMER
  Unofficial community tool. Not made, endorsed or supported by PawWorks (PawPaint) or
  Adobe. Only convert projects you own or have the right to use. Keep your original .spp,
  which this tool only reads and never changes. Provided "as is", without warranty.
  Substance and Substance 3D Painter are trademarks of Adobe.
