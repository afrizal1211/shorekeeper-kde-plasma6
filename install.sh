#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/shorekeeper-backup-$(date +%Y%m%d-%H%M%S)"

echo "Backing up existing configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"
cp -a ~/.config/plasma* ~/.config/kwinrc ~/.config/kwinrulesrc ~/.config/kdeglobals \
  ~/.config/gtk-3.0 ~/.config/gtk-4.0 ~/.config/ghostty ~/.local/share/plasma \
  ~/.local/share/aurorae "$BACKUP_DIR/" 2>/dev/null || true

echo "Stopping plasmashell cleanly..."
systemctl --user stop plasma-plasmashell 2>/dev/null || true
pkill -x plasmashell 2>/dev/null || true
sleep 1

echo "Installing Shorekeeper themes, plasmoids, and wallpaper..."
mkdir -p ~/.local/share/{plasma/desktoptheme,plasma/plasmoids,aurorae/themes,color-schemes,konsole}
mkdir -p ~/.config/{ghostty,gtk-3.0,gtk-4.0}

cp -a "$REPO_DIR/local/share/plasma/desktoptheme/Shorekeeper-Glass" ~/.local/share/plasma/desktoptheme/
cp -a "$REPO_DIR/local/share/plasma/plasmoids/"* ~/.local/share/plasma/plasmoids/
cp -a "$REPO_DIR/local/share/aurorae/themes/Shorekeeper-Glass" ~/.local/share/aurorae/themes/
cp -a "$REPO_DIR/local/share/color-schemes/Shorekeeper.colors" ~/.local/share/color-schemes/
cp -a "$REPO_DIR/local/share/konsole/"* ~/.local/share/konsole/

cp -a "$REPO_DIR/wallpaper/shorekeeper_mirrored.png" ~/.config/shorekeeper_mirrored.png
cp -a "$REPO_DIR/config/ghostty/config" ~/.config/ghostty/config
cp -a "$REPO_DIR/config/gtk-3.0/"* ~/.config/gtk-3.0/
cp -a "$REPO_DIR/config/gtk-4.0/"* ~/.config/gtk-4.0/
cp -a "$REPO_DIR/config/breezerc" ~/.config/breezerc
cp -a "$REPO_DIR/config/plasmarc" ~/.config/plasmarc
cp -a "$REPO_DIR/config/plasmanotifyrc" ~/.config/plasmanotifyrc
cp -a "$REPO_DIR/config/kwinrulesrc" ~/.config/kwinrulesrc

echo "Applying color scheme and Aurorae theme..."
plasma-apply-colorscheme Shorekeeper || true
/usr/lib/plasma-apply-aurorae __aurorae__svg__Shorekeeper-Glass || true

echo "Clearing Plasma/KSvg caches and restarting Plasma..."
rm -rf ~/.cache/plasma* ~/.cache/ksvg* ~/.cache/kwin*
qdbus6 org.kde.KWin /KWin reconfigure || true
systemctl --user start plasma-plasmashell

echo "Done! Optional: copy config/firefox/{user.js,chrome} into your Firefox profile and restart Firefox."
