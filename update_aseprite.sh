#!/usr/bin/env bash

set -euo pipefail

DOWNLOAD_DIR="$HOME/downloads"

echo "==> Looking for Aseprite AppImage in $DOWNLOAD_DIR"

# find the (most recently modified) Aseprite AppImage in downloads
NEW_APPIMAGE=$(find "$DOWNLOAD_DIR" -maxdepth 1 -iname "Aseprite*.AppImage" -printf '%T@ %p\n' \
  | sort -rn | head -n1 | cut -d' ' -f2- || true)

if [[ -z "${NEW_APPIMAGE:-}" ]]; then
  echo "No Aseprite AppImage found in $DOWNLOAD_DIR. Nothing to do."
  exit 1
fi

echo "==> Found: $NEW_APPIMAGE"
chmod +x "$NEW_APPIMAGE"

# locate the existing Aseprite .desktop file (rofi reads these)
DESKTOP_FILE=$(grep -ril --include="*.desktop" -m1 "aseprite" \
  "$HOME/.local/share/applications" /usr/share/applications 2>/dev/null | head -n1 || true)

if [[ -z "${DESKTOP_FILE:-}" ]]; then
  echo "ERROR: Could not find an existing aseprite .desktop file to update."
  echo "Searched: ~/.local/share/applications and /usr/share/applications"
  exit 1
fi

echo "==> Using desktop entry: $DESKTOP_FILE"

# extract the Exec= path (strip any trailing %U/%F args and quotes)
CURRENT_TARGET=$(grep -m1 '^Exec=' "$DESKTOP_FILE" | sed -E 's/^Exec=//; s/ %[a-zA-Z]//g' | tr -d '"')

if [[ -z "$CURRENT_TARGET" || ! -e "$CURRENT_TARGET" ]]; then
  echo "ERROR: Exec target '$CURRENT_TARGET' from desktop file not found on disk."
  exit 1
fi

echo "==> Current Aseprite binary: $CURRENT_TARGET"

if [[ -L "$CURRENT_TARGET" ]]; then
  # exec points to a symlink -> install new AppImage next to the old real file,
  # repoint the symlink, then remove the old real file.
  OLD_REAL=$(readlink -f "$CURRENT_TARGET")
  INSTALL_DIR=$(dirname "$OLD_REAL")
  DEST="$INSTALL_DIR/$(basename "$NEW_APPIMAGE")"

  mv "$NEW_APPIMAGE" "$DEST"
  ln -sf "$DEST" "$CURRENT_TARGET"

  if [[ "$OLD_REAL" != "$DEST" && -e "$OLD_REAL" ]]; then
    rm -f "$OLD_REAL"
  fi

  echo "==> Symlink $CURRENT_TARGET now points to $DEST"
else
  # exec points directly at the AppImage file -> just overwrite it in place
  # so the desktop file's Exec path stays valid.
  mv "$NEW_APPIMAGE" "$CURRENT_TARGET"
  chmod +x "$CURRENT_TARGET"
  echo "==> Replaced $CURRENT_TARGET with new version"
fi

echo "==> Done. Aseprite updated successfully."

# consume any other leftover Aseprite AppImages still sitting in downloads
# (e.g. from an older manual download that never got processed)
LEFTOVERS=$(find "$DOWNLOAD_DIR" -maxdepth 1 -iname "Aseprite*.AppImage" 2>/dev/null || true)
if [[ -n "$LEFTOVERS" ]]; then
  echo "==> Cleaning up leftover AppImages in $DOWNLOAD_DIR:"
  echo "$LEFTOVERS" | while read -r f; do
    echo "    removing $f"
    rm -f "$f"
  done
fi
