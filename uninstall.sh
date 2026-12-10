#!/usr/bin/env bash
# ┌──────────────────────────────────────────────────────────────────────────┐
# │  ROAMSA uninstaller — puts everything back the way it was                 │
# └──────────────────────────────────────────────────────────────────────────┘
#   ./uninstall.sh            remove Roamsa, keep your Roamsa settings
#   ./uninstall.sh --purge    also delete ~/.config/roamsa and the Hyprland PPA
set -Eeuo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$REPO/build/versions.env"
PREFIX="$ROAMSA_PREFIX"
BACKUP="$PREFIX/backup"
PURGE=0; [[ "${1:-}" == "--purge" ]] && PURGE=1
Y=$'\e[1;38;2;247;194;27m'; D=$'\e[2m'; N=$'\e[0m'
say() { printf '%s■ ● ▲%s  %s\n' "$Y" "$N" "$*"; }
[[ $EUID -ne 0 ]] || { echo "Run as your normal user."; exit 1; }
sudo -v

say "Removing the login-screen session"
sudo rm -f /usr/share/wayland-sessions/roamsa.desktop /usr/local/bin/roamsa-session

if compgen -G "/usr/share/plymouth/themes/roamsa*" >/dev/null; then
  say "Restoring the original boot animation"
  prev="$(cat "$BACKUP/plymouth.default" 2>/dev/null || true)"
  for t in /usr/share/plymouth/themes/roamsa*; do
    sudo update-alternatives --quiet --remove default.plymouth "$t/$(basename "$t").plymouth" || true
  done
  if [[ -n "$prev" && -f "$prev" ]]; then
    sudo update-alternatives --quiet --set default.plymouth "$prev" || true
  else
    sudo update-alternatives --quiet --auto default.plymouth || true
  fi
  sudo rm -rf /usr/share/plymouth/themes/roamsa /usr/share/plymouth/themes/roamsa-overclock-*
  sudo update-initramfs -u >/dev/null
fi

if [[ -f "$BACKUP/grub.default" ]]; then
  say "Restoring the original boot menu settings"
  sudo cp "$BACKUP/grub.default" /etc/default/grub
  sudo rm -rf /boot/grub/themes/roamsa
  sudo update-grub >/dev/null 2>&1
fi

if [[ -f "$BACKUP/gdm-custom.conf" ]]; then
  say "Restoring the login screen settings"
  sudo cp "$BACKUP/gdm-custom.conf" /etc/gdm3/custom.conf
fi

say "Removing links and fonts"
for l in "$HOME/.config/quickshell/roamsa" "$HOME/.config/roamsa/hypr/hyprland.lua" "$HOME/.local/share/themes/Roamsa"; do
  [[ -L "$l" ]] && rm -f "$l"
done
rm -rf "$HOME/.local/share/themes/Roamsa-Overclock"
for f in "$REPO"/bin/*; do
  l="$HOME/.local/bin/$(basename "$f")"; [[ -L "$l" ]] && rm -f "$l"
done
for f in "$REPO"/share/applications/*.desktop; do
  l="$HOME/.local/share/applications/$(basename "$f")"; [[ -L "$l" ]] && rm -f "$l"
done
for f in "$REPO"/share/icons/hicolor/scalable/apps/*.svg; do
  l="$HOME/.local/share/icons/hicolor/scalable/apps/$(basename "$f")"; [[ -L "$l" ]] && rm -f "$l"
done
rm -rf "$HOME/.local/share/fonts/roamsa"; fc-cache -f "$HOME/.local/share/fonts" >/dev/null || true
sed -i '/# Roamsa colours (from Roamsa Studio)/d; /include roamsa-theme.conf/d' "$HOME/.config/kitty/kitty.conf" 2>/dev/null || true

say "Removing the engine in $PREFIX"
sudo rm -rf "$PREFIX"

if (( PURGE )); then
  say "Purging settings and the Hyprland PPA"
  rm -rf "$HOME/.config/roamsa" "$HOME/.config/kitty/roamsa-theme.conf"
  sudo apt-get remove -y hyprland xdg-desktop-portal-hyprland || true
  sudo add-apt-repository -y --remove "$HYPRLAND_PPA" || true
else
  printf '   %sKept ~/.config/roamsa (your Studio settings) and the Hyprland package.%s\n' "$D" "$N"
  printf '   %sRun ./uninstall.sh --purge to remove those too.%s\n' "$D" "$N"
fi
say "Done. Ubuntu is exactly as before."
