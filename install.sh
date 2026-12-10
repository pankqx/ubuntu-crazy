#!/usr/bin/env bash
# ┌──────────────────────────────────────────────────────────────────────────┐
# │  ROAMSA installer — Ubuntu 26.04 LTS (or 24.04)                            │
# │  designed & built by K S Pankaj                                          │
# └──────────────────────────────────────────────────────────────────────────┘
#
#   ./install.sh               everything (asks about boot changes)
#   ./install.sh --yes         say yes to the boot animation, no to the menu
#   ./install.sh --boot        also install the boot animation (no question)
#   ./install.sh --grub        also install the GRUB boot menu theme
#   ./install.sh --boot-style bauhaus|overclock   which boot animation (default: your skin)
#   ./install.sh --no-boot     skip all boot changes
#   ./install.sh --skip-engine only (re)link the desktop files — fast re-run
#
# Your normal Ubuntu session is never touched. Undo it all with ./uninstall.sh

set -Eeuo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$REPO/build/versions.env"
PREFIX="$ROAMSA_PREFIX"
BACKUP="$PREFIX/backup"
STAMP="$(date +%Y%m%d-%H%M%S)"

R=$'\e[1;38;2;229;50;45m'; Y=$'\e[1;38;2;247;194;27m'; B=$'\e[1;38;2;30;79;214m'
D=$'\e[2m'; BOLD=$'\e[1m'; N=$'\e[0m'
step() { printf '\n%s■%s %s●%s %s▲%s  %s\n' "$R" "$N" "$Y" "$N" "$B" "$N" "$*"; }
info() { printf '   %s%s%s\n' "$D" "$*" "$N"; }
warn() { printf '   %s! %s%s\n' "$Y" "$*" "$N"; }
die()  { printf '\n%s✖ %s%s\n' "$R" "$*" "$N" >&2; exit 1; }
trap 'die "Install stopped at line $LINENO. Nothing is half-broken: fix the error and run ./install.sh again."' ERR

ask() { # ask "question" default(y/n)
  local q=$1 def=$2 ans
  if [[ ! -t 0 ]]; then [[ $def == y ]]; return; fi
  read -r -p "   $q [$( [[ $def == y ]] && echo Y/n || echo y/N )] " ans || true
  ans=${ans:-$def}
  [[ ${ans,,} == y* ]]
}

DO_ENGINE=1; BOOT=ask; GRUBMENU=ask; BOOTSTYLE=auto
for a in "$@"; do
  case "$a" in
    --skip-engine) DO_ENGINE=0 ;;
    --yes)     BOOT=yes; GRUBMENU=no ;;
    --boot)    BOOT=yes ;;
    --grub)    GRUBMENU=yes ;;
    --no-boot) BOOT=no; GRUBMENU=no ;;
    --boot-style=*) BOOTSTYLE="${a#*=}" ;;
    --boot-style) die "use --boot-style=bauhaus or --boot-style=overclock" ;;
    -h|--help) sed -n 2,15p "$0"; exit 0 ;;
    *) die "Unknown option $a (see --help)" ;;
  esac
done

[[ $EUID -ne 0 ]] || die "Run as your normal user (not sudo). It asks for your password when needed."

clear || true
cat <<EOF

   ${R}██████${N}  ${Y} ▄██▄ ${N}  ${B}  ▲   ${N}
   ${R}██████${N}  ${Y}██████${N}  ${B} ▲▲▲  ${N}
   ${R}██████${N}  ${Y} ▀██▀ ${N}  ${B}▲▲▲▲▲ ${N}    ${BOLD}ROAMSA${N} · Bauhaus Play desktop
                                 ${D}designed & built by K S Pankaj${N}

   This installs a new "Roamsa" session you can pick at the login screen.
   Your normal Ubuntu desktop stays exactly as it is.
EOF

# ── questions first, so the long part can run unattended ────────────────────
if [[ $BOOT == ask ]]; then
  echo
  ask "Install the Roamsa boot animation (the OVERCLOCK reactor, or Bauhaus shapes, while Ubuntu boots)?" y && BOOT=yes || BOOT=no
