import QtQuick
import QtQuick.Shapes
import qs.config

// SENTINEL — OVERCLOCK's AI core. Rings of light around a watching eye.
// Moods: "idle", "happy", "busy", "sleepy", "surprised", "thinking".
// `load` (0..1) spins the rings faster; jump() fires a ping wave.
Item {
    id: root

    property string mood: "idle"
    property real s: 96
    property bool animated: true
    property real load: 0.2

    implicitWidth: s
    implicitHeight: s

    readonly property color tone: mood === "busy" ? Theme.danger : mood === "thinking" ? Theme.p.c2 : Theme.hero
    readonly property real energy: mood === "sleepy" ? 0.25 : mood === "thinking" ? 1.6 : mood === "busy" ? 1.8 : 0.5 + load
    readonly property real r: s / 2

    function jump() { ping.restart() }

    opacity: mood === "sleepy" ? 0.55 : 1
    Behavior on opacity { NumberAnimation { duration: 600 } }

    // ── ping wave ───────────────────────────────────────────────────────────
    Rectangle {
        id: wave
        anchors.centerIn: parent
        width: root.s * 0.5; height: width; radius: width / 2
        color: "transparent"
        border.color: root.tone
        border.width: 2
        opacity: 0
    }
    ParallelAnimation {
        id: ping
        NumberAnimation { target: wave; property: "width"; from: root.s * 0.4; to: root.s * 1.5; duration: 700; easing.type: Easing.OutCubic }
        NumberAnimation { target: wave; property: "opacity"; from: 0.9; to: 0; duration: 700 }
    }

    // ── outer dashed ring ───────────────────────────────────────────────────
    Shape {
        id: outer
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.alpha(root.tone, 0.65)
            strokeWidth: Math.max(1.5, root.s * 0.018)
            strokeStyle: ShapePath.DashLine
            dashPattern: [2, 3]
            PathAngleArc { centerX: root.r; centerY: root.r; radiusX: root.r * 0.95; radiusY: root.r * 0.95; startAngle: 0; sweepAngle: 360 }
        }
        RotationAnimation on rotation { running: root.animated; from: 0; to: 360; duration: 24000 / root.energy; loops: Animation.Infinite }
    }

    // ── load ticks: a dial that fills with CPU load ─────────────────────────
    Repeater {
        model: 36
        Rectangle {
            required property int index
            readonly property bool lit: index / 36 < root.load
            width: Math.max(1.5, root.s * 0.016)
            height: root.s * 0.07
            x: root.r - width / 2
            y: root.r * 0.18
            transformOrigin: Item.Center
            color: lit ? root.tone : Theme.alpha(Theme.ink, 0.12)
            transform: Rotation { origin.x: width / 2; origin.y: root.r - root.r * 0.18; angle: index * 10 }
        }
    }

    // ── counter-rotating arcs ───────────────────────────────────────────────
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.tone
            strokeWidth: Math.max(2, root.s * 0.03)
            capStyle: ShapePath.FlatCap
            PathAngleArc { centerX: root.r; centerY: root.r; radiusX: root.r * 0.62; radiusY: root.r * 0.62; startAngle: 0; sweepAngle: 110 }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.tone
            strokeWidth: Math.max(2, root.s * 0.03)
            capStyle: ShapePath.FlatCap
            PathAngleArc { centerX: root.r; centerY: root.r; radiusX: root.r * 0.62; radiusY: root.r * 0.62; startAngle: 180; sweepAngle: 110 }
        }
        RotationAnimation on rotation { running: root.animated; from: 360; to: 0; duration: 9000 / root.energy; loops: Animation.Infinite }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.alpha(Theme.p.c2, 0.8)
            strokeWidth: Math.max(1, root.s * 0.012)
            PathAngleArc { centerX: root.r; centerY: root.r; radiusX: root.r * 0.52; radiusY: root.r * 0.52; startAngle: 40; sweepAngle: 70 }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.alpha(Theme.p.c2, 0.8)
            strokeWidth: Math.max(1, root.s * 0.012)
            PathAngleArc { centerX: root.r; centerY: root.r; radiusX: root.r * 0.52; radiusY: root.r * 0.52; startAngle: 220; sweepAngle: 70 }
        }
        RotationAnimation on rotation { running: root.animated; from: 0; to: 360; duration: 6000 / root.energy; loops: Animation.Infinite }
    }

    // ── inner hexagon ───────────────────────────────────────────────────────
    Geo {
        anchors.centerIn: parent
        kind: "hex"
        width: root.s * 0.46; height: root.s * 0.4
        fill: Theme.alpha(root.tone, 0.08)
        stroke: Theme.alpha(root.tone, 0.85)
        strokeWidth: Math.max(1, root.s * 0.014)
        RotationAnimation on rotation { running: root.animated; from: 0; to: 360; duration: 30000 / root.energy; loops: Animation.Infinite }
    }

    // ── the eye ─────────────────────────────────────────────────────────────
    Item {
        id: eye
        anchors.centerIn: parent
        width: root.s * 0.26; height: width
        property real look: 0
        SequentialAnimation on look {
            running: root.animated && root.mood === "idle"
            loops: Animation.Infinite
            PauseAnimation { duration: 2600 }
            NumberAnimation { to: 1; duration: 260; easing.type: Easing.OutCubic }
            PauseAnimation { duration: 900 }
            NumberAnimation { to: -1; duration: 380; easing.type: Easing.InOutCubic }
            PauseAnimation { duration: 700 }
            NumberAnimation { to: 0; duration: 260 }
        }
        Rectangle { // glow halo
            anchors.centerIn: parent
            width: parent.width * 1.9; height: width; radius: width / 2
            color: Theme.alpha(root.tone, 0.16)
            SequentialAnimation on scale {
                running: root.animated
                loops: Animation.Infinite
                NumberAnimation { to: 1.18; duration: 1100 / root.energy; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.0; duration: 1100 / root.energy; easing.type: Easing.InOutSine }
            }
        }
        Rectangle { // iris
            anchors.centerIn: parent
            width: parent.width
            height: root.mood === "sleepy" ? parent.width * 0.22 : root.mood === "surprised" ? parent.width * 1.1 : parent.width
            radius: width / 2
            color: Theme.alpha(root.tone, 0.35)
            border.color: root.tone
            border.width: Math.max(1.5, root.s * 0.02)
            Behavior on height { NumberAnimation { duration: 260 } }
        }
        Rectangle { // pupil
            visible: root.mood !== "sleepy"
            width: parent.width * (root.mood === "surprised" ? 0.24 : 0.38); height: width; radius: width / 2
            x: (parent.width - width) / 2 + eye.look * parent.width * 0.18
            y: (parent.height - height) / 2
            color: Theme.ink
            Behavior on width { NumberAnimation { duration: 200 } }
        }
    }

    // ── "thinking": a scan beam sweeping round ──────────────────────────────
    Shape {
        anchors.fill: parent
        visible: root.mood === "thinking"
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: ConicalGradient {
                centerX: root.r; centerY: root.r; angle: 0
                GradientStop { position: 0.0; color: Theme.alpha(Theme.p.c2, 0.45) }
                GradientStop { position: 0.12; color: Theme.alpha(Theme.p.c2, 0.0) }
                GradientStop { position: 1.0; color: Theme.alpha(Theme.p.c2, 0.0) }
            }
            PathAngleArc { centerX: root.r; centerY: root.r; radiusX: root.r * 0.9; radiusY: root.r * 0.9; startAngle: 0; sweepAngle: 360; moveToStart: true }
        }
        RotationAnimation on rotation { running: root.animated && root.mood === "thinking"; from: 0; to: 360; duration: 1400; loops: Animation.Infinite }
    }
}
