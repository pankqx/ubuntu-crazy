import QtQuick
import qs.config
import qs.components
import qs.services

// Right-click menu for Files. Its own little panel, so it matches the skin.
Item {
    id: root
    property string folderPath: ""
    property var selection: []
    property bool canPaste: false
    property bool inTrash: false
    property var target: null
    signal action(string what, var target)
    visible: false
    z: 100
    anchors.fill: parent

    function openAt(item, x, y) {
        target = item
        menuBox.x = Math.min(x, width - menuBox.width - 8)
        menuBox.y = Math.min(y, height - menuBox.height - 8)
        visible = true
    }

    readonly property var entries: {
        const sel = selection.length, t = target
        if (!t) return [
            { k: "newfolder", l: "New folder", i: "folder", key: "Ctrl+Shift+N" },
            { k: "newfile", l: "New text file", i: "file" },
            { k: "paste", l: "Paste", i: "paste", key: "Ctrl+V", off: !canPaste },
            { k: "-" },
            { k: "terminal", l: "Open terminal here", i: "terminal", key: "Ctrl+T" },
            { k: "copypath", l: "Copy folder path", i: "copy" },
            { k: "summarize", l: "Ask Sentinel about this folder", i: "sparkle", off: !Settings.aiEnabled }
        ]
        if (inTrash) return [
            { k: "restore", l: "Restore", i: "back" },
            { k: "copypath", l: "Copy path", i: "copy" }
        ]
        return [
            { k: "open", l: sel > 1 ? "Open " + sel + " items" : "Open", i: "play", key: "Enter" },
            { k: "openwith", l: "Open with default app", i: "apps", off: sel !== 1 || t.dir },
            { k: "terminal", l: "Open terminal here", i: "terminal", off: !(sel === 1 && t.dir) },
            { k: "-" },
            { k: "copy", l: "Copy", i: "copy", key: "Ctrl+C" },
            { k: "cut", l: "Cut", i: "cut", key: "Ctrl+X" },
            { k: "paste", l: "Paste into folder", i: "paste", off: !(canPaste && sel === 1 && t.dir) },
            { k: "rename", l: "Rename", i: "edit", key: "F2", off: sel !== 1 },
            { k: "copypath", l: "Copy path", i: "copy" },
            { k: "-" },
            { k: "summarize", l: "Summarise with Sentinel", i: "sparkle", off: sel !== 1 || !Settings.aiEnabled },
            { k: "details", l: "Details", i: "info", key: "Ctrl+I" },
            { k: "trash", l: "Move to Trash", i: "trash", key: "Del", danger: true }
        ]
    }

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: root.visible = false }

    Item {
        id: menuBox
        width: 280
        height: col.height + 16
        ChamferRect { visible: Theme.cyber; anchors.fill: parent; cut: 10; fill: Theme.alpha(Theme.surface, 0.97) }
        Rectangle { visible: !Theme.cyber; x: Theme.lift; y: Theme.lift; width: parent.width; height: parent.height; color: Theme.shadow }
        Rectangle { visible: !Theme.cyber; anchors.fill: parent; color: Theme.surface; border.color: Theme.outline; border.width: Theme.stroke }
        Column {
            id: col
            x: 8; y: 8
            width: parent.width - 16
            Repeater {
                model: root.entries
                Item {
                    required property var modelData
                    width: col.width
                    height: modelData.k === "-" ? 11 : 34
                    Rectangle { visible: parent.modelData.k === "-"; y: 5; width: parent.width; height: 1; color: Theme.cyber ? Theme.line : Theme.alpha(Theme.ink, 0.2) }
                    Rectangle {
                        visible: parent.modelData.k !== "-"
                        anchors.fill: parent
                        color: im.containsMouse && !parent.modelData.off ? (Theme.cyber ? Theme.alpha(parent.modelData.danger ? Theme.danger : Theme.hero, 0.14) : Theme.surfaceAlt) : "transparent"
                    }
                    Glyph { visible: parent.modelData.k !== "-"; x: 10; anchors.verticalCenter: parent.verticalCenter; name: parent.modelData.i || "circle"; size: 16; color: parent.modelData.danger ? Theme.danger : Theme.ink; accent: Theme.hero; opacity: parent.modelData.off ? 0.35 : 1 }
                    Txt { visible: parent.modelData.k !== "-"; x: 36; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.l || ""; font.pixelSize: 13; color: parent.modelData.danger ? Theme.danger : Theme.ink; opacity: parent.modelData.off ? 0.35 : 1 }
                    Txt { visible: !!parent.modelData.key; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.key || ""; numeric: true; font.pixelSize: 10; color: Theme.inkFaint }
                    MouseArea {
                        id: im
                        anchors.fill: parent
                        enabled: parent.modelData.k !== "-" && !parent.modelData.off
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.action(parent.modelData.k, root.target)
                    }
                }
            }
        }
    }
}