fi
if [[ $GRUBMENU == ask ]]; then
  ask "Show a Roamsa boot menu for 3 seconds at power-on? (Ubuntu normally hides it)" n && GRUBMENU=yes || GRUBMENU=no
fi
sudo -v

# ── 1. engine ───────────────────────────────────────────────────────────────
if (( DO_ENGINE )); then
  "$REPO/build/engine.sh"
fi
[[ -x "$PREFIX/bin/quickshell" ]] || die "Quickshell isn't installed in $PREFIX — run without --skip-engine."
[[ -e "$PREFIX/bin/qs" ]] || ln -sf quickshell "$PREFIX/bin/qs"
mkdir -p "$BACKUP"

# ── 2. fonts ────────────────────────────────────────────────────────────────
step "Fonts (Chakra Petch, Jost, JetBrains Mono, Bungee)"
mkdir -p "$HOME/.local/share/fonts/roamsa"
cp -f "$REPO"/assets/fonts/*.ttf "$HOME/.local/share/fonts/roamsa/"
fc-cache -f "$HOME/.local/share/fonts" >/dev/null
info "installed for your user"

# ── 3. the shell + configs (linked to this folder: git pull = instant update) ─
link() { # link SRC DEST — back up anything already there
  local src=$1 dest=$2
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" ]]; then rm -f "$dest"
  elif [[ -e "$dest" ]]; then mv "$dest" "$dest.before-roamsa-$STAMP"; warn "kept your old $(basename "$dest") as $(basename "$dest").before-roamsa-$STAMP"
  fi
  ln -s "$src" "$dest"
}

step "Desktop shell, Hyprland config, helpers"
link "$REPO/shell" "$HOME/.config/quickshell/roamsa"
mkdir -p "$HOME/.config/roamsa/hypr"
link "$REPO/config/hypr/hyprland.lua" "$HOME/.config/roamsa/hypr/hyprland.lua"
for f in "$REPO"/bin/*; do link "$f" "$HOME/.local/bin/$(basename "$f")"; done
link "$REPO/config/gtk/Roamsa" "$HOME/.local/share/themes/Roamsa"
# OVERCLOCK GTK theme: a real folder (Studio writes the neon into colors.css)
# whose static files point back into the repo
OC="$HOME/.local/share/themes/Roamsa-Overclock"
mkdir -p "$OC/gtk-3.0" "$OC/gtk-4.0"
for f in index.theme overclock-common.css gtk-3.0/gtk.css gtk-3.0/gtk-dark.css gtk-4.0/gtk.css gtk-4.0/gtk-dark.css; do
  link "$REPO/config/gtk/Roamsa-Overclock/$f" "$OC/$f"
done
for d in gtk-3.0 gtk-4.0; do
  [[ -f "$OC/$d/colors.css" ]] || cp "$REPO/config/gtk/Roamsa-Overclock/colors-ice.css" "$OC/$d/colors.css"
done
# app entries (Files, Pulse, Studio, Sentinel) and their icons, for any launcher
mkdir -p "$HOME/.local/share/applications" "$HOME/.local/share/icons/hicolor/scalable/apps"
for f in "$REPO"/share/applications/*.desktop; do link "$f" "$HOME/.local/share/applications/$(basename "$f")"; done
for f in "$REPO"/share/icons/hicolor/scalable/apps/*.svg; do link "$f" "$HOME/.local/share/icons/hicolor/scalable/apps/$(basename "$f")"; done
if command -v update-desktop-database >/dev/null; then update-desktop-database -q "$HOME/.local/share/applications" || true; fi
info "shell → ~/.config/quickshell/roamsa"
info "Hyprland → ~/.config/roamsa/hypr/hyprland.lua"

# kitty: use Roamsa's config if you don't have one, otherwise just add colours
mkdir -p "$HOME/.config/kitty"
if [[ ! -f "$HOME/.config/kitty/kitty.conf" ]]; then
  cp "$REPO/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
elif ! grep -q "roamsa-theme.conf" "$HOME/.config/kitty/kitty.conf"; then
  cp "$HOME/.config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf.before-roamsa-$STAMP"
  printf '\n# Roamsa colours (from Roamsa Studio)\ninclude roamsa-theme.conf\n' >> "$HOME/.config/kitty/kitty.conf"
fi
touch "$HOME/.config/kitty/roamsa-theme.conf"

# ── 4. the login-screen session ─────────────────────────────────────────────
step "Adding \"Roamsa\" to the login screen"
sudo install -m 755 "$REPO/session/roamsa-session" /usr/local/bin/roamsa-session
sudo install -m 644 "$REPO/session/roamsa.desktop" /usr/share/wayland-sessions/roamsa.desktop
info "pick it from the gear ⚙ on the login screen"

# GDM hides Wayland sessions (like Roamsa) when Wayland is switched off, which
# some NVIDIA setups do. Offer to switch it back on.
if sudo grep -qsE '^\s*WaylandEnable\s*=\s*false' /etc/gdm3/custom.conf; then
  warn "The login screen has Wayland turned off, so Roamsa wouldn't appear there."
  if ask "Turn Wayland back on in /etc/gdm3/custom.conf (a backup is kept)?" y; then
    sudo cp /etc/gdm3/custom.conf "$BACKUP/gdm-custom.conf"
    sudo sed -i -E 's/^\s*WaylandEnable\s*=\s*false/#WaylandEnable=false  # turned off by Roamsa installer/' /etc/gdm3/custom.conf
    info "done — takes effect after a reboot"
  fi
fi
if [[ -e /lib/udev/rules.d/61-gdm.rules ]] && grep -q "nvidia" /proc/modules 2>/dev/null \
   && ! grep -qs "Y" /sys/module/nvidia_drm/parameters/modeset; then
  warn "NVIDIA kernel mode-setting is off, so the login screen may hide Wayland sessions."
  warn "Fix: add nvidia-drm.modeset=1 to GRUB_CMDLINE_LINUX_DEFAULT in /etc/default/grub, run sudo update-grub, reboot."
fi

# ── 5. boot animation ───────────────────────────────────────────────────────
if [[ $BOOT == yes ]]; then
  step "Boot animation (Plymouth)"
  sudo apt-get install -y -qq plymouth-label >/dev/null   # draws the disk-password prompt text
  if [[ ! -f "$BACKUP/plymouth.default" ]]; then
    readlink -f /etc/alternatives/default.plymouth 2>/dev/null > "$BACKUP/plymouth.default" || true
  fi
  # which one: the skin you use (OVERCLOCK unless settings say Bauhaus), in your neon
  SETTINGS="$HOME/.config/roamsa/settings.json"
  if [[ $BOOTSTYLE == auto ]]; then
    if grep -qs '"skin": *"bauhaus"' "$SETTINGS"; then BOOTSTYLE=bauhaus; else BOOTSTYLE=overclock; fi
  fi
  if [[ $BOOTSTYLE == overclock ]]; then
    NEON=$(grep -oE '"neon": *"(ice|toxic|crimson)"' "$SETTINGS" 2>/dev/null | grep -oE 'ice|toxic|crimson' || true)
    THEME="roamsa-overclock-${NEON:-ice}"
  else
    THEME="roamsa"
  fi
  sudo rm -rf /usr/share/plymouth/themes/roamsa /usr/share/plymouth/themes/roamsa-overclock-*
  sudo cp -r "$REPO/boot/plymouth/$THEME" "/usr/share/plymouth/themes/$THEME"
  sudo update-alternatives --quiet --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
       "/usr/share/plymouth/themes/$THEME/$THEME.plymouth" 100
  sudo update-alternatives --quiet --set default.plymouth "/usr/share/plymouth/themes/$THEME/$THEME.plymouth"
  info "boot screen: $THEME"
  info "rebuilding the boot image (about a minute)…"
  sudo update-initramfs -u >/dev/null
  grep -q "splash" /proc/cmdline || warn "your kernel line has no 'splash', so the animation won't show. Add it in /etc/default/grub."
fi

# ── 6. GRUB menu ────────────────────────────────────────────────────────────
if [[ $GRUBMENU == yes ]]; then
  step "Boot menu theme (GRUB)"
  [[ -f "$BACKUP/grub.default" ]] || sudo cp /etc/default/grub "$BACKUP/grub.default"
  T=/boot/grub/themes/roamsa
  sudo rm -rf "$T"
  sudo mkdir -p "$T"
  SETTINGS="$HOME/.config/roamsa/settings.json"
  if grep -qs '"skin": *"bauhaus"' "$SETTINGS"; then
    sudo cp "$REPO"/boot/grub/roamsa/* "$T/"
    for s in 18 22 24; do
      sudo grub-mkfont -s "$s" -n "Jost Regular $s" -o "$T/jost-$s.pf2" "$REPO/assets/fonts/Jost-Variable.ttf"
    done
    sudo grub-mkfont -s 56 -n "Bungee Regular 56" -o "$T/bungee-56.pf2" "$REPO/assets/fonts/Bungee-Regular.ttf"
  else
    NEON=$(grep -oE '"neon": *"(ice|toxic|crimson)"' "$SETTINGS" 2>/dev/null | grep -oE 'ice|toxic|crimson' || true)
    sudo cp "$REPO/boot/grub/roamsa-overclock-${NEON:-ice}"/* "$T/"
    F="$REPO/assets/fonts"
    sudo grub-mkfont -s 24 -n "Chakra Petch Regular 24" -o "$T/chakra-24.pf2" "$F/ChakraPetch-Regular.ttf"
    sudo grub-mkfont -s 24 -n "Chakra Petch Bold 24" -o "$T/chakra-bold-24.pf2" "$F/ChakraPetch-Bold.ttf"
    sudo grub-mkfont -s 56 -n "Chakra Petch Bold 56" -o "$T/chakra-bold-56.pf2" "$F/ChakraPetch-Bold.ttf"
    for s in 18 22; do
      sudo grub-mkfont -s "$s" -n "JetBrains Mono Regular $s" -o "$T/mono-$s.pf2" "$F/JetBrainsMono-Variable.ttf"
    done
  fi
  setkey() { # setkey KEY VALUE in /etc/default/grub
    if sudo grep -q "^$1=" /etc/default/grub; then
      sudo sed -i "s|^$1=.*|$1=$2|" /etc/default/grub
    else
      echo "$1=$2" | sudo tee -a /etc/default/grub >/dev/null
    fi
  }
  setkey GRUB_THEME "\"$T/theme.txt\""
  setkey GRUB_TIMEOUT_STYLE menu
  setkey GRUB_TIMEOUT 3
  setkey GRUB_GFXMODE "1920x1080,auto"
  sudo update-grub >/dev/null 2>&1
  info "original settings saved in $BACKUP/grub.default"
fi

# ── done ────────────────────────────────────────────────────────────────────
cat <<EOF

${Y}■ ● ▲  Roamsa is installed.${N}

   1. Log out (or reboot).
   2. On the login screen, click your name, then the gear ⚙ bottom-right.
   3. Choose ${BOLD}Roamsa${N}, type your password. Welcome home, Pankaj.

   Handy keys inside Roamsa
     tap Super ............ apps          Super+A ........ control centre
     Ctrl+Shift+Esc ....... Pulse         Super+I ........ Studio (customise)
     Super+Enter .......... terminal      Super+Q ........ close window
     Super+L .............. lock          Super+W ........ shuffle wallpaper art

   Something off?  Pick "Ubuntu" at the login screen to get back, then send
   me ~/.local/share/hyprland/hyprland.log (or run: qs -c roamsa log).
EOF
