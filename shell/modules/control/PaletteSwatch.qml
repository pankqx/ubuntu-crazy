import QtQuick
import qs.config
import qs.components

// One palette as a tiny printed card: three stripes and a circle.
Item {
    id: root
    property string key: "primary"
    readonly property var pal: Theme.palettes[key]
    readonly property bool current: Settings.palette === key
    implicitWidth: 92
    implicitHeight: 70

    Rectangle { x: 4; y: 4; width: parent.width - 4; height: parent.height - 4; color: Theme.shadow; visible: root.current }
    Rectangle {
        id: card
        width: parent.width - 4; height: parent.height - 4
        y: root.current ? -2 : 0
        color: Theme.surface
        border.color: Theme.outline
        border.width: root.current ? Theme.stroke + 1 : 2
        clip: true
        Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }
        Row {
            anchors.fill: parent
            anchors.margins: 3
            Repeater {
                model: [root.pal.c1, root.pal.c2, root.pal.c3]
                Rectangle { required property var modelData; width: (card.width - 6) / 3; height: card.height - 22; color: modelData }
            }
        }
        Rectangle {
            width: 22; height: 22; radius: 11
            x: card.width - 30; y: card.height - 42
            color: root.pal.c4
            border.color: Theme.outline; border.width: 2
        }
        Txt {
            x: 6
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            text: root.pal.name
            font.pixelSize: Theme.size.xs
            weight: root.current ? Font.Bold : Font.Medium
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Settings.palette = root.key
    }
}
