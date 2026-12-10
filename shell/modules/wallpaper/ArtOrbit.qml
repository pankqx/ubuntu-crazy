import QtQuick
import qs.config
import qs.components

// "Orbit" — a nod to Kandinsky's Several Circles: discs of every size drifting
// on slow orbits, crossed by thin ink lines.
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

    readonly property var discs: {
        const r = rng(seed * 31 + 3)
        const out = []
        for (let i = 0; i < 16; i++) {
            const big = i < 3
            out.push({
                cx: 0.1 + r() * 0.8, cy: 0.12 + r() * 0.76,
                size: big ? 0.22 + r() * 0.16 : 0.03 + r() * 0.1,
                color: Math.floor(r() * 4),
                ring: r() < 0.35,
                orbit: 0.01 + r() * 0.04,
                speed: 0.6 + r() * 1.4,
                phase: r() * Math.PI * 2
            })
        }
        return out
    }
    readonly property var lines: {
        const r = rng(seed * 17 + 9)
        const out = []
        for (let i = 0; i < 5; i++)
            out.push({ x: r(), y: r(), len: 0.25 + r() * 0.5, angle: -40 + r() * 80, w: 2 + Math.floor(r() * 5) })
        return out
    }

    property real t: 0
    NumberAnimation on t { from: 0; to: Math.PI * 2; duration: Theme.drift * 4; loops: Animation.Infinite; running: root.animated }

    Rectangle { anchors.fill: parent; color: Theme.dark ? Theme.bg : "#ECE8DF" }

    // the ground: a big soft-colored field, like the dark field in the painting
    Rectangle {
        width: Math.min(root.width, root.height) * 0.92; height: width
        radius: width / 2
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.width * 0.12
        color: Theme.dark ? "#1E2028" : "#16171C"
    }

    Repeater {
        model: root.lines
        Rectangle {
            required property var modelData
            x: modelData.x * root.width; y: modelData.y * root.height
            width: modelData.len * root.width; height: modelData.w
            rotation: modelData.angle
            color: Theme.dark ? Theme.ink : Theme.outline
            antialiasing: true
        }
    }

    Repeater {
        model: root.discs
        Rectangle {
            required property var modelData
            readonly property real d: modelData.size * Math.min(root.width, root.height)
            readonly property real a: root.t * modelData.speed + modelData.phase
            width: d; height: d; radius: d / 2
            x: (modelData.cx + Math.cos(a) * modelData.orbit) * root.width - d / 2
            y: (modelData.cy + Math.sin(a) * modelData.orbit) * root.height - d / 2
            color: Theme.alpha(Theme.accent(modelData.color), 0.92)
            border.color: modelData.ring ? Theme.outline : "transparent"
            border.width: modelData.ring ? Math.max(3, d * 0.05) : 0
            antialiasing: true

            // a little inner disc on the larger ones
            Rectangle {
                visible: parent.d > 120
                width: parent.d * 0.38; height: width; radius: width / 2
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: parent.d * 0.12
                color: Theme.accent(parent.modelData.color + 2)
            }
        }
    }
}
