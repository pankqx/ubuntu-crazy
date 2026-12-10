import QtQuick
import qs.config
import qs.components

// "Composition" — a Bauhaus tile poster. The screen is a grid of squares, each
// holding one motif (circle, quarter, rings, stripes...). Every couple of
// seconds a tile flips a quarter-turn with a bounce, so the poster is never
// quite the same twice.
Item {
    id: root
    property int seed: 7
    property bool animated: true
    property int cols: 12

    readonly property real cell: width / cols
    readonly property int rows: Math.ceil(height / cell)

    function rng(s) {
        let a = s >>> 0
        return function () {
            a |= 0; a = a + 0x6D2B79F5 | 0
            let t = Math.imul(a ^ a >>> 15, 1 | a)
            t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t
            return ((t ^ t >>> 14) >>> 0) / 4294967296
        }
    }

    readonly property var motifs: ["circle", "quarter", "semicircle", "triangle", "rings", "split", "stripes", "dot", "square", "plain", "plain", "plain"]

    property var cells: {
        const r = rng(seed)
        const out = []
        const n = cols * rows
        for (let i = 0; i < n; i++) {
            const bgPick = r()
            out.push({
                motif: motifs[Math.floor(r() * motifs.length)],
                bg: bgPick < 0.55 ? -1 : Math.floor(r() * 4),     // -1 = paper
                fg: Math.floor(r() * 4),
                turn: Math.floor(r() * 4) * 90
            })
        }
        return out
    }

    Rectangle { anchors.fill: parent; color: Theme.bg }

    Repeater {
        id: rep
        model: root.cells
        Item {
            id: tile
            required property var modelData
            required property int index
            property int spin: modelData.turn
            x: (index % root.cols) * root.cell
            y: Math.floor(index / root.cols) * root.cell
            width: root.cell
            height: root.cell

            readonly property color bgc: modelData.bg < 0 ? Theme.bg : Theme.accent(modelData.bg)
            readonly property color fgc: {
                let c = Theme.accent(modelData.fg)
                if (modelData.bg >= 0 && modelData.fg === modelData.bg) c = Theme.dark ? Theme.surface : Theme.ink
                return c
            }

            Rectangle { anchors.fill: parent; color: tile.bgc }

            Item {
                id: motif
                anchors.fill: parent
                anchors.margins: tile.modelData.motif === "dot" ? root.cell * 0.36 : 0
                rotation: tile.spin
                Behavior on rotation { NumberAnimation { duration: Theme.ms(900); easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }

                Geo {
                    visible: ["circle", "quarter", "triangle", "square", "dot"].includes(tile.modelData.motif)
                    anchors.fill: parent
                    anchors.margins: tile.modelData.motif === "circle" ? root.cell * 0.08
                                   : tile.modelData.motif === "square" ? root.cell * 0.22 : 0
                    kind: tile.modelData.motif === "dot" ? "circle" : tile.modelData.motif
                    fill: tile.fgc
                }
                Geo {
                    visible: tile.modelData.motif === "semicircle"
                    width: parent.width; height: parent.height / 2
                    anchors.bottom: parent.bottom
                    kind: "semicircle"
                    fill: tile.fgc
                }
                // concentric rings
                Repeater {
                    model: tile.modelData.motif === "rings" ? 3 : 0
                    Rectangle {
                        required property int index
                        anchors.centerIn: parent
                        width: root.cell * (0.86 - index * 0.27); height: width
                        radius: width / 2
                        color: index % 2 === 0 ? tile.fgc : tile.bgc
                    }
                }
                // diagonal split
                Geo {
                    visible: tile.modelData.motif === "split"
                    anchors.fill: parent
                    kind: "wedge"
                    fill: tile.fgc
                }
                // stripes
                Column {
                    visible: tile.modelData.motif === "stripes"
                    anchors.fill: parent
                    anchors.margins: root.cell * 0.12
                    spacing: root.cell * 0.08
                    Repeater {
                        model: tile.modelData.motif === "stripes" ? 4 : 0
                        Rectangle { width: parent.width; height: root.cell * 0.12; color: tile.fgc }
                    }
                }
            }
        }
    }

    // one big slow "sun" that drifts across the poster
    Rectangle {
        id: sun
        width: root.cell * 2.2; height: width; radius: width / 2
        color: Theme.red
        border.color: Theme.outline
        border.width: Math.max(3, root.cell * 0.03)
        y: root.cell * 0.9
        property real t: 0
        x: root.width * (0.62 + 0.18 * Math.sin(t * Math.PI * 2)) - width / 2
        NumberAnimation on t { from: 0; to: 1; duration: Theme.drift * 6; loops: Animation.Infinite; running: root.animated }
        Rectangle { // the sun's yellow half-shadow
            width: parent.width * 0.5; height: parent.height
            x: parent.width * 0.5
            color: "transparent"
            clip: true
            Rectangle { x: -parent.x; width: sun.width; height: sun.height; radius: width / 2; color: Theme.yellow; border.color: Theme.outline; border.width: sun.border.width }
        }
    }

    // a long ink bar, like a ruler laid across the print
    Rectangle {
        width: root.width * 0.42; height: Math.max(6, root.cell * 0.07)
        color: Theme.ink
        x: root.cell * 0.6
        y: root.height - root.cell * 1.6
        rotation: -8
        antialiasing: true
    }

    Timer {
        interval: Theme.ms(2400); repeat: true
        running: root.animated
        onTriggered: {
            const i = Math.floor(Math.random() * rep.count)
            const t = rep.itemAt(i)
            if (t) t.spin += (Math.random() < 0.5 ? 90 : -90)
        }
    }
}
