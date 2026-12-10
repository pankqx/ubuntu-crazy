import QtQuick
import qs.config
import qs.components

// The Roamsa mark: ■ ● ▲. Click to open the launcher. The shapes juggle
// themselves when you hover.
Item {
    id: root
    signal clicked()
    property bool open: false
    implicitWidth: 64
    implicitHeight: 34

    readonly property bool hot: mouse.containsMouse || open

    // OVERCLOCK mark: a hex with a core that spins up on hover
    Item {
        visible: Theme.cyber
        anchors.centerIn: parent
        width: 30; height: 26
        Geo { anchors.fill: parent; kind: "hex"; fill: root.hot ? Theme.alpha(Theme.hero, 0.2) : "transparent"; stroke: Theme.hero; strokeWidth: 1.5 }
        Geo {
            anchors.centerIn: parent
            width: 12; height: 10
            kind: "hex"
            fill: Theme.hero
            rotation: root.hot ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }
        }
    }

    Row {
        visible: !Theme.cyber
        anchors.centerIn: parent
        spacing: 3
        Repeater {
            model: ["square", "circle", "triangle"]
            Geo {
                required property string modelData
                required property int index
                kind: modelData
                width: 16; height: 16
                fill: Theme.accent(index)
                stroke: Theme.outline
                strokeWidth: 2
                y: root.hot ? (index === 1 ? -5 : 3) : 0
                rotation: root.hot ? (index === 0 ? 45 : index === 2 ? 180 : 0) : 0
                scale: root.open && index === 1 ? 1.25 : 1
                Behavior on y { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 2 } }
                Behavior on rotation { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
                Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
            }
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
