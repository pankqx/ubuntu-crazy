import QtQuick
import qs.config
import qs.components

// CIRCUIT — a generated PCB: traces routed on a 45° grid, vias, chip pads,
// and packets of light racing along the traces.
Item {
    id: root
    property int seed: 7
    property bool animated: true

    readonly property int g: 24           // routing grid
    property var traces: []               // [{pts:[[x,y]...], len, hot}]

    function rnd(s) { let x = Math.sin(s * 9301 + 49297) * 233280; return x - Math.floor(x) }

    function route() {
        const cols = Math.ceil(width / g), rows = Math.ceil(height / g)
        if (cols < 4 || rows < 4) return
        const out = []
        let k = seed * 101
        const N = Math.round(cols * rows / 26)
        for (let i = 0; i < N; i++) {
            let x = Math.floor(rnd(k++) * cols), y = Math.floor(rnd(k++) * rows)
            let dir = Math.floor(rnd(k++) * 8)
            const pts = [[x * g, y * g]]
            let len = 0
            const steps = 3 + Math.floor(rnd(k++) * 7)
            for (let s = 0; s < steps; s++) {
                const run = 2 + Math.floor(rnd(k++) * 6)
                const dx = [1, 1, 0, -1, -1, -1, 0, 1][dir], dy = [0, 1, 1, 1, 0, -1, -1, -1][dir]
                x += dx * run; y += dy * run
                if (x < 0 || y < 0 || x > cols || y > rows) break
                pts.push([x * g, y * g])
                len += run * g * (dx && dy ? 1.414 : 1)
                // traces bend by 45° only, like a real board
                dir = (dir + (rnd(k++) < 0.5 ? 1 : 7)) % 8
            }
            if (pts.length > 1) out.push({ pts: pts, len: len, hot: rnd(k++) < 0.22 })
        }
        traces = out
        board.requestPaint()
    }
    onWidthChanged: route()
    onHeightChanged: route()
    onSeedChanged: route()
    Component.onCompleted: route()

    Rectangle { anchors.fill: parent; color: Theme.bg }

    Canvas {
        id: board
        anchors.fill: parent
        Connections { target: Theme; function onNeonKeyChanged() { board.requestPaint() } }
        onPaint: {
            const c = getContext("2d")
            c.reset()
            // faint dot grid
            c.fillStyle = Theme.alpha(Theme.hero, 0.07)
            for (let x = 0; x < width; x += root.g * 2)
                for (let y = 0; y < height; y += root.g * 2) c.fillRect(x, y, 2, 2)
            c.lineCap = "square"
            c.lineJoin = "miter"
            for (const t of root.traces) {
                c.strokeStyle = t.hot ? Theme.alpha(Theme.hero, 0.45) : Theme.alpha(Theme.hero, 0.16)
                c.lineWidth = t.hot ? 2 : 1.4
                c.beginPath()
                c.moveTo(t.pts[0][0], t.pts[0][1])
                for (let i = 1; i < t.pts.length; i++) c.lineTo(t.pts[i][0], t.pts[i][1])
                c.stroke()
                // vias at both ends
                for (const e of [t.pts[0], t.pts[t.pts.length - 1]]) {
                    c.beginPath()
                    c.arc(e[0], e[1], 4, 0, Math.PI * 2)
                    c.fillStyle = Theme.bg
                    c.fill()
                    c.lineWidth = 1.5
                    c.stroke()
                }
            }
        }
    }

    // a few "chips" with pins and a part number
    Repeater {
        model: 4
        Item {
            id: chip
            required property int index
            readonly property real w: 90 + root.rnd(root.seed + index * 7) * 110
            readonly property real h: 60 + root.rnd(root.seed + index * 13) * 70
            // one chip per quadrant, jittered, so they never pile up
            readonly property real qx: (index % 2) * root.width / 2
            readonly property real qy: Math.floor(index / 2) * root.height / 2
            x: Math.round((qx + 60 + root.rnd(root.seed * 3 + index * 5) * (root.width / 2 - w - 120)) / root.g) * root.g
            y: Math.round((qy + 80 + root.rnd(root.seed * 5 + index * 11) * (root.height / 2 - h - 160)) / root.g) * root.g
            width: w; height: h
            ChamferRect {
                anchors.fill: parent
                fill: Theme.surface
                stroke: Theme.alpha(Theme.hero, 0.5)
                cut: 10
                brackets: false
                scanlines: false
            }
            Repeater {
                model: Math.floor(chip.w / 14)
                Rectangle { required property int index; x: 10 + index * 14; y: -6; width: 5; height: 6; color: Theme.alpha(Theme.hero, 0.45) }
            }
            Repeater {
                model: Math.floor(chip.w / 14)
                Rectangle { required property int index; x: 10 + index * 14; y: chip.h; width: 5; height: 6; color: Theme.alpha(Theme.hero, 0.45) }
            }
            Txt {
                anchors.centerIn: parent
                text: ["RX-" + (7000 + chip.index * 311), "OC/" + (chip.index + 1) + "G", "SNTL-" + chip.index, "CORE " + (chip.index + 4) * 2][chip.index % 4]
                numeric: true
                font.pixelSize: 11
                color: Theme.alpha(Theme.hero, 0.8)
            }
        }
    }

    // packets: light pulses that run along the hot traces
    Repeater {
        model: root.animated ? Math.min(14, root.traces.filter(t => t.hot).length) : 0
        Rectangle {
            id: pkt
            required property int index
            readonly property var trace: root.traces.filter(t => t.hot)[index]
            property real t: 0
            width: 7; height: 7; radius: 1
            color: index % 5 === 0 ? Theme.p.c2 : Theme.hero
            readonly property var pos: {
                if (!trace) return [0, 0]
                let d = t * trace.len
                const p = trace.pts
                for (let i = 1; i < p.length; i++) {
                    const sl = Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1])
                    if (d <= sl) {
                        const f = d / sl
                        return [p[i - 1][0] + (p[i][0] - p[i - 1][0]) * f, p[i - 1][1] + (p[i][1] - p[i - 1][1]) * f]
                    }
                    d -= sl
                }
                return p[p.length - 1]
            }
            x: pos[0] - 3.5
            y: pos[1] - 3.5
            Rectangle { anchors.centerIn: parent; width: 19; height: 19; radius: 10; color: Theme.alpha(pkt.color, 0.25) }
            SequentialAnimation on t {
                loops: Animation.Infinite
                PauseAnimation { duration: (pkt.index * 733) % 2600 }
                NumberAnimation { from: 0; to: 1; duration: pkt.trace ? Math.max(1400, pkt.trace.len * 7) : 2000; easing.type: Easing.InOutSine }
                PauseAnimation { duration: 600 }
            }
        }
    }

    CyberFrame { anchors.fill: parent; animated: root.animated; label: "CIRCUIT" }
}
