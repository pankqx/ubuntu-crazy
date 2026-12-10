import QtQuick
import qs.config

// The signature Roamsa surface.
//   Bauhaus Play: flat panel, thick ink outline, hard un-blurred offset shadow
//   OVERCLOCK:    cut-corner panel, hairline neon edge, glow, corner brackets
// Children go inside `content` and sit above the background.
Item {
    id: root

    property color color: Theme.surface
    property color outlineColor: Theme.outline
    property real outline: Theme.stroke
    property int lift: Theme.lift
    property int radius: Theme.radius
    property bool pressed: false
    property bool hovered: false
    property color accent: Theme.hero
    // how far the panel sinks into its shadow when pressed (toy-button feel)
    readonly property int sink: Theme.cyber ? 0 : (pressed ? lift : (hovered ? -1 : 0))
    default property alias content: face.data
    property alias face: face

    implicitWidth: 120
    implicitHeight: 48

    // ── Bauhaus ─────────────────────────────────────────────────────────────
    Rectangle {
        id: shadowBlock
        visible: !Theme.cyber && root.lift > 0
        x: root.lift
        y: root.lift
        width: root.width - root.lift
        height: root.height - root.lift
        radius: root.radius
        color: Theme.shadow
    }

    // ── OVERCLOCK ───────────────────────────────────────────────────────────
    ChamferRect {
        visible: Theme.cyber
        anchors.fill: parent
        fill: Theme.alpha(root.color, root.pressed ? 1 : 0.9)
        hot: root.hovered || root.pressed
        accent: root.accent
        Behavior on fill { ColorAnimation { duration: Theme.fast } }
    }

    Rectangle {
        id: face
        x: Math.max(0, root.sink)
        y: Math.max(0, root.sink)
        width: root.width - root.lift
        height: root.height - root.lift
        radius: root.radius
        color: Theme.cyber ? "transparent" : root.color
        border.color: Theme.cyber ? "transparent" : root.outlineColor
        border.width: Theme.cyber ? 0 : root.outline
        antialiasing: true
        transform: Translate { y: root.sink < 0 ? root.sink : 0 }

        Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on color { ColorAnimation { duration: Theme.med } }
    }
}
