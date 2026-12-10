pragma Singleton
import QtQuick
import Quickshell

// ╭────────────────────────────────────────────────────────────────────────╮
// │ ROAMSA · Bauhaus Play design tokens                                     │
// │ Every colour, font, size and motion curve in the shell comes from here. │
// │ Change Settings.palette / Settings.dark and the whole OS re-skins live. │
// ╰────────────────────────────────────────────────────────────────────────╯
Singleton {
    id: theme

    // ── palettes: four Bauhaus-school colour stories ───────────────────────
    // c1..c3 are the three "primaries" of each story, c4 is a fourth voice.
    readonly property var palettes: ({
        "primary":   { "name": "Primary",   "note": "Red, yellow, blue: the classic Bauhaus trio",
                       "c1": "#E5322D", "c2": "#F7C21B", "c3": "#1E4FD6", "c4": "#14A37F" },
        "kandinsky": { "name": "Kandinsky", "note": "Yellow is a triangle, blue is a circle",
                       "c1": "#D7263D", "c2": "#F2C230", "c3": "#6C3FC5", "c4": "#12A4A0" },
        "albers":    { "name": "Albers",    "note": "Squares that change colour beside each other",
                       "c1": "#E85D75", "c2": "#F3D34A", "c3": "#22306B", "c4": "#4BA3E3" },
        "itten":     { "name": "Itten",     "note": "Straight off the colour wheel",
                       "c1": "#E0457B", "c2": "#C6DE41", "c3": "#2D6CDF", "c4": "#7B3FBF" }
    })
    readonly property var paletteKeys: ["primary", "kandinsky", "albers", "itten"]

    readonly property string paletteKey: palettes[Settings.palette] ? Settings.palette : "primary"
    readonly property var p: palettes[paletteKey]
    readonly property bool dark: Settings.dark

    // ── colour roles ───────────────────────────────────────────────────────
    readonly property color red:    p.c1
    readonly property color yellow: p.c2
    readonly property color blue:   p.c3
    readonly property color fourth: p.c4
    readonly property var   accents: [red, yellow, blue, fourth]
    function accent(i) { return accents[((i % 4) + 4) % 4] }
    // the user-picked "hero" accent, used for focus rings and selections
    readonly property color hero: accent(Settings.heroAccent)

    readonly property color bg:          dark ? "#0F1013" : "#F1EFEA"
    readonly property color surface:     dark ? "#1A1B20" : "#FFFFFF"
    readonly property color surfaceAlt:  dark ? "#24252C" : "#E6E3DC"
    readonly property color surfaceSunk: dark ? "#131418" : "#D9D5CC"
    readonly property color ink:         dark ? "#F1EFEA" : "#121212"
    readonly property color inkSoft:     dark ? "#A9A9B2" : "#55544F"
    readonly property color inkFaint:    dark ? "#5C5D66" : "#9A978F"
    readonly property color outline:     dark ? "#000000" : "#121212"
    // at night a black shadow would vanish, so it takes a deep tint of the
    // palette's brightest colour
    readonly property color shadow:      dark ? Qt.darker(brightest, 1.9) : "#121212"
    // text that sits on top of a primary colour
    function onColor(c) {
        const col = Qt.color(c)
        const l = 0.299 * col.r + 0.587 * col.g + 0.114 * col.b
        return l > 0.6 ? "#121212" : "#FFFFFF"
    }
    function luma(c) { const q = Qt.color(c); return 0.299 * q.r + 0.587 * q.g + 0.114 * q.b }
    readonly property color brightest: [p.c1, p.c2, p.c3, p.c4].reduce((a, b) => luma(b) > luma(a) ? b : a)
    function alpha(c, a) { const q = Qt.color(c); return Qt.rgba(q.r, q.g, q.b, a) }

    readonly property color ok:     fourth
    readonly property color warn:   yellow
    readonly property color danger: red

    // ── type ───────────────────────────────────────────────────────────────
    readonly property string font:    "Jost"
    readonly property string mono:    "JetBrains Mono"
    readonly property string display: "Bungee"
    readonly property QtObject size: QtObject {
        readonly property int xs: 11
        readonly property int sm: 13
        readonly property int md: 15
        readonly property int lg: 19
        readonly property int xl: 26
        readonly property int xxl: 40
        readonly property int hero: 72
    }

    // ── geometry ───────────────────────────────────────────────────────────
    readonly property int u: 8                 // base unit
    readonly property int stroke: 3            // the signature thick outline
    readonly property int lift: 5              // hard offset-shadow distance
    readonly property int radius: 0            // Bauhaus panels are square...
    readonly property int pill: 999            // ...and buttons are circles/pills
    readonly property int barHeight: 52
    readonly property int gap: 10              // gap between floating islands

    // ── motion ─────────────────────────────────────────────────────────────
    // calm = slower, softer · play = default bounce · crazy = rubber toys
    readonly property real speed:  Settings.motion === "calm" ? 1.45 : Settings.motion === "crazy" ? 0.8 : 1.0
    readonly property real bounce: Settings.motion === "calm" ? 0.5  : Settings.motion === "crazy" ? 2.6 : 1.5
    function ms(base) { return Math.round(base * speed) }
    readonly property int fast: ms(160)
    readonly property int med:  ms(300)
    readonly property int slow: ms(560)
    readonly property int drift: ms(14000)     // wallpaper shapes

    // ── shapes: each workspace / category gets a Bauhaus primitive ─────────
    readonly property var shapeCycle: ["circle", "square", "triangle", "semicircle", "quarter", "diamond"]
    function shapeFor(i) { return shapeCycle[((i % shapeCycle.length) + shapeCycle.length) % shapeCycle.length] }
}
