#!/usr/bin/env bash
# ┌──────────────────────────────────────────────────────────────────────────┐
# │  ROAMSA · engine.sh                                                        │
# │  Puts the engine under Roamsa:                                             │
# │    1. Hyprland 0.57 (window manager + animations) from ppa:cppiber/hyprland │
# │    2. Qt 6.10:  Ubuntu 26.04 → the system's own Qt 6.10 (apt)               │
# │                 Ubuntu 24.04 → official Qt 6.10 kept in /opt/roamsa/qt      │
# │    3. Quickshell (draws every Roamsa panel), compiled into /opt/roamsa      │
# │  Your normal Ubuntu session is left alone.                                 │
# │                                                    designed by K S Pankaj │
# └──────────────────────────────────────────────────────────────────────────┘
#
#   ./build/engine.sh            install / resume
#   ./build/engine.sh --no-apt   skip apt (for re-runs)
#   JOBS=4 ./build/engine.sh     limit compile jobs
#   ROAMSA_QT=private ./build/engine.sh   use the private Qt even on 26.04
#
# Finished steps leave a marker in /opt/roamsa/.built, so re-running after an
# error picks up where it stopped. Quickshell uses Qt's private API, so it is
# tied to the exact Qt it was built with: when apt updates the system Qt,
# run this again and it rebuilds Quickshell (roamsa-doctor tells you).

set -Eeuo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=versions.env
source "$HERE/versions.env"

PREFIX="$ROAMSA_PREFIX"
WORK="${ROAMSA_WORK:-$HOME/.cache/roamsa-build}"
JOBS="${JOBS:-$(nproc)}"
LOGDIR="$WORK/logs"
DO_APT=1
for arg in "$@"; do
  case "$arg" in
    --no-apt) DO_APT=0 ;;
    -h|--help) sed -n 2,17p "$0"; exit 0 ;;
  esac
done

R=$'\e[1;38;2;229;50;45m'; Y=$'\e[1;38;2;247;194;27m'; B=$'\e[1;38;2;30;79;214m'
D=$'\e[2m'; N=$'\e[0m'
step() { printf '\n%s■%s %s●%s %s▲%s  %s\n' "$R" "$N" "$Y" "$N" "$B" "$N" "$*"; }
info() { printf '   %s%s%s\n' "$D" "$*" "$N"; }
die()  { printf '\n%s✖ %s%s\n' "$R" "$*" "$N" >&2; exit 1; }
trap 'die "Stopped at line $LINENO. Logs: $LOGDIR — send me the newest one."' ERR

. /etc/os-release
[[ $EUID -ne 0 ]] || die "Run as your normal user (not sudo). It asks for your password when needed."
# which Qt: the system one where it is new enough (26.04+), else a private copy
case "${ROAMSA_QT:-auto}" in
  system|private) QT_MODE="$ROAMSA_QT" ;;
  *) case "${VERSION_ID:-}" in
       24.04|22.04) QT_MODE=private ;;
       *)           QT_MODE=system ;;
     esac ;;
esac
info "${PRETTY_NAME:-Ubuntu} · Qt: $QT_MODE"
mkdir -p "$WORK/src" "$LOGDIR"

run_logged() { # LOGNAME CMD...
  local log="$LOGDIR/$1.log"; shift
  if ! "$@" >>"$log" 2>&1; then tail -n 30 "$log" >&2; return 1; fi
}
done_mark() { echo "$PREFIX/.built/$1"; }
is_done()   { [[ -f "$(done_mark "$1")" ]]; }
mark_done() { touch "$(done_mark "$1")"; }

