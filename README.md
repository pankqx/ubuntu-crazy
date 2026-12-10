<div align="center">

# ■ ● ▲ ROAMSA

**A Bauhaus Play desktop for Ubuntu 24.04**
*designed & built by K S Pankaj*

![Roamsa desktop](docs/shots/desktop-day.png)

</div>

Roamsa turns Ubuntu into something that looks and feels like its own
operating system. It's bold, flat and geometric, like a printed Bauhaus
poster that you can click: thick ink outlines, hard shadows, primary colours,
bouncy toy-like motion, and no blurry glass.

You choose it at the login screen. Your normal Ubuntu session stays exactly
as it was, so there's always a way back.

## Tour

| | |
|---|---|
| ![Launcher](docs/shots/launcher.png) | **Launcher** · tap <kbd>Super</kbd>. Fuzzy search that learns your favourites. Type `=12*7` for maths, `?bauhaus` to search the web, `>htop` to run a command. Roo says hi. |
| ![Pulse](docs/shots/pulse-overview.png) | **Roamsa Pulse** · <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Esc</kbd>. A task manager like Windows': CPU, every core, RAM, swap, GTX 1650 + Intel GPU, temps, disks, network, and a sortable process list with *End task* / *Force kill*. It never wakes a sleeping NVIDIA GPU just to measure it. |
| ![Control centre](docs/shots/control-centre.png) | **Control centre** · <kbd>Super</kbd>+<kbd>A</kbd>. Wi-Fi (right-click for networks), Bluetooth, Focus, Day/Night, mic, power mode, volume, brightness, a spinning record for whatever's playing, palettes, notifications. |
| ![Studio](docs/shots/studio-motion.png) | **Studio** · <kbd>Super</kbd>+<kbd>I</kbd>. Palette, day/night, highlight colour, wallpaper style, motion level (*calm · play · crazy*), window gaps and borders, desktop toggles, your name. Everything applies live, including Hyprland borders and the terminal colours. |
| ![Wallpapers](docs/shots/wallpapers.png) | **Living wallpapers** · *Composition* (a tile poster that flips itself), *Orbit* (Kandinsky's circles), *Grid* (repainting Mondrian blocks), *Bloom* (calm giant shapes). <kbd>Super</kbd>+<kbd>W</kbd> shuffles. |
| ![Lock](docs/shots/lock.png) | **Lock screen** · <kbd>Super</kbd>+<kbd>L</kbd>. Your password appears as a parade of shapes, a wrong one shakes the card and startles Roo. Locks itself after 10 idle minutes and before sleep. |
| ![Overlays](docs/shots/notifications-osd-power.png) | **Notifications, volume, power** · toasts bounce in, volume is an equaliser of squares, and the power menu is five giant shapes (restart and shut down ask twice). |

Also: a top bar with shape workspaces (1 = red circle, 2 = yellow square,
3 = blue triangle…), a breathing clock and live CPU/RAM/GPU meters; a dock
with a magnifying hover wave; a desktop clock card; a Bauhaus **boot
animation**; and an optional Roamsa **boot menu**.

### Roo

The mascot is a yellow circle with a red triangle hat. Roo greets you in the
launcher, sweats when your CPU is maxed out, falls asleep at night, and hops
when a notification arrives. You can poke Roo on the desktop.

### Palettes

`Primary` (red · yellow · blue) · `Kandinsky` · `Albers` · `Itten`, each in
day and night. At night the hard shadows turn a deep tint of the palette, so
the printed look survives in the dark.

![Night mode, Kandinsky palette](docs/shots/desktop-night-kandinsky.png)

## Install

```bash
git clone https://github.com/pankqx/ubuntu-crazy.git
cd ubuntu-crazy
./install.sh
```

What it does:

1. Adds the community Hyprland archive `ppa:cppiber/hyprland` (Hyprland 0.57
   built for 24.04) and installs Hyprland and a few helpers.
2. Downloads the official Qt 6.10 and compiles **Quickshell**, both kept
   privately in `/opt/roamsa`. Ubuntu's own Qt 6.4 isn't touched.
3. Links the desktop (`shell/`) and the Hyprland config into `~/.config`, so
   a `git pull` updates Roamsa instantly.
4. Adds **Roamsa** to the login screen.
5. Optionally installs the boot animation and boot menu, after backing up
   the originals.

Then log out, click the gear ⚙ on the login screen, and choose **Roamsa**.

`./uninstall.sh` puts everything back, including the boot settings.

**Updating:** `git pull`. The shell reloads itself the moment its files
change; run `hyprctl reload` to pick up Hyprland config changes.

**If something looks wrong:** pick *Ubuntu* at the login screen to get back,
then check `qs -c roamsa log` (the shell) and
`~/.local/share/hyprland/hyprland.log` or `hyprctl configerrors` (Hyprland).

## Keys

| Keys | Does |
|---|---|
| tap <kbd>Super</kbd> or <kbd>Super</kbd>+<kbd>Space</kbd> | Launcher |
| <kbd>Super</kbd>+<kbd>A</kbd> | Control centre |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Esc</kbd> | Roamsa Pulse |
| <kbd>Super</kbd>+<kbd>I</kbd> | Studio |
| <kbd>Super</kbd>+<kbd>Esc</kbd> | Power menu |
| <kbd>Super</kbd>+<kbd>L</kbd> | Lock |
| <kbd>Super</kbd>+<kbd>Enter</kbd> / <kbd>T</kbd> | Terminal (kitty) |
| <kbd>Super</kbd>+<kbd>E</kbd> / <kbd>B</kbd> | Files / Browser |
| <kbd>Super</kbd>+<kbd>Q</kbd> or <kbd>Alt</kbd>+<kbd>F4</kbd> | Close window |
| <kbd>Super</kbd>+<kbd>F</kbd> / <kbd>V</kbd> | Fullscreen / float |
| <kbd>Super</kbd>+<kbd>1</kbd>…<kbd>0</kbd> | Workspace (+<kbd>Shift</kbd> moves the window) |
| <kbd>Super</kbd>+<kbd>W</kbd> | Shuffle wallpaper art |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>D</kbd> | Day / night |
| <kbd>PrtSc</kbd> / <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>S</kbd> | Screenshot / area |

Everything is also scriptable: `qs -c roamsa ipc show`.

## Laptop graphics (Dell G15 and other Intel + NVIDIA laptops)

Roamsa draws the desktop with the GPU wired to the laptop screen and leaves
the NVIDIA card asleep, which saves a lot of battery. Run heavy apps on it
with `prime-run steam`. If you plug a monitor into a port wired to the NVIDIA
card, put `ROAMSA_GPU=external` in `~/.config/roamsa/session.env`.

## How it's built

```
build/        engine installer (Hyprland PPA + private Qt + Quickshell)
session/      the "Roamsa" login-screen session
config/       Hyprland (Lua) and kitty
shell/        the whole desktop, in QML (Quickshell)
  config/     design tokens (Theme), saved settings, shared state
  components/ shapes, islands, buttons, gauges, graphs, icons, Roo
  services/   audio, network, battery, Bluetooth, media, apps, vitals…
  modules/    bar, dock, launcher, control centre, Pulse, Studio, lock…
  scripts/    pulse.py — the system-vitals streamer behind Pulse
boot/         Plymouth boot animation + GRUB theme
tools/        preview renderer (draws any screen to PNG without a desktop)
```

Every screenshot in this README was rendered from the real QML with
`tools/preview/render.py`, fed with sample data.

## Fonts

Jost, JetBrains Mono and Bungee, all under the SIL Open Font License
(`assets/fonts`).
