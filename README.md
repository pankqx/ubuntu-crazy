<div align="center">

# ROAMSA

**Two operating systems in one, for Ubuntu 26.04 LTS**
*OVERCLOCK, a neon command deck · Bauhaus Play, a printed poster you can click*
*designed & built by K S Pankaj*

![OVERCLOCK desktop with the cockpit HUD](docs/shots/overclock-hud-ice.png)

</div>

Roamsa turns Ubuntu into something that looks and feels like its own
operating system. It ships with two skins that you can flip between live:

- **OVERCLOCK** (the default): near-black, sharp cut corners, hairline neon
  edges and segmented meters, a full-cockpit HUD on the desktop and
  **Sentinel**, an AI core that runs on your own laptop. Three neons: **Ice**,
  **Toxic** and **Crimson**.
- **Bauhaus Play**: bold, flat and geometric, thick ink outlines, hard
  shadows, primary colours and bouncy toy-like motion.

You choose Roamsa at the login screen. Your normal Ubuntu session stays
exactly as it was, so there's always a way back.

## OVERCLOCK tour

| | |
|---|---|
| ![HUD](docs/shots/overclock-hud-crimson.png) | **Cockpit HUD** · <kbd>Super</kbd>+<kbd>H</kbd> hides it. Nine live instruments around your desktop: a clock with seconds, every CPU core, memory and swap, a live tail of the system journal, Sentinel's ops feed, the GPU (it knows when the GTX 1650 is asleep and never wakes it to look), a network scope with your IP, the top processes, and your drives. A telemetry ticker scrolls along the top. |
| ![Sentinel](docs/shots/overclock-sentinel.png) | **Sentinel** · <kbd>Super</kbd>+<kbd>X</kbd>. A console for your local AI. Ask about anything, or about the machine itself (it sees live CPU, memory, temperatures, top processes and recent log errors). `/explain`, `/sum <file>`, and `/cmd <task>`: the **command crafter** writes a terminal command, rates it *safe / careful / dangerous* with its own rules, and runs it only when you press **Run** (dangerous ones need a second press). Code in any answer gets a **Run ▸** chip that goes through the same check. |
| ![Launcher](docs/shots/overclock-launcher.png) | **Launcher** · tap <kbd>Super</kbd>. Fuzzy app search that learns your favourites. `=12*7` maths, `?query` web search, `>htop` run a command, `!question` ask Sentinel, `$task` craft a command. |
| ![Files](docs/shots/overclock-files.png) | **Roamsa Files** · <kbd>Super</kbd>+<kbd>E</kbd>. A file explorer for both skins: places, drives with free-space meters, bookmarks, a breadcrumb you can type into (<kbd>Ctrl</kbd>+<kbd>L</kbd>), grid with real thumbnails or a sortable list, filter as you type, a details panel, copy/cut/paste that never overwrites, inline rename (<kbd>F2</kbd>), Trash with Restore, and *Summarise with Sentinel*. |
| ![Pulse](docs/shots/overclock-pulse.png) | **Roamsa Pulse** · <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Esc</kbd>. A task manager like Windows': CPU, every core, RAM, swap, GTX 1650 + Intel GPU, temperatures, disks, network and a sortable process list with *End task*, *Force kill* and **Explain** (Sentinel tells you what a process is and whether it's safe to end). |
| ![Control centre](docs/shots/overclock-control.png) | **Control centre** · <kbd>Super</kbd>+<kbd>A</kbd>. Wi-Fi, Bluetooth, Focus, skin, mic, power mode, volume and brightness meters, what's playing, the three neons, battery and notifications. |
| ![Studio](docs/shots/overclock-studio-skin.png) | **Studio** · <kbd>Super</kbd>+<kbd>I</kbd>. Skin, neon (or Bauhaus palette), wallpaper, motion, desktop toggles and the **Sentinel** section (AI on/off, ops feed, model, the deep brain). Everything applies live, including Hyprland borders, the terminal, GTK apps and Plevel. |
| ![Lock](docs/shots/overclock-lock-denied.png) | **Lock screen** · <kbd>Super</kbd>+<kbd>L</kbd>. An access terminal: one lit hex per character, *ACCESS DENIED* glitches the panel, *ACCESS GRANTED* dissolves it. Locks after 10 idle minutes and before sleep. |
| ![Boot](docs/shots/overclock-boot.png) | **Boot screen** · a hex reactor spins up, OVERCLOCK glitches in, and every service systemd starts scrolls past in a boot feed. Encrypted disks get an *ACCESS* prompt. |
| ![Power and notifications](docs/shots/overclock-overlays.png) | **Notifications, volume, power** · notifications with a lit urgency edge, a segmented volume meter, and a power menu of neon hex cells (restart and shut down arm first, then need a second press). |

