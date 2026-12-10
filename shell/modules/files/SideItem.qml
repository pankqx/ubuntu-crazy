import QtQuick
import qs.config
import qs.components

// A row in the Files sidebar: glyph, label, optional note.
Item {
    id: root
    property string label: ""
    property string sub: ""
    property string icon: "folder"
    property bool on: false
    signal clicked()
    height: sub ? 44 : 36

    Rectangle {
        anchors.fill: parent
        color: root.on ? (Theme.cyber ? Theme.alpha(Theme.hero, 0.14) : Theme.hero) : m.containsMouse ? (Theme.cyber ? Theme.alpha(Theme.hero, 0.05) : Theme.surfaceAlt) : "transparent"
        border.color: Theme.cyber && root.on ? Theme.alpha(Theme.hero, 0.45) : "transparent"
        border.width: 1
        Rectangle { visible: Theme.cyber && root.on; width: 3; height: parent.height; color: Theme.hero }
    }
    Glyph {
        x: 12; anchors.verticalCenter: parent.verticalCenter
        name: root.icon; size: 18
        color: root.on ? (Theme.cyber ? Theme.hero : Theme.onColor(Theme.hero)) : Theme.ink
        accent: Theme.cyber ? Theme.hero : (root.on ? Theme.onColor(Theme.hero) : Theme.red)
    }
    Column {
        x: 40; anchors.verticalCenter: parent.verticalCenter
        width: root.width - 48
        Txt { width: parent.width; text: root.label; weight: root.on ? Font.Bold : Font.Medium; font.pixelSize: 14; color: root.on ? (Theme.cyber ? Theme.hero : Theme.onColor(Theme.hero)) : Theme.ink }
        Txt { visible: root.sub !== ""; text: root.sub; numeric: true; font.pixelSize: 10; color: root.on && !Theme.cyber ? Theme.onColor(Theme.hero) : Theme.inkSoft }
    }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
