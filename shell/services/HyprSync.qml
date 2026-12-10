pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Keeps everything outside the shell in step with Studio:
//   · Hyprland  — border colours, gaps, border size, animation speed (live, via hyprctl eval)
//   · kitty     — terminal colours (live, kitty reloads on SIGUSR1)
//   · GTK apps  — light / dark preference
// It also saves ~/.config/roamsa/hypr/theme.lua so the next login starts right.
Singleton {
    id: root

    function hex(c) { return Qt.color(c).toString().slice(1, 7).toUpperCase() }

    readonly property string lua: `{ c1 = "${hex(Theme.red)}", c2 = "${hex(Theme.yellow)}", c3 = "${hex(Theme.blue)}", c4 = "${hex(Theme.fourth)}", ink = "${hex(Theme.outline)}", hero = "${hex(Theme.hero)}", dark = ${Settings.dark}, gaps = ${Settings.gaps}, border = ${Settings.borderSize}, motion = "${Settings.motion}" }`

    readonly property string kitty: [
        "# written by Roamsa — change colours in Roamsa Studio",
        `background #${hex(Theme.bg)}`,
        `foreground #${hex(Theme.ink)}`,
        `cursor #${hex(Theme.red)}`,
        `selection_background #${hex(Theme.yellow)}`,
        `selection_foreground #121212`,
        `active_border_color #${hex(Theme.hero)}`,
        `active_tab_background #${hex(Theme.hero)}`,
        `active_tab_foreground #${hex(Theme.onColor(Theme.hero))}`,
        `inactive_tab_background #${hex(Theme.surfaceAlt)}`,
        `inactive_tab_foreground #${hex(Theme.ink)}`,
        `color0 #${Settings.dark ? "1A1B20" : "121212"}`, `color8 #${hex(Theme.inkFaint)}`,
        `color1 #${hex(Theme.red)}`, `color9 #${hex(Qt.lighter(Theme.red, 1.2))}`,
        `color2 #${hex(Theme.fourth)}`, `color10 #${hex(Qt.lighter(Theme.fourth, 1.2))}`,
        `color3 #${hex(Qt.darker(Theme.yellow, Settings.dark ? 1.0 : 1.35))}`, `color11 #${hex(Theme.yellow)}`,
        `color4 #${hex(Theme.blue)}`, `color12 #${hex(Qt.lighter(Theme.blue, 1.3))}`,
        `color5 #${hex(Theme.palettes.itten.c4)}`, `color13 #${hex(Theme.palettes.itten.c1)}`,
        `color6 #${hex(Theme.palettes.kandinsky.c4)}`, `color14 #${hex(Theme.palettes.albers.c4)}`,
        `color7 #${hex(Theme.surfaceAlt)}`, `color15 #${Settings.dark ? "F1EFEA" : "FFFFFF"}`,
        ""
    ].join("\n")

    onLuaChanged: debounce.restart()
    onKittyChanged: debounce.restart()
    Component.onCompleted: debounce.restart()

    Timer {
        id: debounce
        interval: 250
        onTriggered: root.apply()
    }

    property bool lastDark: Settings.dark
    function apply() {
        themeFile.setText("-- written by Roamsa Studio\nreturn " + root.lua + "\n")
        kittyFile.setText(root.kitty)
        Quickshell.execDetached(["hyprctl", "eval", "if Roamsa then Roamsa.apply(" + root.lua + ") end"])
        Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"])
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", Settings.dark ? "prefer-dark" : "default"])
    }

    FileView { id: themeFile; path: Settings.dir + "/hypr/theme.lua"; atomicWrites: true; printErrors: false }
    FileView { id: kittyFile; path: Quickshell.env("HOME") + "/.config/kitty/roamsa-theme.conf"; atomicWrites: true; printErrors: false }
}
