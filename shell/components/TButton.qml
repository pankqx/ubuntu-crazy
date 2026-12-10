import QtQuick
import qs.config

// The toy button: a little printed brick that sinks into its shadow when you
// press it. Optional glyph on the left.
Island {
    id: root

    property string text: ""
    property string icon: ""
    property color tint: Theme.surface
    property bool active: false
    property color activeColor: Theme.hero
    property int fontSize: Theme.size.md
    signal clicked()

    color: active ? activeColor : (mouse.containsMouse ? (Theme.cyber ? Theme.alpha(Theme.hero, 0.16) : Qt.lighter(tint, Theme.dark ? 1.25 : 0.97)) : (Theme.cyber ? Theme.surface : tint))
    accent: active ? activeColor : Theme.hero
    pressed: mouse.pressed
    hovered: mouse.containsMouse
    lift: 4
    implicitWidth: row.implicitWidth + 32 + lift
    implicitHeight: 42 + lift

    readonly property color fg: active ? Theme.onColor(activeColor) : Theme.ink

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Glyph {
            visible: root.icon !== ""
            name: root.icon
            size: 20
            color: root.fg
            anchors.verticalCenter: parent.verticalCenter
        }
        Txt {
            visible: root.text !== ""
            text: root.text
            caps: Theme.cyber
            color: root.fg
            weight: Font.DemiBold
            font.pixelSize: root.fontSize
            anchors.verticalCenter: parent.verticalCenter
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
