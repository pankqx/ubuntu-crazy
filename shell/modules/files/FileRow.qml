import QtQuick
import qs.config
import qs.components
import qs.services

// A file in list view.
Item {
    id: root
    property var item: null
    property bool selected: false
    property bool renaming: false
    property bool cut: false
    property bool stripe: false
    signal picked(int mods)
    signal opened()
    signal menu(real x, real y)
    signal renamed(string text)
    signal renameCancelled()

    opacity: cut ? 0.45 : 1
    readonly property real w: width - 16

    Rectangle {
        anchors.fill: parent
        color: root.selected ? Theme.alpha(Theme.hero, Theme.cyber ? 0.14 : 0.25)
             : m.containsMouse ? Theme.alpha(Theme.hero, 0.06)
             : root.stripe ? Theme.alpha(Theme.ink, 0.025) : "transparent"
        Rectangle { visible: Theme.cyber && root.selected; width: 3; height: parent.height; color: Theme.hero }
    }
    Row {
        x: 8
        height: parent.height
        Item {
            width: root.w * 0.5; height: parent.height
            FileThumb { x: 4; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; size: 22; item: root.item }
            Txt {
                visible: !root.renaming
                x: 36; anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 44
                text: root.item ? root.item.name : ""
                font.pixelSize: 13
                weight: root.selected ? Font.Bold : Font.Medium
                color: root.selected && Theme.cyber ? Theme.hero : Theme.ink
                elide: Text.ElideMiddle
            }
            RenameBox {
                visible: root.renaming
                active: root.renaming
                x: 32; anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 40
                name: root.item ? root.item.name : ""
                onDone: t => root.renamed(t)
                onCancelled: root.renameCancelled()
            }
        }
        Txt { width: root.w * 0.14; anchors.verticalCenter: parent.verticalCenter; text: root.item && !root.item.dir ? Fs.size(root.item.size) : "—"; numeric: true; font.pixelSize: 12; color: Theme.inkSoft }
        Txt { width: root.w * 0.22; anchors.verticalCenter: parent.verticalCenter; text: root.item ? Qt.formatDateTime(root.item.modified, "dd MMM yyyy  hh:mm") : ""; numeric: true; font.pixelSize: 12; color: Theme.inkSoft }
        Txt { width: root.w * 0.14; anchors.verticalCenter: parent.verticalCenter; text: root.item ? root.item.kind : ""; caps: true; font.pixelSize: 11; color: Theme.inkSoft }
    }
    MouseArea {
        id: m
        anchors.fill: parent
        enabled: !root.renaming
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => { if (e.button === Qt.RightButton) root.menu(e.x, e.y); else root.picked(e.modifiers) }
        onDoubleClicked: e => { if (e.button === Qt.LeftButton) root.opened() }
    }
}
