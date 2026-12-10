import QtQuick
import qs.config

// "Grid" — thick ink lines split the screen into blocks; a few blocks are
// painted primaries. Every few seconds one block repaints with a wipe.
Item {
    id: root
    property int seed: 7
    property bool animated: true

    function rng(s) {
        let a = s >>> 0
        return function () {
            a |= 0; a = a + 0x6D2B79F5 | 0
            let t = Math.imul(a ^ a >>> 15, 1 | a)
            t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t
            return ((t ^ t >>> 14) >>> 0) / 4294967296
        }
    }

    // recursive split into rectangles (fractions of the screen)
    readonly property var blocks: {
        const r = rng(seed * 13 + 5)
        const out = []
        function split(x, y, w, h, depth) {
            if (depth > 4 || (depth > 1 && r() < 0.28) || w < 0.08 || h < 0.1) {
                const p = r()
                out.push({ x: x, y: y, w: w, h: h, color: p < 0.62 ? -1 : Math.floor(r() * 4) })
                return
            }
            if (w * 1.6 > h) {
                const c = 0.3 + r() * 0.4
                split(x, y, w * c, h, depth + 1); split(x + w * c, y, w * (1 - c), h, depth + 1)
            } else {
                const c = 0.3 + r() * 0.4
                split(x, y, w, h * c, depth + 1); split(x, y + h * c, w, h * (1 - c), depth + 1)
            }
        }
        split(0, 0, 1, 1, 0)
        return out
    }

    readonly property int line: Math.max(8, Math.round(Math.min(width, height) * 0.012))

    Rectangle { anchors.fill: parent; color: Theme.outline }

    Repeater {
        id: rep
        model: root.blocks
        Item {
            id: blk
            required property var modelData
            property int tone: modelData.color
            property int nextTone: tone
            property real wipe: 1
            x: modelData.x * root.width + root.line / 2
            y: modelData.y * root.height + root.line / 2
            width: modelData.w * root.width - root.line
            height: modelData.h * root.height - root.line
            clip: true

            function paint(c) { nextTone = c; wipe = 0; wipeAnim.restart() }

            Rectangle { anchors.fill: parent; color: blk.tone < 0 ? Theme.bg : Theme.accent(blk.tone) }
            Rectangle {
                width: parent.width; height: parent.height * blk.wipe
                color: blk.nextTone < 0 ? Theme.bg : Theme.accent(blk.nextTone)
            }
            NumberAnimation {
                id: wipeAnim
                target: blk; property: "wipe"; from: 0; to: 1
                duration: Theme.ms(900); easing.type: Easing.OutBounce
                onFinished: blk.tone = blk.nextTone
            }
        }
    }

    Timer {
        interval: Theme.ms(3200); repeat: true
        running: root.animated
        onTriggered: {
            const b = rep.itemAt(Math.floor(Math.random() * rep.count))
            if (!b) return
            const choices = [-1, -1, 0, 1, 2, 3]
            b.paint(choices[Math.floor(Math.random() * choices.length)])
        }
    }
}
