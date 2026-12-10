import QtQuick
import qs.config

// A thick donut gauge with a geometric marker riding the end of the arc.
Item {
    id: root

    property real value: 0.42          // 0..1
    property color color: Theme.red
    property string label: "CPU"
    property string valueText: Math.round(value * 100) + "%"
    property string sub: ""
    property real thickness: Theme.cyber ? 9 : 14
    property string marker: "square"

    implicitWidth: 150
    implicitHeight: 150

    property real shown: value
    Behavior on shown { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 0.6 } }
    onShownChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()

    readonly property real r: Math.min(width, height) / 2 - thickness / 2 - 4
    readonly property real a0: Math.PI * 0.75
    readonly property real sweep: Math.PI * 1.5
    readonly property real aEnd: a0 + sweep * Math.max(0, Math.min(1, shown))

    Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const cx = width / 2, cy = height / 2
            if (Theme.cyber) {
                // segmented neon arc with a glow, plus a thin outer guide ring
                const segs = 44, gapA = 0.012
                const step = root.sweep / segs
                c.lineCap = "butt"
                for (let i = 0; i < segs; i++) {
                    const a = root.a0 + i * step
                    const lit = (i + 0.5) / segs <= root.shown
                    if (lit) {
                        c.strokeStyle = Theme.alpha(root.color, 0.25)
                        c.lineWidth = root.thickness + 8
                        c.beginPath(); c.arc(cx, cy, root.r, a + gapA, a + step - gapA); c.stroke()
                    }
                    c.strokeStyle = lit ? root.color : Theme.alpha(Theme.ink, 0.1)
                    c.lineWidth = root.thickness
                    c.beginPath(); c.arc(cx, cy, root.r, a + gapA, a + step - gapA); c.stroke()
                }
                c.strokeStyle = Theme.alpha(root.color, 0.45)
                c.lineWidth = 1
                c.beginPath(); c.arc(cx, cy, root.r + root.thickness / 2 + 6, root.a0, root.a0 + root.sweep); c.stroke()
                c.beginPath(); c.arc(cx, cy, root.r - root.thickness / 2 - 6, root.a0, root.a0 + root.sweep); c.stroke()
                return
            }
            // outline of the whole track (ink), then the track, then the value
            c.lineCap = "butt"
            c.strokeStyle = Theme.outline
            c.lineWidth = root.thickness + Theme.stroke * 2
            c.beginPath(); c.arc(cx, cy, root.r, root.a0, root.a0 + root.sweep); c.stroke()
            c.strokeStyle = Theme.surfaceAlt
            c.lineWidth = root.thickness
            c.beginPath(); c.arc(cx, cy, root.r, root.a0, root.a0 + root.sweep); c.stroke()
            if (root.shown > 0.002) {
                c.strokeStyle = root.color
                c.beginPath(); c.arc(cx, cy, root.r, root.a0, root.aEnd); c.stroke()
            }
            // quarter ticks
            c.strokeStyle = Theme.outline
            c.lineWidth = 2
            for (let i = 0; i <= 4; i++) {
                const a = root.a0 + root.sweep * i / 4
                const r1 = root.r - root.thickness / 2 - 4, r2 = r1 - 6
                c.beginPath()
                c.moveTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1)
                c.lineTo(cx + Math.cos(a) * r2, cy + Math.sin(a) * r2)
                c.stroke()
            }
        }
    }

    Geo {
        visible: !Theme.cyber
        kind: root.marker
        width: root.thickness + 10; height: width
        fill: Theme.surface
        stroke: Theme.outline
        strokeWidth: Theme.stroke
        x: root.width / 2 + Math.cos(root.aEnd) * root.r - width / 2
        y: root.height / 2 + Math.sin(root.aEnd) * root.r - height / 2
        rotation: root.aEnd * 180 / Math.PI
    }

    Column {
        anchors.centerIn: parent
        spacing: -2
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.valueText
            numeric: true
            weight: Font.Bold
            font.pixelSize: Math.round(root.r * 0.42)
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            caps: true
            weight: Font.DemiBold
            color: Theme.inkSoft
            font.pixelSize: Theme.size.xs
        }
    }

    Txt {
        visible: root.sub !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        text: root.sub
        color: Theme.inkSoft
        font.pixelSize: Theme.size.xs
        numeric: true
    }
}