# ── 1. Hyprland from the PPA + everything the desktop uses at runtime ───────
RUNTIME=(
  hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
  kitty wl-clipboard grim slurp brightnessctl playerctl libnotify-bin
  pipewire wireplumber pipewire-pulse upower power-profiles-daemon bluez
  network-manager polkitd python3 jq fonts-noto-color-emoji pipewire-bin
  qt6-wayland libjemalloc2 xdg-user-dirs papirus-icon-theme policykit-1-gnome
  libglib2.0-bin nautilus gnome-calculator pavucontrol grub-common fontconfig
)
BUILD=(
  build-essential cmake ninja-build pkg-config git meson python3-venv
  libcli11-dev libjemalloc-dev libpipewire-0.3-dev libpam0g-dev
  libpolkit-agent-1-dev libpolkit-gobject-1-dev libglib2.0-dev
  libdrm-dev libgbm-dev libvulkan-dev spirv-tools libwayland-dev
  libxkbcommon-x11-0 libxcb-cursor0 libfontconfig1-dev libfreetype-dev
  libgl-dev libegl-dev
)
if [[ "$QT_MODE" == system ]]; then
  # Ubuntu 26.04 ships Qt 6.10 with the private headers Quickshell needs
  BUILD+=(
    qt6-base-dev qt6-base-private-dev qt6-declarative-dev qt6-declarative-private-dev
    qt6-wayland-dev qt6-wayland-private-dev qt6-shadertools-dev qt6-svg-dev wayland-protocols
  )
  RUNTIME+=(
    qml6-module-qtquick qml6-module-qtqml qml6-module-qtqml-models qml6-module-qtqml-workerscript
    qml6-module-qtquick-shapes qml6-module-qtquick-effects qml6-module-qtquick-layouts
    qml6-module-qtquick-window qml6-module-qtquick-templates qml6-module-qtquick-controls
    qml6-module-qt-labs-folderlistmodel qt6-svg-plugins qt6-image-formats-plugins
  )
fi

if (( DO_APT )); then
  step "Adding the Hyprland package archive ($HYPRLAND_PPA)"
  sudo apt-get install -y -qq software-properties-common >/dev/null
  # always (re)add it: after a release upgrade (24.04 → 26.04) Ubuntu leaves
  # third-party archives switched off, and this switches it back on for the
  # new release
  sudo add-apt-repository -y "$HYPRLAND_PPA"
  sudo apt-get update -qq

  step "Installing Hyprland and desktop helpers"
  sudo apt-get install -y "${RUNTIME[@]}"

  step "Installing build tools for Quickshell"
  sudo apt-get install -y --no-install-recommends "${BUILD[@]}"
fi

HV="$(Hyprland --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1 || true)"
[[ -n "$HV" ]] || die "Hyprland did not install. Check the apt output above."
if [[ "$(printf '%s\n%s\n' "$HYPRLAND_MIN_VERSION" "$HV" | sort -V | head -n1)" != "$HYPRLAND_MIN_VERSION" ]]; then
  die "Hyprland $HV is older than $HYPRLAND_MIN_VERSION, which Roamsa's config needs."
fi
info "Hyprland $HV ✓"

# ── 2. private prefix + python toolbox ──────────────────────────────────────
step "Preparing $PREFIX"
if [[ ! -w "$PREFIX" ]]; then
  sudo mkdir -p "$PREFIX"
  sudo chown "$(id -u):$(id -g)" "$PREFIX"
fi
mkdir -p "$PREFIX"/{bin,lib,share,.built,tools}
if [[ ! -x "$PREFIX/tools/venv/bin/aqt" ]]; then
  python3 -m venv "$PREFIX/tools/venv"
  run_logged venv "$PREFIX/tools/venv/bin/pip" install -q --upgrade pip
  run_logged venv "$PREFIX/tools/venv/bin/pip" install -q aqtinstall
fi
export PATH="$PREFIX/bin:$PREFIX/tools/venv/bin:$PATH"
export PKG_CONFIG_PATH="$PREFIX/share/pkgconfig:$PREFIX/lib/pkgconfig:${PKG_CONFIG_PATH:-}"

# ── 3. newer wayland-protocols (just XML files, installed privately) ────────
sys_wp="$(pkg-config --modversion wayland-protocols 2>/dev/null || echo 0)"
if [[ "$(printf '%s\n%s\n' "$WAYLAND_PROTOCOLS_TAG" "$sys_wp" | sort -V | head -n1)" == "$WAYLAND_PROTOCOLS_TAG" ]]; then
  info "✓ wayland-protocols $sys_wp (system)"
