import QtQuick
import QtQuick.Shapes
import qs.config
import qs.components
import qs.services

// HEX RADAR — a hexagon mesh with a sweeping radar. Blips appear where the
// beam passes; a pulse wave rolls out every few seconds.
Item {
    id: root
    property int seed: 7
    property bool animated: true

    readonly property real cx: width * 0.66
    readonly property real cy: height * 0.48
    readonly property real rad: Math.min(width, height) * 0.42

    Rectangle { anchors.fill: parent; color: Theme.bg }

    // hex mesh (drawn once)
    Canvas {
        id: mesh
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections { target: Theme; function onNeonKeyChanged() { mesh.requestPaint() } }
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const s = 34, hw = s * Math.sqrt(3) / 2
            c.lineWidth = 1
            for (let row = -1; row * s * 1.5 < height + s; row++) {
                for (let col = -1; col * hw * 2 < width + hw * 2; col++) {
                    const x = col * hw * 2 + (row % 2 ? hw : 0)
                    const y = row * s * 1.5
                    const d = Math.hypot(x - root.cx, y - root.cy) / root.rad
                    const a = Math.max(0.025, 0.13 - d * 0.06)
                    c.strokeStyle = Theme.alpha(Theme.hero, a)
                    c.beginPath()
                    for (let k = 0; k < 6; k++) {
                        const ang = Math.PI / 3 * k + Math.PI / 6
                        const px = x + s * Math.cos(ang), py = y + s * Math.sin(ang)
                        if (k === 0) c.moveTo(px, py); else c.lineTo(px, py)
                    }
                    c.closePath()
                    c.stroke()
                }
            }
        }
    }

    // radar rings + crosshair
    Repeater {
        model: 5
        Rectangle {
            required property int index
            readonly property real d: root.rad * 2 * (index + 1) / 5
            x: root.cx - d / 2; y: root.cy - d / 2
            width: d; height: d; radius: d / 2
            color: "transparent"
            border.color: Theme.alpha(Theme.hero, index === 4 ? 0.5 : 0.18)
            border.width: index === 4 ? 2 : 1
        }
    }
    Rectangle { x: root.cx - root.rad; y: root.cy; width: root.rad * 2; height: 1; color: Theme.alpha(Theme.hero, 0.2) }
    Rectangle { x: root.cx; y: root.cy - root.rad; width: 1; height: root.rad * 2; color: Theme.alpha(Theme.hero, 0.2) }
    // degree ticks around the edge
    Repeater {
        model: 72
        Rectangle {
            required property int index
            width: 1; height: index % 6 === 0 ? 14 : 6
            x: root.cx; y: root.cy - root.rad - height - 4
            color: Theme.alpha(Theme.hero, index % 6 === 0 ? 0.6 : 0.3)
            transform: Rotation { origin.x: 0; origin.y: root.rad + 4 + (index % 6 === 0 ? 14 : 6); angle: index * 5 }
        }
    }

    // the sweep
    Shape {
        id: sweep
        x: root.cx - root.rad; y: root.cy - root.rad
        width: root.rad * 2; height: root.rad * 2
        preferredRendererType: Shape.CurveRenderer
        property real angle: 0
        rotation: angle
        NumberAnimation on angle { from: 0; to: 360; duration: 6000; loops: Animation.Infinite; running: root.animated }
        ShapePath {
            strokeColor: "transparent"
            fillGradient: ConicalGradient {
                centerX: root.rad; centerY: root.rad; angle: 0
                GradientStop { position: 0.0; color: Theme.alpha(Theme.hero, 0.5) }
                GradientStop { position: 0.08; color: Theme.alpha(Theme.hero, 0.12) }
                GradientStop { position: 0.2; color: Theme.alpha(Theme.hero, 0.0) }
                GradientStop { position: 1.0; color: Theme.alpha(Theme.hero, 0.0) }
            }
            PathAngleArc { centerX: root.rad; centerY: root.rad; radiusX: root.rad; radiusY: root.rad; startAngle: 0; sweepAngle: 360; moveToStart: true }
        }
        Rectangle { x: root.rad; y: root.rad - 1; width: root.rad; height: 2; color: Theme.hero; opacity: 0.9 }
    }

    // blips: each lights up when the beam passes its angle
    Repeater {
        model: 9
        Item {
            id: blip
            required property int index
            readonly property real ang: (index * 137.5 + root.seed * 31) % 360
            readonly property real dist: 0.25 + ((index * 0.37 + root.seed * 0.13) % 0.7)
            x: root.cx + Math.cos(ang * Math.PI / 180) * root.rad * dist
            y: root.cy + Math.sin(ang * Math.PI / 180) * root.rad * dist
            readonly property real since: ((sweep.angle - ang) % 360 + 360) % 360
            opacity: Math.max(0, 1 - since / 300)
            Rectangle { x: -5; y: -5; width: 10; height: 10; radius: 5; color: index % 4 === 0 ? Theme.danger : Theme.hero }
            Rectangle { x: -12; y: -12; width: 24; height: 24; radius: 12; color: "transparent"; border.color: Theme.alpha(Theme.hero, 0.6); border.width: 1 }
            Txt {
                x: 14; y: -8
                text: "TRK-" + (0x3A0 + blip.index * 17).toString(16).toUpperCase() + "  " + Math.round(blip.dist * 1000) + "m"
                numeric: true
                font.pixelSize: 10
                color: Theme.alpha(Theme.ink, 0.8)
            }
        }
    }

    // pulse wave every few seconds
    Rectangle {
        id: pulse
        x: root.cx - width / 2; y: root.cy - height / 2
        width: 10; height: width; radius: width / 2
        color: "transparent"
        border.color: Theme.hero
        border.width: 2
        opacity: 0
        SequentialAnimation {
            running: root.animated
            loops: Animation.Infinite
            ParallelAnimation {
                NumberAnimation { target: pulse; property: "width"; from: 10; to: root.rad * 2; duration: 2600; easing.type: Easing.OutCubic }
                NumberAnimation { target: pulse; property: "opacity"; from: 0.8; to: 0; duration: 2600 }
            }
            PauseAnimation { duration: 2400 }
        }
    }

    // live readout next to the radar
    Column {
        x: root.cx + root.rad + 30
        y: root.cy - root.rad * 0.6
        spacing: 6
        visible: x + 200 < root.width
        Repeater {
            model: [
                "SWEEP     " + Math.round(sweep.angle).toString().padStart(3, "0") + "°",
                "CPU LOAD  " + Math.round(Stats.cpu * 100) + "%",
                "MEM       " + Math.round(Stats.mem.pct * 100) + "%",
                "NET ↓     " + Stats.rate(Stats.net.rx),
                "NET ↑     " + Stats.rate(Stats.net.tx),
                "UPTIME    " + Stats.duration(Stats.uptime)
            ]
            Txt { required property string modelData; text: modelData; numeric: true; font.pixelSize: 12; color: Theme.alpha(Theme.ink, 0.75) }
        }
    }

    CyberFrame { anchors.fill: parent; animated: root.animated; label: "HEX RADAR" }
}
