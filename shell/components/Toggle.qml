import QtQuick
import qs.config

// A chunky switch. Off: an ink square on the left. On: the square rolls to
// the right and becomes a coloured circle.
Item {
    id: root

    property bool checked: false
    property color onColor: Theme.hero
    signal toggled(bool checked)

    implicitWidth: 58
    implicitHeight: 32

    Rectangle {
        id: track
        anchors.fill: parent
        color: root.checked ? Theme.alpha(root.onColor, 0.22) : Theme.surfaceAlt
        border.color: Theme.outline
        border.width: Theme.stroke
        Behavior on color { ColorAnimation { duration: Theme.med } }
    }

    Rectangle {
        id: knob
        width: root.height - 12
        height: width
        y: 6
        x: root.checked ? root.width - width - 6 : 6
        radius: root.checked ? width / 2 : 0
        rotation: root.checked ? 180 : 0
        color: root.checked ? root.onColor : Theme.ink
        border.color: Theme.outline
        border.width: root.checked ? 2 : 0
        antialiasing: true

        Behavior on x { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.4 } }
        Behavior on radius { NumberAnimation { duration: Theme.med } }
        Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
        Behavior on color { ColorAnimation { duration: Theme.med } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: { root.checked = !root.checked; root.toggled(root.checked) }
    }
}
