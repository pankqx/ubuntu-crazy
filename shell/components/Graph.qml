import QtQuick
import qs.config

// History graph. style "area" draws a stepped skyline; "blocks" draws the
// history as stacked squares, like a punched card.
Item {
    id: root

    property var values: []             // numbers 0..1, oldest first
    property var values2: []            // optional second series (drawn as a line)
    property color color: Theme.blue
    property color color2: Theme.red
    property string style: "area"
    property int capacity: 60
    property bool framed: true

    implicitWidth: 300
    implicitHeight: 100

    onValuesChanged: canvas.requestPaint()
    onValues2Changed: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()
    onStyleChanged: canvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        visible: root.framed
        color: Theme.surfaceSunk
        border.color: Theme.cyber ? Theme.line : Theme.outline
        border.width: Theme.stroke
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        anchors.margins: root.framed ? Theme.stroke + 2 : 0
        renderStrategy: Canvas.Cooperative
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const w = width, h = height
            // faint grid
            c.strokeStyle = Theme.cyber ? Theme.line : Theme.alpha(Theme.ink, 0.08)
            c.lineWidth = 1
            for (let i = 1; i < 4; i++) { c.beginPath(); c.moveTo(0, h * i / 4); c.lineTo(w, h * i / 4); c.stroke() }

            const vals = root.values || []
            const n = root.capacity
            const step = w / n
            const off = n - vals.length
            if (root.style === "blocks") {
                const rows = 8
                const cell = h / rows
                for (let i = 0; i < vals.length; i++) {
                    const filled = Math.round(Math.max(0, Math.min(1, vals[i])) * rows)
                    for (let r = 0; r < filled; r++) {
                        c.fillStyle = r >= rows - 2 ? Theme.red : (r >= rows - 4 ? Theme.yellow : root.color)
                        c.fillRect((off + i) * step + 1, h - (r + 1) * cell + 1, step - 2, cell - 2)
                    }
                }
            } else if (vals.length > 0) {
                c.beginPath()
                c.moveTo(off * step, h)
                for (let i = 0; i < vals.length; i++) {
                    const y = h - Math.max(0, Math.min(1, vals[i])) * (h - 4)
                    c.lineTo((off + i) * step, y)
                    c.lineTo((off + i + 1) * step, y)
                }
                c.lineTo(w, h)
                c.closePath()
                if (Theme.cyber) {
                    // neon: a fading glass fill under a bright edge
                    const g = c.createLinearGradient(0, 0, 0, h)
                    g.addColorStop(0, Theme.alpha(root.color, 0.42))
                    g.addColorStop(1, Theme.alpha(root.color, 0.03))
                    c.fillStyle = g
                    c.fill()
                    c.strokeStyle = Theme.alpha(root.color, 0.25)
                    c.lineWidth = 5
                    c.stroke()
                    c.strokeStyle = root.color
                    c.lineWidth = 1.5
                    c.stroke()
                } else {
                    c.fillStyle = Theme.alpha(root.color, 0.85)
                    c.fill()
                    c.strokeStyle = Theme.outline
                    c.lineWidth = 2
                    c.stroke()
                }
            }
            const v2 = root.values2 || []
            if (v2.length > 1) {
                const off2 = n - v2.length
                c.beginPath()
                for (let i = 0; i < v2.length; i++) {
                    const x = (off2 + i + 0.5) * step
                    const y = h - Math.max(0, Math.min(1, v2[i])) * (h - 4)
                    if (i === 0) c.moveTo(x, y); else c.lineTo(x, y)
                }
                c.strokeStyle = root.color2
                c.lineWidth = Theme.cyber ? 1.5 : 3
                c.stroke()
            }
        }
    }
}
