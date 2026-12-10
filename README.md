<div align="center">

# ■ ● ▲ ROAMSA

**A Bauhaus Play desktop for Ubuntu 24.04**
*designed & built by K S Pankaj*

</div>

Roamsa turns Ubuntu into something that looks and feels like its own
operating system. It's bold, flat and geometric, like a printed Bauhaus
poster that you can click: thick ink outlines, hard shadows, primary colours,
bouncy toy-like motion, and no blurry glass.

You choose it at the login screen. Your normal Ubuntu session stays exactly
as it was, so there's always a way back.

## What's inside

| | |
|---|---|
| **Engine** | Hyprland 0.57 (windows, animations) + Quickshell (every panel you see) |
| **Top bar** | Shape workspaces · a chunky clock · live CPU/RAM · tray · status |
| **Dock** | Apps on geometric tiles that bounce when you hover them |
| **Launcher** | Full-screen app search with Roo the mascot saying hi |
| **Control centre** | Wi-Fi, Bluetooth, sound, brightness, media, themes, power |
| **Roamsa Pulse** | A task manager like Windows': CPU, GPU (GTX 1650), RAM, disks, network, temps, processes |
| **Live wallpaper** | Generative Bauhaus compositions that slowly drift and rotate |
| **Lock screen** | Big clock, art, "Welcome back, Pankaj" |
| **Studio** | Change palette, day/night, motion level, wallpaper style, dock... live |
| **Boot** | A Bauhaus boot animation and a matching GRUB menu |

### Roo

The mascot is a yellow circle with a red triangle hat. Roo greets you in the
launcher, sweats when your CPU is maxed out, falls asleep at night, and hops
when a notification arrives.

### Palettes

`Primary` (red · yellow · blue) · `Kandinsky` · `Albers` · `Itten`, each in
day and night. Pick a palette in Studio and the whole desktop re-skins
instantly.

## Install (Ubuntu 24.04)

```bash
git clone https://github.com/pankqx/ubuntu-crazy.git
cd ubuntu-crazy
./install.sh
```

Then log out, click the gear on the login screen and choose **Roamsa**.

To remove everything: `./uninstall.sh`

## Layout

```
build/        engine installer (Hyprland PPA + private Qt + Quickshell)
session/      the "Roamsa" login-screen session
config/       Hyprland (Lua), kitty and GTK colours
shell/        the whole desktop UI, in QML
  config/     design tokens (Theme), saved settings, shared state
  components/ shapes, islands, buttons, gauges, graphs, icons, Roo
  services/   system data: audio, network, battery, stats, apps...
  modules/    bar, dock, launcher, control centre, pulse, lock...
boot/         Plymouth boot animation + GRUB theme
tools/        preview renderer (draws the UI to PNG without a desktop)
```

## Fonts

Jost, JetBrains Mono and Bungee, all under the SIL Open Font License
(see `assets/fonts`).
