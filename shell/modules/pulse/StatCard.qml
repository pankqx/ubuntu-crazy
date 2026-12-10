import QtQuick
import qs.config
import qs.components

// A titled card used across Pulse pages.
Island {
    id: root
    property string title: ""
    property string icon: ""
    property string note: ""
    property color tone: Theme.blue
    default property alias body: inner.data
    lift: 5

    Row {
        id: head
        x: 16; y: 14
        spacing: 8
        Rectangle {
            width: 26; height: 26
            color: root.tone
            border.color: Theme.outline; border.width: 2
            visible: root.icon !== ""
            Glyph { anchors.centerIn: parent; name: root.icon; size: 16; color: Theme.onColor(root.tone); accent: Theme.onColor(root.tone) }
        }
        Txt { text: root.title; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.sm; anchors.verticalCenter: parent.verticalCenter }
    }
    Txt {
        anchors.right: parent.right
        anchors.rightMargin: 16 + root.lift
        y: 18
        text: root.note
        color: Theme.inkSoft
        font.pixelSize: Theme.size.xs
        numeric: true
    }
    Item {
        id: inner
        x: 16
        y: head.y + head.height + 12
        width: root.width - 32 - root.lift
        height: root.height - y - 16 - root.lift
    }
}
