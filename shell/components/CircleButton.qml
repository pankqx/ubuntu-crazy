import QtQuick
import qs.config

// Round icon button with a hard shadow. Spins a little when hovered.
Item {
    id: root

    property string icon: "circle"
    property color tint: Theme.surface
    property bool active: false
    property color activeColor: Theme.hero
    property int diameter: 40
    property string tooltip: ""
    signal clicked()

    implicitWidth: diameter + 3
    implicitHeight: diameter + 3

    Rectangle {
        visible: !Theme.cyber
        x: 3; y: 3
        width: root.diameter; height: root.diameter
        radius: width / 2
        color: Theme.shadow
    }

    // OVERCLOCK: a hexagon with a neon edge
    Geo {
        visible: Theme.cyber
        kind: "hex"
        width: root.diameter * 1.12; height: root.diameter
        x: -root.diameter * 0.06
        fill: root.active ? root.activeColor : (mouse.containsMouse ? Theme.alpha(root.activeColor, 0.2) : Theme.alpha(Theme.surface, 0.9))
        stroke: root.active || mouse.containsMouse ? root.activeColor : Theme.outline
        strokeWidth: 1.5
        Behavior on fill { ColorAnimation { duration: Theme.fast } }
    }

    Rectangle {
        id: face
        width: root.diameter; height: root.diameter
        radius: width / 2
        x: mouse.pressed ? 3 : 0
        y: mouse.pressed ? 3 : 0
        color: Theme.cyber ? "transparent" : root.active ? root.activeColor : (mouse.containsMouse ? Theme.surfaceAlt : root.tint)
        border.color: Theme.cyber ? "transparent" : Theme.outline
        border.width: Theme.cyber ? 0 : Theme.stroke
        antialiasing: true
        Behavior on x { NumberAnimation { duration: 90 } }
        Behavior on y { NumberAnimation { duration: 90 } }
        Behavior on color { ColorAnimation { duration: Theme.fast } }

        Glyph {
            anchors.centerIn: parent
            name: root.icon
            size: root.diameter * 0.5
            color: root.active ? Theme.onColor(root.activeColor) : Theme.ink
            rotation: mouse.containsMouse ? 12 : 0
            Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 3 } }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
