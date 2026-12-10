import QtQuick
import QtQuick.Shapes
import qs.config
import qs.components
import qs.services

// REACTOR — the machine's heart. Segmented rings counter-rotate around a hex
// core; the core breathes faster and the rings spin harder as CPU load rises.
Item {
    id: root
    property int seed: 7
    property bool animated: true

    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property real rad: Math.min(width, height) * 0.36
    readonly property real load: Math.max(0.05, Stats.cpu)

    Rectangle { anchors.fill: parent; color: Theme.bg }

    // radial floor glow
    Rectangle {
        x: root.cx - root.rad * 1.6; y: root.cy - root.rad * 1.6
        width: root.rad * 3.2; height: width; radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: Theme.alpha(Theme.hero, 0.05) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
    // perspective floor grid
    Canvas {
        id: floor
        anchors.fill: parent
        Connections { target: Theme; function onNeonKeyChanged() { floor.requestPaint() } }
        onWidthChanged: requestPaint()
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const hy = height * 0.62
            c.strokeStyle = Theme.alpha(Theme.hero, 0.1)
            c.lineWidth = 1
            for (let i = -20; i <= 20; i++) {
                c.beginPath(); c.moveTo(width / 2 + i * 22, hy); c.lineTo(width / 2 + i * 220, height); c.stroke()
            }
            for (let k = 0; k < 14; k++) {
                const y = hy + Math.pow(k / 14, 2) * (height - hy)
                c.beginPath(); c.moveTo(0, y); c.lineTo(width, y); c.stroke()
            }
        }
    }

    // rings: [radius fraction, segments, gap deg, width, direction, colour index]
    Repeater {
        model: [
            [1.00, 48, 2.5, 3, 1, 0],
            [0.88, 12, 9, 10, -1, 0],
            [0.74, 3, 30, 4, 1, 1],
            [0.62, 24, 4, 14, -1, 2],
            [0.50, 6, 14, 3, 1, 0],
            [0.40, 60, 2, 6, -1, 3]
        ]
        Shape {
            id: ring
            required property var modelData
            required property int index
            readonly property real r: root.rad * modelData[0]
            x: root.cx - r; y: root.cy - r
            width: r * 2; height: r * 2
            preferredRendererType: Shape.CurveRenderer
            property real spin: 0
            rotation: spin
            NumberAnimation on spin {
                running: root.animated
                from: 0; to: 360 * ring.modelData[4]
                duration: (26000 + ring.index * 7000) / (0.6 + root.load * 2.4)
                loops: Animation.Infinite
            }
            readonly property color col: Theme.accent(modelData[5])
            // one dashed circle = a ring of segments (dash units are stroke widths)
            readonly property real circ: 2 * Math.PI * (r - modelData[3] / 2)
            readonly property real seg: circ / modelData[1]
            readonly property real gap: circ * modelData[2] / 360
            ShapePath {
                fillColor: "transparent"
                strokeColor: Theme.alpha(ring.col, ring.index === 1 ? 0.85 : 0.55)
                strokeWidth: ring.modelData[3]
                strokeStyle: ShapePath.DashLine
                dashPattern: [Math.max(0.1, (ring.seg - ring.gap) / ring.modelData[3]), ring.gap / ring.modelData[3]]
                capStyle: ShapePath.FlatCap
                PathAngleArc {
                    centerX: ring.r; centerY: ring.r
                    radiusX: ring.r - ring.modelData[3] / 2; radiusY: radiusX
                    startAngle: 0; sweepAngle: 360
                    moveToStart: true
                }
            }
        }
    }

    // the core
    Item {
        id: core
        x: root.cx; y: root.cy
        property real beat: 0
        SequentialAnimation on beat {
            running: root.animated
            loops: Animation.Infinite
            NumberAnimation { from: 0; to: 1; duration: 1400 - root.load * 900; easing.type: Easing.OutCubic }
            NumberAnimation { from: 1; to: 0; duration: 1400 - root.load * 900; easing.type: Easing.InCubic }
        }
        Repeater {
            model: 3
            Geo {
                required property int index
                readonly property real s: root.rad * (0.3 - index * 0.07) * (1 + core.beat * 0.06)
                kind: "hex"
                x: -s / 2; y: -s / 2
                width: s; height: s
                fill: index === 2 ? Theme.hero : "transparent"
                stroke: Theme.hero
                strokeWidth: index === 2 ? 0 : 2
                opacity: index === 2 ? 0.6 + core.beat * 0.4 : 0.8
                rotation: index * 30
            }
        }
        Rectangle {
            x: -width / 2; y: -height / 2
            width: root.rad * 0.5 * (1 + core.beat * 0.4); height: width; radius: width / 2
            color: "transparent"
            border.color: Theme.alpha(Theme.hero, 0.5 * (1 - core.beat))
            border.width: 2
        }
        Txt {
            x: -width / 2
            y: root.rad * 0.12
            text: Math.round(root.load * 100) + "%"
            numeric: true
            font.pixelSize: 13
            weight: Font.Bold
            color: Theme.ink
            style: Text.Outline; styleColor: Theme.bg
        }
    }

    // readouts at the four compass points
    Repeater {
        model: [
            { a: -90, t: "CORE LOAD", v: () => Math.round(Stats.cpu * 100) + "%" },
            { a: 0,   t: "MEMORY",    v: () => Math.round(Stats.mem.pct * 100) + "%" },
            { a: 90,  t: "GPU",       v: () => Math.round(Stats.gpu * 100) + "%" },
            { a: 180, t: "THERMAL",   v: () => (Stats.temps.cpu ? Math.round(Stats.temps.cpu) + "°C" : "--") }
        ]
        Column {
            required property var modelData
            readonly property real d: root.rad * 1.18
            x: root.cx + Math.cos(modelData.a * Math.PI / 180) * d - (modelData.a === 180 ? width : modelData.a === 0 ? 0 : width / 2)
            y: root.cy + Math.sin(modelData.a * Math.PI / 180) * d - (modelData.a === -90 ? height : modelData.a === 90 ? 0 : height / 2)
            spacing: 2
            Txt { text: parent.modelData.t; caps: true; font.pixelSize: 11; color: Theme.inkSoft }
            Txt { text: parent.modelData.v(); numeric: true; font.pixelSize: 20; weight: Font.Bold; color: Theme.hero }
        }
    }

    CyberFrame { anchors.fill: parent; animated: root.animated; label: "REACTOR" }
}
