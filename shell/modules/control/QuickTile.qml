import QtQuick
import qs.config
import qs.components

// A big square toggle for the control centre (Wi-Fi, Bluetooth, DND...).
Item {
    id: root
    property string icon: "circle"
    property string label: ""
    property string sub: ""
    property bool on: false
    property color tone: Theme.hero
    property string shape: "circle"
    signal clicked()
    signal secondary()

    implicitWidth: 120
    implicitHeight: 96

    Rectangle { x: 4; y: 4; width: parent.width - 4; height: parent.height - 4; color: Theme.shadow }
    Rectangle {
        id: face
        width: parent.width - 4; height: parent.height - 4
        x: mouse.pressed ? 4 : 0
        y: mouse.pressed ? 4 : 0
        color: root.on ? root.tone : Theme.surface
        border.color: Theme.outline
        border.width: Theme.stroke
        clip: true
        Behavior on color { ColorAnimation { duration: Theme.med } }
        Behavior on x { NumberAnimation { duration: 80 } }
        Behavior on y { NumberAnimation { duration: 80 } }

        readonly property color fg: root.on ? Theme.onColor(root.tone) : Theme.ink

        // decorative shape peeking from the corner when on
        Geo {
            kind: root.shape
            width: 64; height: 64
            x: parent.width - 40; y: -22
            fill: Theme.alpha(face.fg, 0.16)
            rotation: root.on ? 0 : -45
            scale: root.on ? 1 : 0.2
            Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 2 } }
            Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
        }

        Glyph {
            x: 14; y: 14
            name: root.icon
            size: 26
            color: face.fg
            accent: root.on ? face.fg : Theme.red
        }
        Column {
            x: 14
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            width: parent.width - 24
            Txt { text: root.label; weight: Font.Bold; color: face.fg; font.pixelSize: Theme.size.md; width: parent.width }
            Txt { text: root.sub; color: face.fg; opacity: 0.8; font.pixelSize: Theme.size.xs; width: parent.width }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => e.button === Qt.RightButton ? root.secondary() : root.clicked()
    }
}
