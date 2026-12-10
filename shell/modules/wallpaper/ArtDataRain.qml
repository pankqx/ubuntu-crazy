import QtQuick
import qs.config
import qs.components
import qs.services

// DATA RAIN — columns of hex and glyphs falling at different speeds. Every
// so often a column spells a word (and one of them is the builder's name).
Item {
    id: root
    property int seed: 7
    property bool animated: true

    readonly property int colW: 22
    readonly property int rowH: 20
    readonly property int rows: Math.ceil(height / rowH) + 2
    readonly property string glyphs: "0123456789ABCDEF<>/\\|=+*#%$@{}[]:;.ΣΔΛΞΨΩ"
    readonly property var words: ["OVERCLOCK", "SENTINEL", "ROAMSA", "K S PANKAJ", "ROOT", "0xC0DE", "ACCESS", "SYNC", "KERNEL"]

    function rnd(s) { let x = Math.sin(s * 12.9898 + 78.233) * 43758.5453; return x - Math.floor(x) }
    function strand(k, n) {
        let s = ""
        for (let i = 0; i < n; i++) s += glyphs[Math.floor(rnd(k + i * 1.7) * glyphs.length)] + "\n"
        return s
    }

    Rectangle { anchors.fill: parent; color: Theme.bg }

    Repeater {
        id: cols
        model: Math.max(0, Math.ceil(root.width / root.colW))
        Item {
            id: col
            required property int index
            readonly property real speed: 0.45 + root.rnd(root.seed + index * 3.1) * 1.2
            readonly property int len: 8 + Math.floor(root.rnd(root.seed * 2 + index) * 18)
            readonly property bool bright: root.rnd(root.seed + index * 7.7) < 0.18
            property int tick: 0
            property string word: ""
            x: index * root.colW
            width: root.colW
            height: root.height
            clip: true

            Item {
                id: drop
                width: parent.width
                height: col.len * root.rowH
                readonly property real phase: root.rnd(root.seed + col.index)   // start somewhere random
                property real t: 0
                readonly property real f: (t + phase) % 1
                property real last: 0
                y: -height + (root.height + height) * f
                NumberAnimation on t {
                    running: root.animated
                    from: 0; to: 1
                    duration: (root.height + col.len * root.rowH) / col.speed * 14
                    loops: Animation.Infinite
                }
                onFChanged: {
                    // when a drop wraps around, give it new characters
                    if (f < last) {
                        col.tick++
                        col.word = root.rnd(root.seed + col.index * 5 + col.tick) < 0.07
                            ? root.words[Math.floor(root.rnd(col.tick + col.index) * root.words.length)] : ""
                    }
                    last = f
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: col.word.length ? col.word.split("").join("\n") + "\n" + root.strand(col.tick * 31 + col.index, Math.max(0, col.len - col.word.length))
                                          : root.strand(col.tick * 31 + col.index, col.len)
                    font.family: Theme.mono
                    font.pixelSize: 14
                    lineHeightMode: Text.FixedHeight
                    lineHeight: root.rowH
                    color: col.word.length ? Theme.p.c2 : col.bright ? Theme.hero : Theme.alpha(Theme.hero, 0.55)
                    renderType: Text.NativeRendering
                }
                // fade the tail into the background
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.bg }
                        GradientStop { position: 0.85; color: Theme.alpha(Theme.bg, 0.1) }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }
                // the leading glyph glows white-hot
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - root.rowH + 2
                    width: 16; height: 18
                    color: Theme.alpha(Theme.hero, col.bright ? 0.45 : 0.22)
                }
            }
        }
    }

    // a quiet central panel so the desktop still has a focal point
    Item {
        anchors.centerIn: parent
        width: 380; height: 120
        ChamferRect { anchors.fill: parent; fill: Theme.alpha(Theme.bg, 0.88) }
        Column {
            anchors.centerIn: parent
            spacing: 4
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "OVERCLOCK"; font.family: Theme.display; font.pixelSize: 40; weight: Font.Bold; font.letterSpacing: 8; color: Theme.hero }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "DATA STREAM // " + Stats.rate(Stats.net.rx + Stats.net.tx); numeric: true; font.pixelSize: 12; color: Theme.inkSoft }
        }
    }

    CyberFrame { anchors.fill: parent; animated: root.animated; label: "DATA RAIN" }
}
