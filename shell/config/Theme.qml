pragma Singleton
import QtQuick
import Quickshell

// ╭────────────────────────────────────────────────────────────────────────╮
// │ ROAMSA design tokens — two skins:                                       │
// │   OVERCLOCK    sharp neon command deck (default)                        │
// │   Bauhaus Play flat printed shapes                                      │
// │ Every colour, font, size and motion curve in the shell comes from here. │
// │ Change Settings.skin / .neon / .palette / .dark and it re-skins live.   │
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

    // ── OVERCLOCK neon palettes ────────────────────────────────────────────
    // c1 = main neon, c2 = second voice, c3 = third, c4 = alert
    readonly property var neons: ({
        "ice":     { "name": "Ice",     "note": "Electric cyan on black, cold and precise",
                     "c1": "#00E5FF", "c2": "#FFB020", "c3": "#2D6BFF", "c4": "#FF3B6B",
                     "bg": "#03060A", "surface": "#08101A", "alt": "#0D1826", "sunk": "#050A11",
                     "ink": "#DCF9FF", "soft": "#7397AC", "faint": "#2A3D4E" },
        "toxic":   { "name": "Toxic",   "note": "Acid lime and hot magenta, loud and alive",
                     "c1": "#C6FF00", "c2": "#FF2BD6", "c3": "#7A5CFF", "c4": "#FF3B3B",
                     "bg": "#040603", "surface": "#0A0F07", "alt": "#121A0C", "sunk": "#060904",
                     "ink": "#F1FFD9", "soft": "#8CA06A", "faint": "#2F3A22" },
        "crimson": { "name": "Crimson", "note": "Blood-red neon and ember, ROG energy",
                     "c1": "#FF1E3C", "c2": "#FF7A1A", "c3": "#C9CED6", "c4": "#FF0050",
                     "bg": "#060304", "surface": "#120809", "alt": "#1C0C0F", "sunk": "#0A0405",
                     "ink": "#FFE6EA", "soft": "#A8767E", "faint": "#432228" }
    })
    readonly property var neonKeys: ["ice", "toxic", "crimson"]

    readonly property bool cyber: Settings.skin !== "bauhaus"
    readonly property string paletteKey: palettes[Settings.palette] ? Settings.palette : "primary"
    readonly property string neonKey: neons[Settings.neon] ? Settings.neon : "ice"
    readonly property var n: neons[neonKey]
    readonly property var p: cyber ? n : palettes[paletteKey]
    readonly property bool dark: cyber || Settings.dark

    // ── colour roles ───────────────────────────────────────────────────────
    readonly property color red:    p.c1
    readonly property color yellow: p.c2
    readonly property color blue:   p.c3
    readonly property color fourth: p.c4
    readonly property var   accents: [red, yellow, blue, fourth]
    function accent(i) { return accents[((i % 4) + 4) % 4] }
    // the user-picked "hero" accent, used for focus rings and selections
    readonly property color hero: cyber ? p.c1 : accent(Settings.heroAccent)

    readonly property color bg:          cyber ? n.bg      : dark ? "#0F1013" : "#F1EFEA"
    readonly property color surface:     cyber ? n.surface : dark ? "#1A1B20" : "#FFFFFF"
    readonly property color surfaceAlt:  cyber ? n.alt     : dark ? "#24252C" : "#E6E3DC"
    readonly property color surfaceSunk: cyber ? n.sunk    : dark ? "#131418" : "#D9D5CC"
    readonly property color ink:         cyber ? n.ink     : dark ? "#F1EFEA" : "#121212"
    readonly property color inkSoft:     cyber ? n.soft    : dark ? "#A9A9B2" : "#55544F"
    readonly property color inkFaint:    cyber ? n.faint   : dark ? "#5C5D66" : "#9A978F"
    readonly property color outline:     cyber ? alpha(p.c1, 0.55) : dark ? "#000000" : "#121212"
    // Bauhaus: a hard printed shadow (tinted at night so it doesn't vanish)
    // OVERCLOCK: a soft neon glow instead
    readonly property color shadow:      cyber ? alpha(p.c1, 0.0) : dark ? Qt.darker(brightest, 1.9) : "#121212"
    readonly property color glow:        alpha(p.c1, 0.28)
    readonly property color line:        cyber ? alpha(p.c1, 0.18) : alpha(ink, 0.12)  // hairlines, grids
    // text that sits on top of a primary colour
    function onColor(c) {
        const col = Qt.color(c)
        const l = 0.299 * col.r + 0.587 * col.g + 0.114 * col.b
        return l > 0.6 ? "#121212" : "#FFFFFF"
    }
    function luma(c) { const q = Qt.color(c); return 0.299 * q.r + 0.587 * q.g + 0.114 * q.b }
    readonly property color brightest: [p.c1, p.c2, p.c3, p.c4].reduce((a, b) => luma(b) > luma(a) ? b : a)
    function alpha(c, a) { const q = Qt.color(c); return Qt.rgba(q.r, q.g, q.b, a) }

    readonly property color ok:     cyber ? p.c1 : fourth   // OVERCLOCK: "fine" is the main neon
    readonly property color warn:   yellow
    readonly property color danger: cyber ? p.c4 : red

    // ── type ───────────────────────────────────────────────────────────────
    readonly property string font:    cyber ? "Chakra Petch" : "Jost"
    readonly property string mono:    "JetBrains Mono"
    readonly property string display: cyber ? "Chakra Petch" : "Bungee"
    readonly property real tracking:  cyber ? 2.4 : 1.6       // letter-spacing for CAPS labels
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
    readonly property real stroke: cyber ? 1.5 : 3   // outline: hairline neon vs thick ink
    readonly property int lift: cyber ? 0 : 5        // hard offset-shadow distance
    readonly property int cut: cyber ? 12 : 0        // OVERCLOCK's 45° cut corners
    readonly property int radius: 0            // Bauhaus panels are square...
    readonly property int pill: 999            // ...and buttons are circles/pills
    readonly property int barHeight: 52
    readonly property int gap: 10              // gap between floating islands

    // ── motion ─────────────────────────────────────────────────────────────
    // calm = slower, softer · play = default bounce · crazy = rubber toys
    // OVERCLOCK moves fast and mechanical; Bauhaus is springy
    readonly property real speed:  (Settings.motion === "calm" ? 1.45 : Settings.motion === "crazy" ? 0.8 : 1.0) * (cyber ? 0.8 : 1.0)
    readonly property real bounce: cyber ? (Settings.motion === "crazy" ? 1.2 : 0.35)
                                         : Settings.motion === "calm" ? 0.5 : Settings.motion === "crazy" ? 2.6 : 1.5
    function ms(base) { return Math.round(base * speed) }
    readonly property int fast: ms(160)
    readonly property int med:  ms(300)
    readonly property int slow: ms(560)
    readonly property int drift: ms(14000)     // wallpaper shapes

    // ── shapes: each workspace / category gets a Bauhaus primitive ─────────
    readonly property var shapeCycle: cyber ? ["hex", "diamond", "chevron", "square", "triangle", "hex"]
                                            : ["circle", "square", "triangle", "semicircle", "quarter", "diamond"]
    function shapeFor(i) { return shapeCycle[((i % shapeCycle.length) + shapeCycle.length) % shapeCycle.length] }
}
