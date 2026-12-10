import QtQuick
import qs.config
import qs.components
import qs.services

// A file in grid view.
Item {
    id: root
    property var item: null
    property bool selected: false
    property bool renaming: false
    property bool cut: false
    signal picked(int mods)
    signal opened()
    signal menu(real x, real y)
    signal renamed(string text)
    signal renameCancelled()

    opacity: cut ? 0.45 : 1

    Item {
        id: card
        anchors.fill: parent
        anchors.margins: 5
        ChamferRect {
            visible: Theme.cyber && (root.selected || m.containsMouse)
            anchors.fill: parent
            cut: 10
            scanlines: false
            brackets: root.selected
            glow: root.selected
            hot: root.selected
            fill: root.selected ? Theme.alpha(Theme.hero, 0.14) : Theme.alpha(Theme.hero, 0.05)
            stroke: Theme.alpha(Theme.hero, root.selected ? 0.8 : 0.25)
        }
        Rectangle {
            visible: !Theme.cyber && (root.selected || m.containsMouse)
            anchors.fill: parent
            color: root.selected ? Theme.alpha(Theme.hero, 0.22) : Theme.surfaceAlt
            border.color: root.selected ? Theme.outline : "transparent"
            border.width: 2
        }
        FileThumb {
            x: (parent.width - 84) / 2; y: 10
            width: 84; height: 74
            size: 74
            item: root.item
        }
        Txt {
            visible: !root.renaming
            x: 6; y: 92
            width: parent.width - 12
            height: 40
            text: root.item ? root.item.name : ""
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignTop
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 2
            elide: Text.ElideMiddle
            font.pixelSize: 13
            weight: root.selected ? Font.Bold : Font.Medium
            color: root.selected && Theme.cyber ? Theme.hero : Theme.ink
        }
        RenameBox {
            visible: root.renaming
            active: root.renaming
            x: 4; y: 90; width: parent.width - 8
            name: root.item ? root.item.name : ""
            onDone: t => root.renamed(t)
            onCancelled: root.renameCancelled()
        }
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
