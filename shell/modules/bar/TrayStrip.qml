import QtQuick
import qs.config
import qs.components
import qs.services

// Tray icons sit inside small outlined squares so even colourful third-party
// icons look like they belong. Left click = open, right click = menu.
Row {
    id: root
    property var window: null
    spacing: 6
    visible: Tray.items.length > 0

    Repeater {
        model: Tray.items
        Rectangle {
            id: cell
            required property var modelData
            required property int index
            width: 28; height: 28
            color: mouse.containsMouse ? Theme.accent(index) : Theme.surfaceAlt
            border.color: Theme.outline
            border.width: 2
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            Behavior on color { ColorAnimation { duration: Theme.fast } }

            Image {
                anchors.centerIn: parent
                width: 18; height: 18
                sourceSize: Qt.size(36, 36)
                source: cell.modelData.icon || ""
                visible: status === Image.Ready
                smooth: true
            }
            Geo {
                visible: !cell.modelData.icon
                anchors.centerIn: parent
                kind: Theme.shapeFor(cell.index + 2)
                width: 12; height: 12
                fill: Theme.accent(cell.index + 1)
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: e => {
                    const item = cell.modelData
                    if (e.button === Qt.RightButton || item.onlyMenu) {
                        if (item.hasMenu && root.window) {
                            const p = cell.mapToItem(null, 0, cell.height + 8)
                            item.display(root.window, p.x, p.y)
                        }
                    } else if (item.activate) {
                        item.activate()
                    }
                }
            }
        }
    }
}