**Living wallpapers**: *Hex radar* (a sweeping radar over a hex mesh, with
blips and live readouts), *Circuit* (packets of light racing along a
generated board), *Data rain* (look for a familiar name), and *Reactor*
(spins harder as your CPU works). <kbd>Super</kbd>+<kbd>W</kbd> shuffles.

![The four OVERCLOCK wallpapers in Crimson](docs/shots/overclock-wallpapers-crimson.png)

**Apps match the skin**: GTK apps get a neon theme that follows the neon you
pick, kitty gets matching colours, and [Plevel](https://github.com/pankqx/plevel)
(the local-LLM coding chat) wears the same neon.

![GTK apps in Toxic](docs/shots/overclock-gtk-toxic.png)

## Sentinel, the local AI

Sentinel only ever talks to models on this laptop: anything that isn't
`127.0.0.1` is refused, and nothing is sent to the internet. It has two
brains:

| | Fast brain | Deep brain |
|---|---|---|
| What | [Ollama](https://ollama.com) with a small Qwen | Qwen3.6-35B-A3B on llama.cpp |
| Speed on a GTX 1650 | quick | about 8–15 words a second |
| Memory | fits in the 4 GB GPU | ~13 GB of RAM while awake |
| When | always on | sleeps until you **Wake** it |

The deep brain is a 35-billion-parameter *mixture of experts* model that
only uses about 3 billion parameters per word, so llama.cpp can keep the
experts in system RAM (`--n-cpu-moe`) and put the rest on the GPU. A ~3-bit
file (~13 GB) fits a 16 GB laptop.

```bash
# fast brain (once)
curl -fsSL https://ollama.com/install.sh | sh
ollama pull qwen2.5:3b

# deep brain (optional, once: downloads llama.cpp's Vulkan build + ~13 GB model)
roamsa-deep setup
roamsa-deep start      # or press WAKE in Sentinel / Studio; roamsa-deep stop frees the RAM
```

Without any model running, the HUD's ops feed still works with plain rules
(hot CPU, full disk, memory pressure, repeated errors).

## Bauhaus Play

Flip to it in Studio › Skin, or with a right-click on the skin tile in the
control centre.

| | |
|---|---|
| ![Bauhaus desktop](docs/shots/desktop-day.png) | Shape workspaces (1 = red circle, 2 = yellow square…), a breathing clock, a dock with a magnifying hover wave, a desktop clock card and **Roo**, the yellow-circle mascot who sweats when your CPU is maxed and naps at night. |
| ![Night mode, Kandinsky palette](docs/shots/desktop-night-kandinsky.png) | Four palettes (`Primary`, `Kandinsky`, `Albers`, `Itten`) in day and night, four living wallpapers (*Composition*, *Orbit*, *Grid*, *Bloom*), a lock screen where your password is a parade of shapes, and the Bauhaus boot animation. |

## Install

Ubuntu **26.04 LTS** is recommended (24.04 works too).

```bash
git clone https://github.com/pankqx/ubuntu-crazy.git
cd ubuntu-crazy
./install.sh
```

What it does:

1. Adds the community Hyprland archive `ppa:cppiber/hyprland` (Hyprland 0.57,
   built for both 26.04 and 24.04) and installs Hyprland and a few helpers.
2. Compiles **Quickshell** into `/opt/roamsa`. On 26.04 it uses Ubuntu's own
   Qt 6.10; on 24.04 it downloads the official Qt 6.10 into `/opt/roamsa`
   so Ubuntu's Qt 6.4 isn't touched.
3. Links the desktop (`shell/`), the Hyprland config, the GTK themes and the
   app entries into your home folder, so a `git pull` updates Roamsa instantly.
4. Adds **Roamsa** to the login screen.
5. Optionally installs the boot screen (for your skin and neon) and a boot
   menu, after backing up the originals.

Then log out, click the gear ⚙ on the login screen, and choose **Roamsa**.

| Option | Does |
|---|---|
| `--yes` | yes to the boot screen, no to the boot menu |
| `--boot` / `--grub` / `--no-boot` | boot screen / boot menu / neither, without asking |
| `--boot-style=overclock` or `=bauhaus` | which boot screen (default: your skin) |
| `--skip-engine` | only relink the desktop files (fast re-run) |

`roamsa-doctor` checks every piece and tells you what to fix.
`./uninstall.sh` puts everything back, including the boot settings.

### Coming from 24.04

After upgrading to 26.04, run `./build/engine.sh` once more: it switches the
Hyprland archive back on for 26.04 (Ubuntu turns third-party archives off
during an upgrade) and rebuilds Quickshell against the system Qt.

## Keys

| Keys | Does |
|---|---|
| tap <kbd>Super</kbd> or <kbd>Super</kbd>+<kbd>Space</kbd> | Launcher |
| <kbd>Super</kbd>+<kbd>X</kbd> | Sentinel |
| <kbd>Super</kbd>+<kbd>H</kbd> | Show / hide the HUD |
| <kbd>Super</kbd>+<kbd>E</kbd> | Roamsa Files |
| <kbd>Super</kbd>+<kbd>A</kbd> | Control centre |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Esc</kbd> | Roamsa Pulse |
| <kbd>Super</kbd>+<kbd>I</kbd> | Studio |
| <kbd>Super</kbd>+<kbd>Esc</kbd> | Power menu |
| <kbd>Super</kbd>+<kbd>L</kbd> | Lock |
| <kbd>Super</kbd>+<kbd>Enter</kbd> / <kbd>T</kbd> | Terminal (kitty) |
| <kbd>Super</kbd>+<kbd>B</kbd> | Browser |
| <kbd>Super</kbd>+<kbd>Q</kbd> or <kbd>Alt</kbd>+<kbd>F4</kbd> | Close window |
| <kbd>Super</kbd>+<kbd>F</kbd> / <kbd>V</kbd> | Fullscreen / float |
| <kbd>Super</kbd>+<kbd>1</kbd>…<kbd>0</kbd> | Workspace (+<kbd>Shift</kbd> moves the window) |
| <kbd>Super</kbd>+<kbd>W</kbd> | Shuffle wallpaper art |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>D</kbd> | Day / night (Bauhaus) |
| <kbd>PrtSc</kbd> / <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>S</kbd> | Screenshot / area |

Everything is also scriptable: `qs -c roamsa ipc show` (for example
`qs -c roamsa ipc call roamsa neon toxic`, `… ask "why is my fan loud"`).

## Laptop graphics (Dell G15 and other Intel + NVIDIA laptops)

Roamsa draws the desktop with the GPU wired to the laptop screen and leaves
the NVIDIA card asleep, which saves a lot of battery. Run heavy apps on it
with `prime-run steam`. If you plug a monitor into a port wired to the NVIDIA
card, put `ROAMSA_GPU=external` in `~/.config/roamsa/session.env`.

## Updating and troubleshooting

**Updating:** `git pull`. The shell reloads itself the moment its files
change; run `hyprctl reload` for Hyprland config changes.

**Quickshell won't start after an Ubuntu update:** it is built against the
exact Qt it runs with. When apt updates Qt, run `./build/engine.sh --no-apt`
to rebuild it (`roamsa-doctor` tells you when).

**If something looks wrong:** pick *Ubuntu* at the login screen to get back,
then check `roamsa-doctor`, `qs -c roamsa log` (the shell) and
`hyprctl configerrors` or `~/.local/share/hyprland/hyprland.log` (Hyprland).

## How it's built

```
build/        engine installer (Hyprland PPA + Qt + Quickshell)
session/      the "Roamsa" login-screen session
config/       Hyprland (Lua), kitty, GTK themes (Roamsa, Roamsa-Overclock)
share/        app entries and icons (Files, Pulse, Studio, Sentinel)
bin/          roamsa-deep, roamsa-files, roamsa-doctor, screenshots, prime-run
shell/        the whole desktop, in QML (Quickshell)
  config/     design tokens for both skins (Theme), settings, shared state
  components/ chamfer panels, segmented meters, gauges, glyphs, Sentinel, Roo
  services/   vitals, network, audio, Sentinel's AI bridge, files, journal…
  modules/    bar, dock, HUD, launcher, Sentinel console, Files, Pulse,
              control centre, Studio, lock, power, wallpapers…
  scripts/    pulse.py (system vitals) and sentinel.py (local AI client)
boot/         Plymouth boot screens (Bauhaus + three OVERCLOCK neons), GRUB theme
tools/        preview renderer (draws any screen to PNG without a desktop)
```

Every screenshot in this README was rendered from the real QML with
`tools/preview/render.py`, fed with sample data (the boot screen and GTK
shots come from real Plymouth and GTK under a virtual display).

## Fonts

Chakra Petch, Jost, JetBrains Mono and Bungee, all under the SIL Open Font
License (`assets/fonts`).