elif ! is_done "wayland-protocols-$WAYLAND_PROTOCOLS_TAG"; then
  step "Building wayland-protocols $WAYLAND_PROTOCOLS_TAG"
  src="$WORK/src/wayland-protocols"
  rm -rf "$src"
  git clone -q --depth 1 --branch "$WAYLAND_PROTOCOLS_TAG" \
    https://gitlab.freedesktop.org/wayland/wayland-protocols.git "$src"
  run_logged wayland-protocols meson setup "$src/_build" "$src" --prefix="$PREFIX" -Dtests=false
  run_logged wayland-protocols ninja -C "$src/_build" install
  mark_done "wayland-protocols-$WAYLAND_PROTOCOLS_TAG"
else
  info "✓ wayland-protocols"
fi

# ── 4. Qt ───────────────────────────────────────────────────────────────────
if [[ "$QT_MODE" == system ]]; then
  QT_DIR=""
  QT_HAVE="$( (qtpaths6 --qt-version || /usr/lib/qt6/bin/qtpaths --qt-version) 2>/dev/null | head -n1 || true)"
  [[ -n "$QT_HAVE" ]] || die "System Qt 6 not found (qt6-base-dev). Try: ROAMSA_QT=private ./build/engine.sh"
  if [[ "$(printf '%s\n%s\n' 6.6 "$QT_HAVE" | sort -V | head -n1)" != 6.6 ]]; then
    die "System Qt $QT_HAVE is too old for Quickshell. Run: ROAMSA_QT=private ./build/engine.sh"
  fi
  info "✓ Qt $QT_HAVE (system)"
else
QT_DIR="$PREFIX/qt/$QT_VERSION/gcc_64"
QT_HAVE="$QT_VERSION"
if ! is_done "qt-$QT_VERSION"; then
  step "Downloading Qt $QT_VERSION (official build, ~1 GB — the slow bit)"
  run_logged qt aqt install-qt linux desktop "$QT_VERSION" linux_gcc_64 \
      -m qtshadertools qtmultimedia qtimageformats qt5compat \
      --outputdir "$PREFIX/qt"
  [[ -x "$QT_DIR/bin/qmake" ]] || die "Qt downloaded but $QT_DIR looks empty."
  mark_done "qt-$QT_VERSION"
else
  info "✓ Qt $QT_VERSION"
fi
fi

# ── 5. Quickshell (rebuilt whenever its Qt changes) ─────────────────────────
QS_MARK="quickshell-$QUICKSHELL_TAG-qt$QT_HAVE-$QT_MODE"
if ! is_done "$QS_MARK"; then
  step "Compiling Quickshell $QUICKSHELL_TAG against Qt $QT_HAVE"
  src="$WORK/src/quickshell"
  rm -rf "$src"
  git clone -q --depth 1 --branch "$QUICKSHELL_TAG" \
    https://github.com/quickshell-mirror/quickshell.git "$src"
  run_logged quickshell cmake -S "$src" -B "$src/_build" -G Ninja \
      -DCMAKE_BUILD_TYPE=RelWithDebInfo \
      -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_INSTALL_LIBDIR=lib \
      -DCMAKE_PREFIX_PATH="${QT_DIR:+$QT_DIR;}$PREFIX" \
      -DCMAKE_INSTALL_RPATH="${QT_DIR:+$QT_DIR/lib;}$PREFIX/lib" \
      -DINSTALL_QML_PREFIX=lib/qt6/qml \
      -DDISTRIBUTOR="Roamsa (github.com/pankqx/ubuntu-crazy)" \
      -DCRASH_HANDLER=OFF -DUSE_JEMALLOC=ON -DI3=OFF
  run_logged quickshell cmake --build "$src/_build" -j "$JOBS"
  run_logged quickshell cmake --install "$src/_build"
  rm -f "$PREFIX"/.built/quickshell-*
  mark_done "$QS_MARK"
  echo "$QT_HAVE $QT_MODE" > "$PREFIX/.built/qt-of-quickshell"
else
  info "✓ Quickshell"
fi

step "Engine check"
info "$(Hyprland --version | head -n1)"
info "$("$PREFIX/bin/quickshell" --version 2>/dev/null | head -n1 || echo 'quickshell: not runnable?')"
printf '\n%s■ ● ▲  Roamsa engine ready.%s\n' "$Y" "$N"
