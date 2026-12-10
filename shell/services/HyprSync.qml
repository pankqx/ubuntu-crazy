pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Keeps everything outside the shell in step with Studio:
//   · Hyprland  — border colours, gaps, border size, animation speed (live, via hyprctl eval)
//   · kitty     — terminal colours (live, kitty reloads on SIGUSR1)
//   · GTK apps  — light / dark preference, and the OVERCLOCK neon (colors.css)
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
        `color5 #${hex(Theme.cyber ? Theme.fourth : Theme.palettes.itten.c4)}`, `color13 #${hex(Theme.cyber ? Qt.lighter(Theme.fourth, 1.25) : Theme.palettes.itten.c1)}`,
        `color6 #${hex(Theme.cyber ? Theme.hero : Theme.palettes.kandinsky.c4)}`, `color14 #${hex(Theme.cyber ? Qt.lighter(Theme.hero, 1.3) : Theme.palettes.albers.c4)}`,
        `color7 #${hex(Theme.surfaceAlt)}`, `color15 #${Settings.dark ? "F1EFEA" : "FFFFFF"}`,
        ""
    ].join("\n")

    // OVERCLOCK's GTK theme reads its neon from colors.css (see config/gtk/Roamsa-Overclock)
    readonly property string gtkColors: [
        "/* written by Roamsa Studio: the OVERCLOCK neon for GTK apps */",
        `@define-color oc_bg #${hex(Theme.n.bg)};`,
        `@define-color oc_surface #${hex(Theme.n.surface)};`,
        `@define-color oc_alt #${hex(Theme.n.alt)};`,
        `@define-color oc_ink #${hex(Theme.n.ink)};`,
        `@define-color oc_soft #${hex(Theme.n.soft)};`,
        `@define-color oc_line #${hex(Theme.n.faint)};`,
        `@define-color oc_neon #${hex(Theme.n.c1)};`,
        `@define-color oc_second #${hex(Theme.n.c2)};`,
        `@define-color oc_alert #${hex(Theme.n.c4)};`,
        ""
    ].join("\n")
    readonly property string gtkDir: Quickshell.env("HOME") + "/.local/share/themes/Roamsa-Overclock"

    onGtkColorsChanged: debounce.restart()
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
        gtk3Colors.setText(root.gtkColors)
        gtk4Colors.setText(root.gtkColors)
        Quickshell.execDetached(["hyprctl", "eval", "if Roamsa then Roamsa.apply(" + root.lua + ") end"])
        Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"])
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", Theme.dark ? "prefer-dark" : "default"])
    }

    FileView { id: themeFile; path: Settings.dir + "/hypr/theme.lua"; atomicWrites: true; printErrors: false }
    FileView { id: gtk3Colors; path: root.gtkDir + "/gtk-3.0/colors.css"; atomicWrites: true; printErrors: false }
    FileView { id: gtk4Colors; path: root.gtkDir + "/gtk-4.0/colors.css"; atomicWrites: true; printErrors: false }
    FileView { id: kittyFile; path: Quickshell.env("HOME") + "/.config/kitty/roamsa-theme.conf"; atomicWrites: true; printErrors: false }
}
